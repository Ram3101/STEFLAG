extends Area2D
## A bullet. Flies straight, hurts the other team, stops at walls.

const SPEED := 650.0
const DAMAGE := 25

var tint := ""   # gun skin effect: "red" = DEATH skins (red bullets + reaper sound)
var team := 0
var shooter = null   # who fired it (for the kill board)
var dir := Vector2.RIGHT
var life := 1.2
var damage := DAMAGE   # set by the gun that fired it
var spd := 0.0         # bullet speed from the gun (0 = normal)
var air := false     # KAI's X: air blast that locks the enemy's gun for 5 s
const AIR_SPEED := 760.0
const STOP_TIME := 3.0   # KAI's X also stops the enemy in place
const LOCK_TIME := 5.0
var grenade := false  # BRUNO's Q: bounces off walls, then explodes
const GREN_SPEED := 460.0
const GREN_RADIUS := 100.0
var gspeed := GREN_SPEED
var exploded := false
## Height in metres (1 tile = 32 px = 1 m). Shots follow the crosshair up and down.
var pitch := 0.0      # aim up (+) / down (-), radians
var h := 0.75
var vh := 0.0         # metres per second up
const GRAVITY := 14.0
const GREN_FUSE := 5.0   # explodes by itself after 5 s (Q blows it up sooner)
var lob := ""            # MIA: "potion" (F) or "pollen" (Q): thrown, makes an area where it lands
const LOB_SPEED := 380.0
var arrow := false       # REX's Q: fire arrow, 25 damage + burning
const ARROW_SPEED := 900.0
const BURN_TIME := 2.5
const FLASH_RANGE := 280.0
var crow := false        # SHADE's F: crow swarm, flies at an enemy's face, 25 damage
const CROW_SPEED := 560.0
const CROW_DAMAGE := 25


const HEAD_FROM := 0.78   # top part of the soldier is the head
const HEADSHOT_KILL := 9999   # a gun bullet in the head always kills (person's rule)
const LEGS_TO := 0.4
const BODY_MULT := 0.6
const LEGS_MULT := 0.45

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0 if lob != "" else (1 if grenade else (1 | 2))   # units (and walls; a grenade bounces off walls itself)
	if lob == "flash":   # REX's F: a fast ball of sunlight that bursts after 0.5 s
		life = 0.5
		gspeed = 620.0 * cos(pitch)
		vh = 620.0 / 32.0 * sin(pitch) + 1.0
	elif lob != "":
		life = 3.0
		gspeed = LOB_SPEED * cos(pitch)
		vh = LOB_SPEED / 32.0 * sin(pitch) + 3.0
	elif grenade:
		life = GREN_FUSE
		gspeed = GREN_SPEED * cos(pitch)
		vh = GREN_SPEED / 32.0 * sin(pitch)
	else:
		vh = _speed() / 32.0 * sin(pitch)
		if arrow:
			life = 1.0
		if crow:
			life = 1.4
	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = (26 if air else 12) if (air or crow) else 3
	cs.shape = shape
	add_child(cs)
	body_entered.connect(_on_body_entered)
	z_index = 4
	add_to_group("bullets")


func _physics_process(delta: float) -> void:
	if grenade or lob != "":
		var g = shooter.game if is_instance_valid(shooter) else null
		var step := dir * gspeed * delta
		if g and lob == "flash" and _enemy_near(g, 50.0):   # bursts right in front of an enemy
			g.flash_at(position, team)
			queue_free()
			return
		if g and lob == "flash" and not g.is_free(position + step):   # flash bursts on a wall
			g.flash_at(position, team)
			queue_free()
			return
		if g:
			if not g.is_free(position + Vector2(step.x, 0)):
				dir.x = -dir.x
			if not g.is_free(position + Vector2(0, step.y)):
				dir.y = -dir.y
		position += dir * gspeed * delta
		vh -= GRAVITY * delta
		h += vh * delta
		if lob != "" and (h <= 0.0 or life - delta <= 0.0):   # landed: make the area here
			if g:
				if lob == "flash":
					g.flash_at(position, team)
				else:
					g.add_zone(lob, position, team, shooter)
			queue_free()
			return
		if h <= 0.0:   # bounce on the ground, then roll and stop
			h = 0.0
			vh = -vh * 0.4 if absf(vh) > 1.5 else 0.0
			gspeed *= exp(-3.0 * delta)
		else:
			gspeed *= exp(-0.3 * delta)
		queue_redraw()
		life -= delta
		if life <= 0:
			_explode()
		return
	if crow:
		_steer_crows(delta)
		queue_redraw()
	if is_instance_valid(shooter):   # NEXUS's black hole: enemy bullets near it bend in and vanish
		var bh: Vector2 = shooter.game.black_hole_near(position, team)
		if bh.x < INF:
			var to := bh - position
			if to.length() < shooter.game.BH_EAT:
				queue_free()
				return
			dir = dir.lerp(to.normalized(), clampf(10.0 * delta, 0.0, 1.0)).normalized()
			vh = 0.0
			h = lerpf(h, 1.0, clampf(6.0 * delta, 0.0, 1.0))
	var osl := 1.0   # MIGU's electric orb: enemy bullets fly slowly through it
	if is_instance_valid(shooter) and shooter.game.in_orb(position, team):
		osl = shooter.game.ORB_SLOW
	position += dir * _speed() * cos(pitch) * delta * osl
	h += vh * delta * osl
	if not air and not crow and is_instance_valid(shooter) and shooter.game.hit_critter(position, h, team, DAMAGE if arrow else damage, shooter):
		queue_free()   # shot one of NAYAR's animals
		return
	if h < 0.0:   # hit the ground
		queue_free()
		return
	if air:
		queue_redraw()
	life -= delta
	if life <= 0:
		queue_free()


## Crows turn toward the closest enemy in front of them.
func _steer_crows(delta: float) -> void:
	var g = shooter.game if is_instance_valid(shooter) else null
	if g == null:
		return
	var best = null
	var best_d := 450.0
	for u in g.units:
		if u.team == team or not u.alive or u.gone or u.ghost_t > 0:
			continue
		var to: Vector2 = u.global_position - position
		if to.length() < best_d and to.normalized().dot(dir) > 0.3:
			best_d = to.length()
			best = u
	if best:
		dir = dir.lerp((best.global_position - position).normalized(), minf(1.0, 7.0 * delta)).normalized()


func _enemy_near(g, r: float) -> bool:
	for u in g.units:
		if u.team != team and u.alive and u.global_position.distance_to(position) < r:
			return true
	return false


func _speed() -> float:
	return AIR_SPEED if air else (ARROW_SPEED if arrow else (CROW_SPEED if crow else (spd if spd > 0 else SPEED)))


## Is the bullet at the soldier's height? (feet to head; lower when crouching, higher in a jump)
## Flat shots (bots) keep the old rule: high in a jump, bullets fly under you.
func _hits_height(body) -> bool:
	if absf(pitch) < 0.01:
		return not body.in_air()
	var bottom: float = body.jump_h()
	var top: float = bottom + (0.9 if body.crouching else 1.3)
	var pad := 0.35 if air else 0.05
	return h >= bottom - pad and h <= top + pad


## Where the bullet hit: head = full damage, body = 60%, legs = 45%.
## Flat shots (bots) count as body shots.
## Damage of a gun bullet on this soldier: head = always a kill, body / legs = less.
func gun_damage(body, base: float) -> int:
	var m := _part_mult(body)
	if m >= 1.0 and absf(pitch) >= 0.01:
		return HEADSHOT_KILL
	return maxi(1, int(round(base * m)))


func _part_mult(body) -> float:
	if absf(pitch) < 0.01:
		return BODY_MULT
	var bottom: float = body.jump_h()
	var tall: float = 0.9 if body.crouching else 1.3
	var f := (h - bottom) / tall
	if f >= HEAD_FROM:
		return 1.0
	if f >= LEGS_TO:
		return BODY_MULT
	return LEGS_MULT


## Grenade blast: 35-40 damage to enemies close by, and a small push back.
func _explode() -> void:
	if exploded:
		return
	exploded = true
	var g = shooter.game if is_instance_valid(shooter) else null
	if g:
		for u in g.units:
			if u.team == team or not u.alive:
				continue
			var to: Vector2 = u.global_position - global_position
			if to.length() < GREN_RADIUS:
				u.knock = (to.normalized() if to.length() > 1 else dir) * 520.0
				u.take_hit(randi_range(35, 40), shooter)
		g.add_blast(global_position)
	queue_free()


func _on_body_entered(body: Node) -> void:
	if grenade:
		return   # rolls past soldiers; Bruno blows it up with Q (or after 5 s)
	if body is StaticBody2D:
		queue_free()
	elif body.has_method("take_hit") and body.team != team and body.alive and body.sub_t <= 0 and (crow or air or _hits_height(body)):
		if air:
			if body.shield_t <= 0:
				body.lock_t = LOCK_TIME
				body.stun_t = STOP_TIME
		elif crow:
			body.take_hit(CROW_DAMAGE, shooter)
		elif arrow:
			body.take_hit(DAMAGE, shooter)
			if body.shield_t <= 0:
				body.burn_t = BURN_TIME
				body.burn_from = shooter
		else:
			body.take_hit(gun_damage(body, damage), shooter)
		queue_free()


func _draw() -> void:
	if lob != "":
		draw_lob(self, Vector2.ZERO, lob)
		return
	if grenade:
		draw_grenade(self, Vector2.ZERO, life)
		return
	if air:
		draw_air(self, Vector2.ZERO, life)
		return
	if arrow:
		draw_arrow(self, Vector2.ZERO, dir)
		return
	if crow:
		draw_crows(self, Vector2.ZERO, dir, life)
		return
	draw_circle(Vector2.ZERO, 3.5, Color(1, 0.95, 0.5) if team == 0 else Color(1, 0.7, 0.3))


## The swirling air ball (also used to draw it on friends' screens).
static func draw_air(ci: CanvasItem, c: Vector2, spin: float) -> void:
	ci.draw_circle(c, 13, Color(0.75, 0.95, 1.0, 0.3))
	for i in 3:
		var a := spin * 9.0 + i * TAU / 3
		ci.draw_arc(c, 10 - i * 2, a, a + 2.2, 10, Color(0.85, 1.0, 1.0, 0.9), 2.5)


## Bruno's grenade (also used on friends' screens).
static func draw_grenade(ci: CanvasItem, c: Vector2, t: float) -> void:
	ci.draw_circle(c, 6, Color(0.2, 0.3, 0.15))
	ci.draw_circle(c + Vector2(-1.5, -1.5), 2.5, Color(0.45, 0.55, 0.35))
	if fmod(t * 8.0, 1.0) < 0.5:
		ci.draw_circle(c + Vector2(0, -6), 2, Color(1, 0.2, 0.1))


## Shade's crow swarm (also used on friends' screens).
static func draw_crows(ci: CanvasItem, c: Vector2, d: Vector2, t: float) -> void:
	ci.draw_circle(c, 14, Color(0.45, 0.15, 0.7, 0.25))
	var side := Vector2(-d.y, d.x)
	for i in 5:
		var p: Vector2 = c + side * (i - 2) * 6.0 - d * absf(i - 2) * 5.0
		var flap := sin(t * 30.0 + i) * 3.0
		ci.draw_polyline(PackedVector2Array([p - d * 3 + side * 5 + d * flap * 0.3, p, p - d * 3 - side * 5 - d * flap * 0.3]), Color(0.08, 0.04, 0.12), 2.5)
		ci.draw_circle(p, 1.5, Color(0.7, 0.4, 1.0))


## Rex's fire arrow (also used on friends' screens).
static func draw_arrow(ci: CanvasItem, c: Vector2, d: Vector2) -> void:
	ci.draw_line(c - d * 16, c, Color(1.0, 0.45, 0.1, 0.6), 6)
	ci.draw_line(c - d * 12, c + d * 4, Color(1.0, 0.85, 0.4), 2.5)
	ci.draw_circle(c + d * 4, 3.5, Color(1.0, 0.6, 0.15))


## Mia's thrown potion (green flask) or pollen ball (pink flower).
static func draw_lob(ci: CanvasItem, c: Vector2, kind: String) -> void:
	if kind == "flash":   # Rex's ball of sunlight
		ci.draw_circle(c, 11, Color(1.0, 0.95, 0.6, 0.35))
		ci.draw_circle(c, 6, Color(1.0, 1.0, 0.85))
		return
	if kind == "miasma":   # HEZA's gas canister
		ci.draw_rect(Rect2(c + Vector2(-4, -7), Vector2(8, 14)), Color(0.25, 0.3, 0.2))
		ci.draw_circle(c, 4, Color(0.5, 1.0, 0.3))
		return
	if kind == "smoke":   # THANATOS's smoke grenade
		ci.draw_rect(Rect2(c + Vector2(-4, -6), Vector2(8, 12)), Color(0.45, 0.47, 0.5))
		ci.draw_circle(c + Vector2(0, -7), 3, Color(0.75, 0.77, 0.8))
		return
	if kind == "orb":   # MIGU's electric orb
		ci.draw_circle(c, 9, Color(0.4, 0.8, 1.0, 0.4))
		ci.draw_circle(c, 5, Color(0.8, 0.95, 1.0))
		return
	if kind == "ping":   # VEX's ping disc
		ci.draw_circle(c, 7, Color(0.2, 0.25, 0.3))
		ci.draw_arc(c, 7, 0, TAU, 14, Color(0.3, 1.0, 1.0), 2)
		return
	if kind == "potion":
		ci.draw_circle(c, 6, Color(0.35, 1.0, 0.5))
		ci.draw_rect(Rect2(c + Vector2(-2, -10), Vector2(4, 5)), Color(0.85, 0.85, 0.85))
	else:
		for i in 5:
			ci.draw_circle(c + Vector2.from_angle(i * TAU / 5) * 5, 4, Color(1, 0.6, 0.8))
		ci.draw_circle(c, 3, Color(1, 0.9, 0.4))
