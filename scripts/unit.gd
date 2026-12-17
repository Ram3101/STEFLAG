extends CharacterBody2D
## A soldier. Controlled by you (is_player) or by the computer (bot).

const Profile = preload("res://scripts/profile.gd")
const BulletScript = preload("res://scripts/bullet.gd")
const TouchControls = preload("res://scripts/touch_controls.gd")
const RADIUS := 12.0
const MAX_HP := 100

var game            # the main game node
var team := 0       # 0 = blue, 1 = red
var color := Color.WHITE
var is_player := false
var peer_id := 0       # Together: which computer plays this soldier (0 = this one)
var pname := ""        # Together: the player's name
var puppet := false    # Together, on a friend's computer: only shows what the host sends
var net_in := {}       # Together, on the host: the last keys a friend sent
var gone := false      # Together: the friend left the game
var hint := ""
const RESPAWN_TIME := 5.0   # seconds before you come back

# Kill board (hold Tab)
var board_name := ""   # name on the board
var kills := 0
var deaths := 0
var assists := 0
var caps := 0          # flags brought home
var damaged_by := {}   # who hurt us recently: {unit: time}         # "Hold E ..." text for this player
var role := "attack"   # bots: "attack" or "defend"

var hp := MAX_HP
var alive := true
var carrying = null    # the enemy flag, if we have it
var aim_dir := Vector2.RIGHT
var speed := 200.0
var fire_cd := 0.0
var respawn_t := 0.0
var take_t := 0.0    # how long we have held E on the enemy flag
var score_t := 0.0   # how long we have held Q at home
const RUN_TIME := 3.0     # full energy lasts 3 s of running (hold Shift)
const REFILL_TIME := 5.0  # empty to full again in 5 s
const RUN_BOOST := 1.6    # running speed = normal speed x 1.6
var energy := 1.0         # 0 = empty, 1 = full
var tired := false        # ran out: must wait until the bar is full again
var running := false
var icon := 0           # profile picture drawn on the soldier (players only)
var ring := 0           # profile ring color

# bot brain
var path := PackedVector2Array()
var path_i := 0
var think_t := 0.0
var goal := Vector2.ZERO
var patrol := Vector2.ZERO
var waypoint := Vector2.ZERO   # a lane (top, middle or bottom) to go through

var shape_node: CollisionShape2D


func _ready() -> void:
	collision_layer = 1   # layer 1 = units
	collision_mask = 2    # only bump into walls
	shape_node = CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = RADIUS
	shape_node.shape = shape
	add_child(shape_node)
	z_index = 2
	if not is_player:
		speed = 165.0
	if team == 1:
		aim_dir = Vector2.LEFT
	pick_lane()


## Bots pick the top, middle or bottom path so they don't all run the same way.
func pick_lane() -> void:
	if is_player or role != "attack":
		return
	var ys := [64.0, 352.0, 640.0]
	waypoint = Vector2(640, ys.pick_random())


func _physics_process(delta: float) -> void:
	if puppet:
		# On a friend's computer the host moves everyone; we only draw.
		queue_redraw()
		return
	if game.game_over:
		return
	if not alive:
		respawn_t -= delta
		if respawn_t <= 0:
			_respawn()
		return
	fire_cd -= delta
	if is_player:
		_player_control()
	else:
		_bot_control(delta)
	move_and_slide()
	queue_redraw()


# ---------- players ----------

## Reads this computer's keyboard and mouse. Used for your own soldier,
## and sent to the host when you play Together.
static func read_local_input(from: Vector2, mouse: Vector2) -> Dictionary:
	var k := func(key: Key) -> bool: return Input.is_physical_key_pressed(key)
	var dir := Vector2.ZERO
	if k.call(KEY_W) or k.call(KEY_UP):
		dir.y -= 1
	if k.call(KEY_S) or k.call(KEY_DOWN):
		dir.y += 1
	if k.call(KEY_A) or k.call(KEY_LEFT):
		dir.x -= 1
	if k.call(KEY_D) or k.call(KEY_RIGHT):
		dir.x += 1
	var to_mouse := mouse - from
	var inp := {
		"dir": dir.normalized(),
		"aim": to_mouse.normalized() if to_mouse.length() > 2 else Vector2.ZERO,
		"fire": Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or k.call(KEY_SPACE),
		"take": k.call(KEY_E),
		"score": k.call(KEY_Q),
		"run": k.call(KEY_SHIFT),
	}
	# Phone / iPad: the touch pad and gun button.
	if TouchControls.active:
		var t: Dictionary = TouchControls.state
		if t.dir != Vector2.ZERO:
			inp.dir = t.dir
		inp.aim = t.aim   # no drag = keep aiming the same way
		inp.fire = t.fire
		inp.take = inp.take or t.take
		inp.score = inp.score or t.score
		inp.run = inp.run or t.run
	return inp


## True if this soldier is played on this computer (not by a friend).
func is_local() -> bool:
	return peer_id == 0 or peer_id == game.multiplayer.get_unique_id()


func _input_now() -> Dictionary:
	if is_local():
		return read_local_input(global_position, get_global_mouse_position())
	return net_in


## Hold E to take the enemy flag.
func take_key_down() -> bool:
	return _input_now().get("take", false)


## Hold Q at home to score.
func score_key_down() -> bool:
	return _input_now().get("score", false)


func _player_control() -> void:
	var inp := _input_now()
	var dir := Vector2(inp.get("dir", Vector2.ZERO)).limit_length(1.0)
	var delta := get_physics_process_delta_time()
	running = inp.get("run", false) and dir != Vector2.ZERO and not tired and energy > 0
	if running:
		energy = maxf(energy - delta / RUN_TIME, 0.0)
		if energy <= 0:
			tired = true
	else:
		energy = minf(energy + delta / REFILL_TIME, 1.0)
		if energy >= 1.0:
			tired = false
	velocity = dir * speed * (RUN_BOOST if running else 1.0)
	var aim: Vector2 = inp.get("aim", Vector2.ZERO)
	if aim != Vector2.ZERO:
		aim_dir = aim.normalized()
	if inp.get("fire", false) and fire_cd <= 0:
		_shoot(aim_dir)
		fire_cd = 0.22


# ---------- bots ----------

func _bot_control(delta: float) -> void:
	think_t -= delta
	if think_t <= 0:
		think_t = randf_range(0.3, 0.45)
		goal = _choose_goal()
		path = game.find_path(global_position, goal)
		path_i = 0

	while path_i < path.size() - 1 and global_position.distance_to(path[path_i]) < 10:
		path_i += 1
	var target := goal if path.is_empty() else path[path_i]
	var to := target - global_position
	velocity = to.normalized() * speed if to.length() > 4 else Vector2.ZERO

	var enemy = game.nearest_visible_enemy(self, 380.0)
	if enemy:
		var dist := global_position.distance_to(enemy.global_position)
		var lead: Vector2 = enemy.velocity * (dist / BulletScript.SPEED) * 0.6
		aim_dir = (enemy.global_position + lead - global_position).normalized()
		if fire_cd <= 0:
			_shoot(aim_dir.rotated(randf_range(-0.16, 0.16)))
			fire_cd = randf_range(0.45, 0.75)
	elif velocity.length() > 1:
		aim_dir = velocity.normalized()


func _choose_goal() -> Vector2:
	var my_flag = game.flags[team]
	var enemy_flag = game.flags[1 - team]
	var home: Vector2 = game.base_pos[team]

	if waypoint != Vector2.ZERO:
		if global_position.distance_to(waypoint) < 60:
			waypoint = Vector2.ZERO
		elif not my_flag.carrier:
			return waypoint
	if carrying:
		return home
	# Hurt: grab a healing potion if one is close.
	if hp <= 50:
		var pot = game.potion_near(global_position, 320.0)
		if pot != null:
			return pot
	# Someone stole our flag: chase them.
	if my_flag.carrier:
		var c: Vector2 = my_flag.carrier.global_position
		if role == "defend" or global_position.distance_to(c) < 400:
			return c
	# Our flag is on the ground: go save it.
	if my_flag.state == "dropped":
		if role == "defend" or global_position.distance_to(my_flag.global_position) < 350:
			return my_flag.global_position
	if role == "defend":
		if patrol == Vector2.ZERO or global_position.distance_to(patrol) < 20:
			patrol = _random_spot_near(home + Vector2(70 if team == 0 else -70, 0), 110)
		return patrol
	# A teammate has the enemy flag: stay close to protect them.
	if enemy_flag.carrier:
		return _random_spot_near(enemy_flag.carrier.global_position, 50)
	return enemy_flag.global_position


func _random_spot_near(center: Vector2, r: float) -> Vector2:
	for i in 10:
		var p := center + Vector2(randf_range(-r, r), randf_range(-r, r))
		if game.is_free(p):
			return p
	return center


# ---------- shared ----------

func _shoot(dir: Vector2) -> void:
	var b = BulletScript.new()
	b.team = team
	b.shooter = self
	b.dir = dir
	b.position = global_position + dir * (RADIUS + 6)
	game.add_child(b)


func take_hit(dmg: int, from = null) -> void:
	if not alive:
		return
	hp -= dmg
	if from and is_instance_valid(from):
		damaged_by[from] = Time.get_ticks_msec()
	if hp <= 0:
		_die(from)


func _die(killer = null) -> void:
	# Kill board: the killer gets a kill. Anyone else who hurt us
	# in the last 8 seconds gets an assist.
	deaths += 1
	if killer and is_instance_valid(killer):
		killer.kills += 1
	var now := Time.get_ticks_msec()
	for u in damaged_by:
		if is_instance_valid(u) and u != killer and now - damaged_by[u] < 8000:
			u.assists += 1
	damaged_by.clear()
	alive = false
	visible = false
	velocity = Vector2.ZERO
	shape_node.set_deferred("disabled", true)
	respawn_t = RESPAWN_TIME
	if carrying:
		game.drop_flag(carrying, global_position)
		carrying = null
	game.on_unit_died(self)


func _respawn() -> void:
	if gone:
		return
	alive = true
	hp = MAX_HP
	energy = 1.0
	tired = false
	visible = true
	global_position = game.spawn_point(team)
	shape_node.set_deferred("disabled", false)
	path = PackedVector2Array()
	think_t = 0.0
	patrol = Vector2.ZERO
	pick_lane()


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, color)
	draw_line(Vector2.ZERO, aim_dir * (RADIUS + 8), Color(0.12, 0.12, 0.12), 5)
	if is_player:
		draw_arc(Vector2.ZERO, RADIUS + 3, 0, TAU, 32, Profile.RINGS[ring], 3)
		if icon > 0:
			Profile.draw_icon(self, icon, Vector2(-2, 0), 11, Color(1, 1, 1, 0.95))
	if pname != "":
		var font := ThemeDB.fallback_font
		var tw := font.get_string_size(pname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string_outline(font, Vector2(-tw / 2, -RADIUS - 14), pname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color.BLACK)
		draw_string(font, Vector2(-tw / 2, -RADIUS - 14), pname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	var w := 26.0
	draw_rect(Rect2(-w / 2, -RADIUS - 10, w, 4), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-w / 2, -RADIUS - 10, w * hp / MAX_HP, 4), Color(0.3, 1, 0.3))
	if is_player:   # energy bar under the soldier (Shift = run)
		var ec := Color(0.55, 0.55, 0.6) if tired else Color(1, 0.8, 0.15)
		draw_rect(Rect2(-w / 2, RADIUS + 5, w, 4), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w / 2, RADIUS + 5, w * energy, 4), ec)
	# Progress ring while taking a flag (E) or scoring (Q).
	var t: float = maxf(take_t, score_t)
	if t > 0:
		var c := Color(1, 0.9, 0.2) if take_t > 0 else Color(0.3, 1, 0.4)
		draw_arc(Vector2.ZERO, RADIUS + 8, -PI / 2, -PI / 2 + TAU * minf(t / game.HOLD_TIME, 1.0), 32, c, 4)
