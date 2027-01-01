extends CharacterBody2D
## A soldier. Controlled by you (is_player) or by the computer (bot).

const BulletScript = preload("res://scripts/bullet.gd")
const Abilities = preload("res://scripts/abilities.gd")
const Guns = preload("res://scripts/guns.gd")
const TouchControls = preload("res://scripts/touch_controls.gd")
const RADIUS := 12.0
const MAX_HP := 100

var game            # the main game node
var team := 0       # 0 = blue, 1 = red
var color := Color.WHITE
var is_player := false
var peer_id := 0       # Together: which computer plays this soldier (0 = this one)
var pname := ""        # Together: the player's name
var admin := false     # the "Ram" account: skills come back right away, X always ready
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
var role := "attack"   # "attack", "help" or "defend" (bots play it; players see it as a label)

var hp := MAX_HP
var alive := true
var carrying = null    # the enemy flag, if we have it
var aim_dir := Vector2.RIGHT
var speed := 200.0
var fire_cd := 0.0
var ammo := {}   # gun id -> shots left in the magazine (players; empty = full)
var reload_t := 0.0   # > 0 = reloading (R, or click with an empty gun)
var reload_gun := ""
var aim_pitch := 0.0   # shots go up / down with the first-person crosshair
var my_grenade = null  # BRUNO: the grenade in the air (Q again blows it up)
var respawn_t := 0.0
var take_t := 0.0    # how long we have held E on the enemy flag
var score_t := 0.0   # how long we have held Q at home
const RUN_TIME := 3.0     # full energy lasts 3 s of running (hold Shift)
const REFILL_TIME := 5.0  # empty to full again in 5 s
const RUN_BOOST := 1.6    # running speed = normal speed x 1.6
var energy := 1.0         # 0 = empty, 1 = full
var tired := false        # ran out: must wait until the bar is full again
var running := false
var avatar: Texture2D   # profile picture (top bar and MVP card)
static var fps := false       # first-person view is on (this computer)
static var fps_yaw := 0.0     # where you look in first person (mouse turns it)
static var fps_pitch := 0.0   # looking up (+) / down (-), only changes the camera
var ability := ""       # players: "dash", "shield", "heal", "rapid" or "ghost" (press F)
var skill_cd := 0.0     # seconds until the ability can be used again
var dash_t := 0.0
var dash_dir := Vector2.RIGHT
var skill2_cd := 0.0    # KAI's second skill (Q: wind)
var ult_kills := 0      # KAI's X: kills since the last air blast (ready at 8)
var lock_t := 0.0       # hit by an air blast: can't shoot
var stun_t := 0.0       # hit by an air blast: can't move for a moment
var slow_t := 0.0       # bitten by NAYAR's fox: slower for a moment
var wolf_t := 0.0       # FENIR's X: wolf form time left (250 HP, claws instead of a gun)
var lunge_hit := []     # FENIR: who the blade lunge / leap already hit
var leaping := false    # FENIR wolf: this dash is a leap (blast where he lands)
const WOLF_HP := 250
const REAP_CD := 15.0   # THANATOS as Death: scythe charge
const WOLF_TIME := 20.0
const WOLF_SPEED := 1.2
const CLAW_DMG := 35
const CLAW_RANGE := 80.0
const LUNGE_DMG := 30
const LEAP_DMG := 40
const HOWL_RANGE := 260.0
var frenzy_t := 0.0     # FENIR's F: blood frenzy time left
var frenzy_cost := 0    # HP he paid (given back on a kill or assist)
var scent_t := 0.0      # FENIR's Q: blood scent time left
var haste_t := 0.0      # AZRAEL's holy trail: +20% speed for allies
var rise_t := 0.0       # AZRAEL's X: rising into the air before the beam falls
var ascend := false     # AZRAEL's F: the leap is his wing jump (no damage)
# NEKHBET (person's design): Q sandstorm on enemies, F sand leap + empowered next shot, X self-rebirth
var sand_t := 0.0        # hit by her sandstorm: slower, sand on the screen, damage over time
var sand_tick := 0.0
var sand_from = null
var sandleap := false    # her F: the leap is a sand leap (no damage)
var leap_buff_t := 0.0   # after the sand leap: next shot / stab comes at once with bonus damage
var shot_mult := 1.0
var reb_window := 0.0    # dead: time left to press X
var reb_armed := false
var reb_pos := Vector2.ZERO
var reb_phase := 0       # 1 rising from the sand, 2 sand form, 3 judgement
var reb_t := 0.0
const SAND_TIME := 3.0
const SAND_DMG := 7      # every 0.6 s for 3 s = 35
const SAND_SLOW := 0.75
const SANDLEAP_DIST := 260.0
const LEAP_BUFF := 2.0
const LEAP_BONUS := 1.2
const REB_WINDOW := 2.5
const REB_EMERGE := 0.8
const REB_ETHER := 3.0
const REB_ETHER_MIN := 1.0
const REB_JUDGE := 15.0
const REB_SPEED := 1.3
const ASCEND_DIST := 300.0
const HASTE_SPEED := 1.2
const RISE_TIME := 2.0
var step_t := 0.0       # ANNIE's Q: dark step time left (fast, shadow trail)
var step_tick := 0.0
var reveal_t := 0.0     # VEX's ping disc found me: the enemy team sees me
var mute_t := 0.0       # VEX's mute wave: can't use skills
var damp_t := 0.0       # RIO's dampen field: can't jump, run or dash
var shock_t := 0.0      # MIGU's wire: shocked (5 damage a second)
var shock_tick := 0.0
var shock_from = null
const VOLT_TIME := 6.0   # MIGU's speed boost: how long a full meter lasts
const VOLT_SPEED := 1.6
var volt_t := 0.0       # MIGU: speed meter left while the boost is on
var orbs := 0           # MIGU: electric orbs left to throw (X)
var corrode_t := 0.0    # HEZA's acid trap: takes 15% more damage
var fox_kills := 0      # ASTRAT: kills as the kitsune (3 opens the forest domain)
var gather_t := 0.0     # ASTRAT kitsune Q: nine tails gathering fire
const FOX_KILLS := 3
const GATHER_TIME := 0.6
const BIND_CD := 17.0
const NINE_CD := 15.0
var bio_bonus := 0      # HEZA: kills after her X was ready (bigger lockdown)
var glitch_t := 0.0     # VEX's glitch wave: my screen is broken
const CHAIN_CHARGES := 2   # REEL: F and Q can each be used 2 times, one comes back every 12 s
var f_charges := CHAIN_CHARGES
var q_charges := CHAIN_CHARGES
var slam_t := 0.0       # BASTION's Q: in the air, slams down when it reaches 0
var charge_t := 0.0     # BASTION's X: charging the steel-fist blast
const CHARGE_TIME := 0.7
var step_hit := []      # enemies the shadow trail already hurt this time
const STEP_TIME := 5.0
const STEP_SPEED := 1.6
const STEP_DMG := 25
const FRENZY_COST := 18
const FRENZY_SPEED := 1.35
const FRENZY_FIRE := 0.6   # time between shots x0.6
const SCENT_TIME := 6.0
const SCENT_RANGE := 750.0
const SCENT_SPEED := 1.15
var human_hp := 100     # FENIR: HP he had when he turned into the wolf (he gets it back after)
var leap_t := 0.0       # FENIR wolf F: feral leap in the air
var leap_from := Vector2.ZERO
var leap_to := Vector2.ZERO
var rend_t := 0.0       # FENIR wolf Q: savage rend time left
var rend_tick := 0.0
var bleed_t := 0.0      # bleeding from SAVAGE REND: -3 HP every 0.2 s (15 HP/s)
var bleed_tick := 0.0
var bleed_from = null
const LEAP_TIME := 0.55
const LEAP_DIST := 400.0
const LEAP_PATH_DMG := 25
const POUNCE_DMG := 20
const POUNCE_STUN := 1.0
const REND_TIME := 2.5
const REND_DMG := 6        # every 0.25 s
const REND_RANGE := 95.0
const BLEED_TIME := 3.0
const LEAP_CD := 8.0
const REND_CD := 10.0


## FENIR wolf F: leap over walls toward where he aims, landing on a free spot.
func _feral_leap(dist := LEAP_DIST) -> void:
	var to: Vector2 = global_position + aim_dir * dist
	if game.in_arena_pos(global_position):
		var c: Vector2 = game.arena_center_at(global_position)
		var lim: float = (game.ARENA_HALF - 1.5) * game.TILE
		to = Vector2(clampf(to.x, c.x - lim, c.x + lim), clampf(to.y, c.y - lim, c.y + lim))
	else:
		to.x = clampf(to.x, game.TILE * 1.5, (game.mcols - 1.5) * game.TILE)
		to.y = clampf(to.y, game.TILE * 1.5, (game.mrows - 1.5) * game.TILE)
	var land := global_position
	for i in 20:   # come back toward him until the spot is free
		var p: Vector2 = to.lerp(global_position, i / 20.0)
		if game.is_free(p) and game.is_free(p + Vector2(10, 0)) and game.is_free(p - Vector2(10, 0)) and game.is_free(p + Vector2(0, 10)) and game.is_free(p - Vector2(0, 10)):
			land = p
			break
	leap_from = global_position
	leap_to = land
	leap_t = LEAP_TIME
	lunge_hit = []
	collision_mask = 0   # flies over walls
	game.on_ability_used(self)


## Every frame of the leap: fly along the arc, hit enemies under the path.
func _leap_tick(delta: float) -> void:
	leap_t -= delta
	var k := clampf(1.0 - leap_t / LEAP_TIME, 0.0, 1.0)
	global_position = leap_from.lerp(leap_to, k)
	velocity = Vector2.ZERO
	if sandleap:   # NEKHBET: no damage; landing makes the next shot quick and stronger
		if leap_t <= 0:
			leap_t = 0.0
			collision_mask = 6
			sandleap = false
			leap_buff_t = LEAP_BUFF
			fire_cd = 0.0
			game.add_zone("sanddust", global_position, team)
		return
	if ascend:   # AZRAEL: no damage, a holy trail behind him
		game.azrael_trail(self)
		if leap_t <= 0:
			leap_t = 0.0
			collision_mask = 6
			ascend = false
		return
	_lunge_hits(LEAP_PATH_DMG, 45.0)
	if leap_t <= 0:   # pounce: damage and a short stun where he lands
		leap_t = 0.0
		collision_mask = 6
		game.add_blast(global_position)
		for u in game.units:
			if u.team != team and u.alive and u.global_position.distance_to(global_position) < 80.0:
				u.take_hit(POUNCE_DMG, self)
				u.stun_t = maxf(u.stun_t, POUNCE_STUN)


## FENIR wolf Q: claws rake forward 4 times a second for 2.5 s; hit enemies bleed.
func _rend_tick(delta: float) -> void:
	rend_t -= delta
	rend_tick -= delta
	if rend_tick > 0:
		return
	rend_tick = 0.25
	claw_t = 0.2
	for u in game.units:
		var to: Vector2 = u.global_position - global_position
		if u.team != team and u.alive and to.length() < REND_RANGE and to.normalized().dot(aim_dir) > 0.2:
			u.take_hit(REND_DMG, self)
			u.bleed_t = BLEED_TIME
			u.bleed_from = self
	game.hit_critter(global_position + aim_dir * 50.0, 0.6, team, REND_DMG)


## FENIR: a kill or an assist during BLOOD FRENZY gives back the HP he paid.
func frenzy_refund() -> void:
	if frenzy_cost > 0 and alive:
		hp = mini(max_hp(), hp + frenzy_cost)
		frenzy_cost = 0


## Most HP this soldier can have now (FENIR's wolf has 250).
func max_hp() -> int:
	return WOLF_HP if wolf_t > 0 else MAX_HP
var crouching := false  # hold Ctrl: bend down and walk slowly
var jump_t := 0.0       # Space: time left in the air
const JUMP_TIME := 0.6
const CROUCH_SPEED := 0.45
const ULT_KILLS := 8
var wind_t := 0.0       # wind gust effect is showing
var knock := Vector2.ZERO   # pushed back by wind
var keys_was := {}      # E / Q last frame (to catch a new press)
const WIND_RANGE := 140.0   # pixels (about 4 tiles)
const WIND_DAMAGE := 10
var shield_t := 0.0
var iron_hp := 0.0    # GALLAHAD: what is left of his iron bastion HP
var iron_t := 0.0
const IRON_HP := 100.0
const IRON_TIME := 10.0
var armor := 0.0      # BRUNO's shields: extra HP lost before real HP (50 per shield)
const ARMOR_MAX := 200.0
var ghost_t := 0.0
var plant_t := 0.0       # STORM FLAG: planting / pulling out the flag (seconds held)
var sf_credits := 800
var sf_big := ""         # STORM FLAG: the guns I bought this round
var sf_small := "spark"
var spray_n := 0      # person: shots in a row while holding fire (the more, the more the bullets drift)
var spray_t := 0.0    # time left before the spray counter resets
var cur_gun := "standard"   # the gun in my hands (players pick theirs on the GUN board)
var cur_skin := "default"   # skin on that gun (GUN board, right click)
var cur_buddy := ""         # gun buddy charm (from a bundle)
static var chatting := false   # typing in the chat box (P): no moving / shooting
static var flag_hand := false  # STORM FLAG (person): C = hold the flag in my hands (no shooting); only then V drops it
static var buy_want := ""
static var sf_act := ""      # STORM FLAG one-shot action "n|cmd" (drop / pick / request / gift)    # STORM FLAG: the gun I clicked in the buy menu
static var gun_slot := 0     # me: 0 = big gun (key 1), 1 = small gun (key 2), 2 = knife (key 3)
var sub_t := 0.0         # KIFF's F: under the ground (seconds left)
var trail_t := 0.0
const SUB_SPEED := 1.15
var tp_t := 0.0          # SHADE's X: shadow step, teleports when it reaches 0
var tp_to := Vector2.ZERO
var rapid_t := 0.0
# REX: F flash (blinds), Q fire bow (3 arrows + burning), X sun beam
var blind_t := 0.0
var burn_t := 0.0
var burn_tick := 0.0
var burn_from = null
var arrows_left := 0
var arrow_t := 0.0
var beam_t := 0.0
var beam_hit := []
const BLIND_TIME := 2.0
const BEAM_TIME := 2.0
const BEAM_LEN := 760.0
const BEAM_DAMAGE := 40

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
	collision_mask = 6    # only bump into walls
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
	if is_player or role != "attack" or game.cars_on():   # cable car map: no middle lanes (it's the sea)
		return
	var h: float = game.mrows * game.TILE
	var ys := [64.0, h / 2.0, h - 64.0]
	waypoint = Vector2(game.mcols * game.TILE / 2.0, ys.pick_random())


func _physics_process(delta: float) -> void:
	if puppet:
		# On a friend's computer the host moves everyone; we only draw.
		queue_redraw()
		return
	if game.game_over:
		return
	if not alive:
		if reb_window > 0:   # NEKHBET: Sands of Rebirth, press X within 2.5 s of dying
			reb_window -= delta
			var xi: bool = _input_now().get("ult", false)
			if not xi:
				reb_armed = true
			elif reb_armed:
				_rebirth()
				return
		if game.g_out_of(team) or game.plant:   # SWORDSMAN tournament: your team lost / STORM FLAG: one life a round
			return
		respawn_t -= delta
		if respawn_t <= 0:
			_respawn()
		return
	fire_cd -= delta
	spray_t -= delta
	skill_cd = maxf(skill_cd - delta, 0.0)
	skill2_cd = maxf(skill2_cd - delta, 0.0)
	if ability == "chain" or ability == "toxic":   # REEL / HEZA: the cooldown refills one charge at a time
		var a2: Dictionary = Abilities.LIST.get(ability, {})
		if f_charges < CHAIN_CHARGES and skill_cd <= 0:
			f_charges += 1
			if f_charges < CHAIN_CHARGES:
				skill_cd = a2.get("cd", 12.0)
		if ability == "chain" and q_charges < CHAIN_CHARGES and skill2_cd <= 0:
			q_charges += 1
			if q_charges < CHAIN_CHARGES:
				skill2_cd = a2.get("cd2", 12.0)
	if admin:
		skill_cd = 0.0
		skill2_cd = 0.0
		ult_kills = ULT_KILLS
		fox_kills = FOX_KILLS   # ASTRAT kitsune: Forest Domain always ready too
	lock_t = maxf(lock_t - delta, 0.0)
	stun_t = maxf(stun_t - delta, 0.0)
	slow_t = maxf(slow_t - delta, 0.0)
	reveal_t = maxf(reveal_t - delta, 0.0)
	if iron_t > 0:   # GALLAHAD's extra HP runs out: take back what is left of it
		iron_t -= delta
		iron_hp = minf(iron_hp, armor)
		if iron_t <= 0:
			armor = maxf(armor - iron_hp, 0.0)
			iron_hp = 0.0
	mute_t = maxf(mute_t - delta, 0.0)
	corrode_t = maxf(corrode_t - delta, 0.0)
	leap_buff_t = maxf(leap_buff_t - delta, 0.0)
	if sand_t > 0:   # NEKHBET's sandstorm: damage over time
		sand_t = maxf(sand_t - delta, 0.0)
		sand_tick -= delta
		if sand_tick <= 0 and not (game.together and not game.is_host):
			sand_tick = 0.6
			take_hit(SAND_DMG, sand_from if is_instance_valid(sand_from) else null)
			if not alive:
				return
	if reb_phase > 0:   # NEKHBET's rebirth: rising, sand form, then judgement
		reb_t -= delta
		if reb_t <= 0:
			if reb_phase == 1:
				reb_phase = 2
				reb_t = REB_ETHER
			elif reb_phase == 2:
				_reb_return()
			elif not (game.together and not game.is_host):   # no kill or assist in time: she falls
				reb_phase = 0
				reb_t = 0.0
				hp = 0
				_die(null)
				return
	if gather_t > 0:   # ASTRAT kitsune: the nine tails' fire goes off
		gather_t -= delta
		if gather_t <= 0:
			gather_t = 0.0
			game.astrat_ninefire(self)
	damp_t = maxf(damp_t - delta, 0.0)
	if volt_t > 0:   # MIGU's speed boost: the meter runs down, then it has to recharge
		volt_t = maxf(volt_t - delta, 0.0)
		if volt_t <= 0:
			skill_cd = Abilities.LIST["volt"].cd
	if shock_t > 0:   # MIGU's wire: -5 HP every second
		shock_t = maxf(shock_t - delta, 0.0)
		shock_tick -= delta
		if shock_tick <= 0 and shock_t > 0 and not (game.together and not game.is_host):
			shock_tick = 1.0
			take_hit(game.WIRE_DMG, shock_from)
	glitch_t = maxf(glitch_t - delta, 0.0)
	claw_t = maxf(claw_t - delta, 0.0)
	frenzy_t = maxf(frenzy_t - delta, 0.0)
	if frenzy_t <= 0:
		frenzy_cost = 0
	scent_t = maxf(scent_t - delta, 0.0)
	haste_t = maxf(haste_t - delta, 0.0)
	rise_t = maxf(rise_t - delta, 0.0)
	if bleed_t > 0 and not puppet:   # FENIR's savage rend: bleeding 15 HP/s
		bleed_t -= delta
		bleed_tick -= delta
		if bleed_tick <= 0:
			bleed_tick = 0.2
			take_hit(3, bleed_from)
	if rend_t > 0 and not puppet and alive:
		_rend_tick(delta)
	jump_t = maxf(jump_t - delta, 0.0)
	wind_t = maxf(wind_t - delta, 0.0)
	dash_t = maxf(dash_t - delta, 0.0)
	shield_t = maxf(shield_t - delta, 0.0)
	ghost_t = maxf(ghost_t - delta, 0.0)
	if slam_t > 0:   # BASTION's leap-slam: lands and hits the ground
		slam_t -= delta
		if slam_t <= 0 and alive:
			game.bastion_slam(self)
	if charge_t > 0:   # BASTION's blast: fires when charged
		charge_t -= delta
		if charge_t <= 0 and alive:
			game.bastion_blast(self)
	if step_t > 0:   # ANNIE's dark step: a trail of shadows behind her
		step_t -= delta
		step_tick -= delta
		if step_tick <= 0:
			step_tick = 0.06
			game.add_dark_step(global_position, team, game.units.find(self))
	if sub_t > 0:   # KIFF under the ground: leave a water trail, come up when time runs out
		sub_t -= delta
		trail_t -= delta
		if trail_t <= 0:
			trail_t = 0.12
			game.add_trail(global_position, team)
		if sub_t <= 0 or not alive:
			_surface()
	if tp_t > 0:
		tp_t -= delta
		if tp_t <= 0:
			tp_t = 0.0
			if alive and not gone and game.is_free(tp_to):
				global_position = tp_to
				velocity = Vector2.ZERO
	rapid_t = maxf(rapid_t - delta, 0.0)
	blind_t = maxf(blind_t - delta, 0.0)
	if burn_t > 0:   # burning: -3 HP every half second
		burn_t -= delta
		burn_tick -= delta
		if burn_tick <= 0:
			burn_tick = 0.5
			take_hit(3, burn_from)
	if arrows_left > 0:   # REX's fire bow: 3 arrows in a row
		arrow_t -= delta
		if arrow_t <= 0:
			arrow_t = 0.15
			arrows_left -= 1
			_shoot_arrow()
	if beam_t > 0:
		beam_t = maxf(beam_t - delta, 0.0)
		_beam_tick()
	if not alive:
		return
	if is_player:
		_player_control()
	else:
		_bot_control(delta)
	if is_player and aiming(_input_now()):   # aiming with the reticle: walk a bit slower
		velocity *= 0.85
	if is_player and _input_now().get("scope", false) and Guns.get_gun(cur_gun).get("ads", false):   # NOVA scoped: walk slower
		velocity *= 0.8
	if reb_phase == 2:   # NEKHBET's sand form: faster
		velocity *= REB_SPEED
	if sand_t > 0:   # NEKHBET's sandstorm: slower
		velocity *= SAND_SLOW
	if stun_t > 0 or charge_t > 0 or reb_phase == 1 or game.cam_open(self):   # KAI's air blast: frozen / ASSOX looking through his camera
		velocity = Vector2.ZERO
	elif game.in_tide(global_position, team):   # KIFF's water wall: slow
		velocity *= TIDE_SLOW
	elif slow_t > 0 or game.in_roots(global_position, team):   # NAYAR's roots / fox: slow
		velocity *= game.ROOT_SLOW
	velocity *= game.tox_slow(global_position, team)   # HEZA's gas: slower
	if game.in_orb(global_position, team):   # MIGU's electric orb: 3 times slower
		velocity *= game.ORB_SLOW
	if game.arena_slowed(self):   # ASSOX's arena: half speed
		velocity *= game.ARENA_SLOW
	var dc = game.domain_at(global_position, team)
	if dc != null:   # ASSOX's domain: slowed, pulled to the middle, can't get out
		var to_c: Vector2 = dc - global_position
		velocity *= 0.5
		if to_c.length() > 24.0:
			velocity += to_c.normalized() * game.DOMAIN_PULL
		var nxt: Vector2 = global_position + velocity * delta - dc
		if nxt.length() > game.DOMAIN_R - 12.0:
			var outd := nxt.normalized()
			velocity -= outd * maxf(velocity.dot(outd), 0.0)
		knock = Vector2.ZERO
	var gw: Array = game.grav_at(global_position, team)
	if not gw.is_empty():   # RIO's gravity: pulled to the middle (the well also won't let you out)
		var to_g: Vector2 = gw[0] - global_position
		if gw[1] == "well":
			velocity *= 0.5
			if to_g.length() > 24.0:
				velocity += to_g.normalized() * game.WELL_PULL
			var gn: Vector2 = global_position + velocity * delta - gw[0]
			if gn.length() > game.WELL_R - 12.0:
				var go := gn.normalized()
				velocity -= go * maxf(velocity.dot(go), 0.0)
			knock = Vector2.ZERO
		else:
			velocity *= game.ANCHOR_SLOW
			if to_g.length() > 20.0:
				velocity += to_g.normalized() * game.ANCHOR_PULL
	if knock.length() > 5:
		velocity += knock
		knock *= exp(-delta * 6.0)
	else:
		knock = Vector2.ZERO
	var rp = game.ride_pos(self)
	if rp != null:   # CABLE CAR: riding over the sea
		global_position = rp
		velocity = Vector2.ZERO
	else:
		if game.plant and plant_t > 0:   # STORM FLAG: you stand still while planting / pulling
			velocity = Vector2.ZERO
		move_and_slide()
	queue_redraw()


# ---------- players ----------

## Reads this computer's keyboard and mouse. Used for your own soldier,
## and sent to the host when you play Together.
static func read_local_input(from: Vector2, mouse: Vector2) -> Dictionary:
	var k := func(key: Key) -> bool: return not chatting and Input.is_physical_key_pressed(key)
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
	if fps:
		# First person: W walks where you look, A / D step to the side, aim = look.
		var fwd := Vector2.from_angle(fps_yaw)
		var side := fwd.rotated(PI / 2)
		dir = fwd * -dir.y + side * dir.x
		to_mouse = fwd * 100.0
	var inp := {
		"dir": dir.normalized(),
		"aim": to_mouse.normalized() if to_mouse.length() > 2 else Vector2.ZERO,
		"fire": not chatting and not flag_hand and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT),
		"scope": not chatting and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT),
		"jump": k.call(KEY_SPACE),
		"crouch": k.call(KEY_CTRL),
		"take": k.call(KEY_E),
		"score": k.call(KEY_Q),
		"run": k.call(KEY_SHIFT),
		"skill": k.call(KEY_F),
		"ult": k.call(KEY_X),
		"pitch": fps_pitch if fps else 0.0,
		"gun": Guns.slot_gun(gun_slot),
		"reload": k.call(KEY_R),
		"buy": buy_want,
		"act": sf_act,
		"skin": Guns.skin_of(Guns.slot_gun(gun_slot)),
		"buddy": Guns.buddy(Guns.slot_gun(gun_slot)),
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
		inp.skill = inp.skill or t.get("skill", false)
		inp.ult = inp.ult or t.get("ult", false)
	return inp


## True if this soldier is played on this computer (not by a friend).
func is_local() -> bool:
	return peer_id == 0 or peer_id == game.multiplayer.get_unique_id()


func _input_now() -> Dictionary:
	if is_local():
		return read_local_input(global_position, get_global_mouse_position())
	return net_in


## Hold E to take the enemy flag.
func reload_key_down() -> bool:
	return _input_now().get("reload", false)


func take_key_down() -> bool:
	return _input_now().get("take", false)


## Hold Q at home to score.
func score_key_down() -> bool:
	return _input_now().get("score", false)


func _player_control() -> void:
	var inp := _input_now()
	var dir := Vector2(inp.get("dir", Vector2.ZERO)).limit_length(1.0)
	var delta := get_physics_process_delta_time()
	crouching = inp.get("crouch", false) and jump_t <= 0
	if inp.get("jump", false) and jump_t <= 0 and not crouching and damp_t <= 0:
		jump_t = JUMP_TIME
	running = inp.get("run", false) and dir != Vector2.ZERO and not tired and energy > 0 and not crouching and damp_t <= 0
	if running:
		energy = maxf(energy - delta / RUN_TIME, 0.0)
		if energy <= 0:
			tired = true
	else:
		energy = minf(energy + delta / REFILL_TIME, 1.0)
		if energy >= 1.0:
			tired = false
	if is_player and (Guns.LIST.has(inp.get("gun", "")) or inp.get("gun", "") == "knife") \
			and (not game.plant or inp.get("gun", "") in [sf_big, sf_small, "knife"]):
		cur_gun = inp.gun
		var sk: String = inp.get("skin", "default")
		cur_skin = sk if Guns.SKINS.has(sk) else "default"
		var bd: String = inp.get("buddy", "")
		cur_buddy = bd if Guns.BUDDIES.has(bd) else ""
	velocity = dir * speed * Guns.get_gun(cur_gun).move * (RUN_BOOST if running else (CROUCH_SPEED if crouching else 1.0))
	if dir != Vector2.ZERO:
		dash_dir = dir
	var a: Dictionary = Abilities.LIST.get(ability, {})
	if a.get("keys", false) and not game.swd:   # SWORDSMAN: no skills
		# KAI: F = dash, Q = wind (X = air lock). E only takes the flag.
		var f_now: bool = inp.get("skill", false)
		var f_new: bool = f_now and not keys_was.get("f", false) and mute_t <= 0 and not reb_busy()
		var q_new: bool = inp.get("score", false) and not keys_was.get("q", false) and mute_t <= 0 and not reb_busy()
		keys_was = {"f": f_now, "q": inp.get("score", false), "x": keys_was.get("x", false)}
		if f_new and (skill_cd <= 0 or ((ability == "chain" or ability == "toxic") and f_charges > 0)):
			if ability == "heal":
				skill_cd = a.cd
				_throw_lob("potion")
			elif ability == "rapid":
				skill_cd = a.cd
				_throw_lob("flash")
			elif ability == "ghost":
				skill_cd = a.cd
				_throw_crows()
			elif ability == "water":
				if sub_t > 0:
					_surface()   # F again: come up here
				else:
					sub_t = a.time
					trail_t = 0.0
					game.on_ability_used(self)
			elif ability == "shield":
				_use_ally_shield()
			elif ability == "eyes":   # ASSOX: the draining eye
				skill_cd = a.cd
				game.assox_siphon(self)
			elif ability == "nature":   # NAYAR: roots come out of the ground in front of her
				skill_cd = a.cd
				game.nayar_roots(self)
			elif ability == "ninja":   # ANNIE: a clone of her
				skill_cd = a.cd
				game.annie_clone(self)
			elif ability == "scan":   # VEX: mute wave
				skill_cd = a.cd
				game.vex_mute(self)
			elif ability == "chain":   # REEL: chain, then F again dashes to the hooked enemy
				if game.reel_hooked(self, "dash"):
					game.reel_second(self, "dash")
				elif f_charges > 0 and not game.reel_busy(self, "dash"):
					if f_charges == CHAIN_CHARGES:
						skill_cd = a.cd
					f_charges -= 1
					game.reel_throw(self, "dash")
			elif ability == "volt":   # MIGU: speed boost on, or F again to stop early
				if volt_t > 0:
					skill_cd = a.cd * (1.0 - volt_t / VOLT_TIME)
					volt_t = 0.0
				else:
					volt_t = VOLT_TIME
					game.on_ability_used(self)
			elif ability == "toxic":   # HEZA: hidden acid trap (2 charges)
				if f_charges > 0:
					if f_charges == CHAIN_CHARGES:
						skill_cd = a.cd
					f_charges -= 1
					game.heza_trap(self)
			elif ability == "void":   # NEXUS: black hole that swallows enemy bullets
				skill_cd = a.cd
				game.nexus_black_hole(self)
			elif ability == "grav":   # RIO: dampen field
				skill_cd = a.cd
				game.rio_dampen(self)
			elif ability == "steel":   # BASTION: steel wall
				skill_cd = a.cd
				game.bastion_wall(self)
			elif ability == "reaper" and wolf_t > 0:   # THANATOS as Death: charge forward with the scythe
				skill_cd = REAP_CD
				dash_dir = aim_dir
				dash_t = 0.25
				game.thanatos_reap(self)
			elif ability == "reaper":   # THANATOS: tactical smoke grenade
				skill_cd = a.cd
				_throw_lob("smoke")
			elif ability == "iron":   # GALLAHAD: sword slash wave
				skill_cd = a.cd
				game.gallahad_slash(self)
			elif ability == "anubis":   # NEKHBET: jackal's leap, melts into sand and leaps over low walls
				if leap_t <= 0:
					skill_cd = a.cd
					sandleap = true
					_feral_leap(SANDLEAP_DIST)
					game.add_zone("sanddust", global_position, team)
			elif ability == "angel":   # AZRAEL: heavenly ascend, a wing jump over walls leaving a holy trail
				if leap_t <= 0 and rise_t <= 0:
					skill_cd = a.cd
					ascend = true
					_feral_leap(ASCEND_DIST)
			elif ability == "fox" and wolf_t > 0:   # ASTRAT kitsune: tail bind
				skill_cd = BIND_CD
				game.astrat_bind(self)
			elif ability == "fox":   # ASTRAT: mirage step, dash and leave a fox decoy
				skill_cd = a.cd
				if dir == Vector2.ZERO:
					dash_dir = aim_dir
				dash_t = a.time
				game.astrat_decoy(self, dash_dir)
			elif ability == "wolf" and wolf_t > 0:   # FENIR wolf: feral leap
				skill_cd = LEAP_CD
				_feral_leap()
			elif ability == "wolf":   # FENIR: blood frenzy, pay HP to go faster
				skill_cd = a.cd
				frenzy_cost = mini(FRENZY_COST, hp - 1)
				hp -= frenzy_cost
				frenzy_t = a.time
				game.on_ability_used(self)
			else:
				if dir == Vector2.ZERO:
					dash_dir = aim_dir
				_use_ability()
		if q_new and not game.can_score(self):
			if ability == "shield":
				if is_instance_valid(my_grenade) and not my_grenade.exploded:
					my_grenade._explode()   # Q again: blow it up now
					my_grenade = null
				elif skill2_cd <= 0:
					_throw_grenade()
			elif ability == "heal":
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 10.0)
					_throw_lob("pollen")
			elif ability == "rapid":
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 15.0)
					arrows_left = 3
					arrow_t = 0.0
					game.on_ability_used(self)
			elif ability == "ghost":
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 15.0)
					ghost_t = a.time
					game.on_ability_used(self)
			elif ability == "water":
				if skill2_cd <= 0 and sub_t <= 0:
					skill2_cd = a.get("cd2", 15.0)
					game.add_tide(global_position + aim_dir * 80.0, aim_dir.orthogonal(), team)
					game.on_ability_used(self)
			elif ability == "eyes":   # ASSOX: place the camera eye, then Q opens / closes its view
				game.assox_camera_key(self)
			elif ability == "fox" and wolf_t > 0:   # ASTRAT kitsune: nine-tails fire (gathers, then blasts)
				if skill2_cd <= 0 and gather_t <= 0:
					skill2_cd = NINE_CD
					gather_t = GATHER_TIME
					game.on_ability_used(self)
			elif ability == "anubis":   # NEKHBET: sandstorm shroud
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 16.0)
					game.nekhbet_sand(self)
			elif ability == "angel":   # AZRAEL: celestial ward
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 15.0)
					game.azrael_ward(self)
			elif ability == "reaper":   # THANATOS: suppressive sweep
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 17.0)
					game.thanatos_sweep(self)
			elif ability == "fox":   # ASTRAT: foxfire ping
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 14.0)
					game.astrat_foxfire(self)
			elif ability == "wolf":   # FENIR: blood scent (human) / howl (wolf)
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 10.0)
					if wolf_t > 0:   # FENIR wolf: savage rend
						skill2_cd = REND_CD
						rend_t = REND_TIME
						rend_tick = 0.0
						game.on_ability_used(self)
					else:
						scent_t = SCENT_TIME
						game.on_ability_used(self)
			elif ability == "ninja":   # ANNIE: dark step (Q again stops it early)
				if step_t > 0:
					step_t = 0.0
				elif skill2_cd <= 0:
					skill2_cd = a.get("cd2", 12.0)
					step_t = STEP_TIME
					step_tick = 0.0
					step_hit = []
					game.on_ability_used(self)
			elif ability == "scan":   # VEX: throw the ping disc
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 10.0)
					_throw_lob("ping")
			elif ability == "chain":   # REEL: chain, then Q again pulls the hooked enemy
				if game.reel_hooked(self, "pull"):
					game.reel_second(self, "pull")
				elif q_charges > 0 and not game.reel_busy(self, "pull"):
					if q_charges == CHAIN_CHARGES:
						skill2_cd = a.get("cd2", 12.0)
					q_charges -= 1
					game.reel_throw(self, "pull")
			elif ability == "volt":   # MIGU: electric wire
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 15.0)
					game.migu_wire(self)
			elif ability == "toxic":   # HEZA: gas canister
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 15.0)
					_throw_lob("miasma")
			elif ability == "void":   # NEXUS: Q opens the portal map (main.gd), no wind here
				pass
			elif ability == "grav":   # RIO: grav anchor
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 10.0)
					game.rio_anchor(self)
			elif ability == "iron":   # GALLAHAD: iron bastion, +100 HP for a while
				if skill2_cd <= 0:
					skill2_cd = a.get("cd2", 25.0)
					iron_hp = IRON_HP
					iron_t = IRON_TIME
					armor = minf(armor + IRON_HP, ARMOR_MAX + IRON_HP)
					game.on_ability_used(self)
			elif ability == "steel":   # BASTION: leap up, slam down
				if skill2_cd <= 0 and slam_t <= 0:
					skill2_cd = a.get("cd2", 10.0)
					jump_t = JUMP_TIME
					slam_t = JUMP_TIME
					game.on_ability_used(self)
			elif ability == "nature":   # NAYAR: one toxic mushroom at a time
				if skill2_cd <= 0 and not game.has_shroom(self):
					skill2_cd = a.get("cd2", 7.0)
					game.nayar_shroom(self)
			elif skill2_cd <= 0:
				_use_wind()
		var x_now: bool = inp.get("ult", false)
		if ability == "anubis" and x_now and not keys_was.get("x", false) and reb_phase == 2 and reb_t <= REB_ETHER - REB_ETHER_MIN:
			_reb_return()   # NEKHBET: X again ends the sand form early
		if x_now and not keys_was.get("x", false) and mute_t <= 0 and (ult_kills >= ULT_KILLS or orbs > 0 or (ability == "fox" and wolf_t > 0 and (fox_kills >= FOX_KILLS or game.forest_ally_ready(self)))) and ability != "heal" and ability != "ghost" and ability != "water" and ability != "angel" and ability != "anubis":   # Mia's X: the recall panel (main.gd)
			if ability == "shield":
				ult_kills = 0
				armor = maxf(armor, 150.0)   # 3 shields x 50 HP
				game.on_ability_used(self)
			elif ability == "eyes":   # ASSOX: the ocular arena (only if enemies are close)
				if game.assox_domain(self):
					ult_kills = 0
			elif ability == "scan":   # VEX: glitch wave
				ult_kills = 0
				game.vex_glitch(self)
			elif ability == "chain":   # REEL: binding chain
				ult_kills = 0
				game.reel_throw(self, "bind")
			elif ability == "volt":   # MIGU: 3 electric orbs, one per press
				if orbs <= 0:
					ult_kills = 0
					orbs = 3
				orbs -= 1
				_throw_lob("orb")
			elif ability == "toxic":   # HEZA: biohazard lockdown
				ult_kills = 0
				game.heza_bio(self)
			elif ability == "void":   # NEXUS: rift prison (only if an enemy is in reach)
				if game.nexus_rift(self):
					ult_kills = 0
			elif ability == "grav":   # RIO: singularity well
				ult_kills = 0
				game.rio_well(self)
			elif ability == "iron":   # GALLAHAD: iron eclipse
				ult_kills = 0
				game.gallahad_eclipse(self)
			elif ability == "steel":   # BASTION: charge the steel-fist blast
				if charge_t <= 0:
					ult_kills = 0
					charge_t = CHARGE_TIME
					game.on_ability_used(self)
			elif ability == "ninja":   # ANNIE: ghostly decoys
				ult_kills = 0
				game.annie_decoys(self)
			elif ability == "nature":   # NAYAR: the ancient grove
				ult_kills = 0
				game.nayar_grove(self)
			elif ability == "fox" and wolf_t > 0:   # ASTRAT kitsune: forest domain, then X again brings a teammate
				if game.forest_ally_ready(self):
					game.astrat_ally(self)
				elif fox_kills >= FOX_KILLS and game.astrat_forest(self):
					fox_kills = 0
			elif ability == "wolf" or ability == "fox" or ability == "reaper":   # FENIR: apex wolf / ASTRAT: kitsune / THANATOS: Death
				if wolf_t <= 0:
					ult_kills = 0
					human_hp = hp
					wolf_t = 1.0   # stays a wolf until the wolf's 250 HP are gone
					hp = WOLF_HP
					skill_cd = 0.0
					skill2_cd = 0.0
					game.add_blast(global_position)
					game.on_ability_used(self)
			elif ability == "rapid":
				ult_kills = 0
				beam_t = BEAM_TIME
				beam_hit = []
				game.on_ability_used(self)
			else:
				_use_air_blast()
		keys_was["x"] = x_now
	elif inp.get("skill", false) and ability != "" and skill_cd <= 0 and not game.swd:
		_use_ability()
	if wolf_t > 0 and ability != "reaper":
		velocity *= WOLF_SPEED
	if leap_t > 0:
		_leap_tick(get_physics_process_delta_time())
	if frenzy_t > 0:
		velocity *= FRENZY_SPEED
	if volt_t > 0 and damp_t <= 0:
		velocity *= VOLT_SPEED
	if scent_t > 0:
		velocity *= SCENT_SPEED
	if haste_t > 0:
		velocity *= HASTE_SPEED
	if rise_t > 0:   # AZRAEL rising: hangs in the air
		velocity = Vector2.ZERO
	if step_t > 0:
		velocity *= STEP_SPEED
	if gather_t > 0:   # ASTRAT kitsune: slow while the tails gather fire
		velocity *= 0.35
	if damp_t > 0:   # RIO's dampen field: no dash
		dash_t = 0.0
	if dash_t > 0:
		velocity = dash_dir * speed * (3.2 if leaping else 4.5)
		if ability == "wolf" and not leaping:
			_lunge_hits(LUNGE_DMG, 50.0)
	elif leaping:   # FENIR wolf landed: everyone close takes damage
		leaping = false
		game.add_blast(global_position)
		for u in game.units:
			if u.team != team and u.alive and u.global_position.distance_to(global_position) < 95.0:
				u.take_hit(LEAP_DMG, self)
	if tp_t > 0:   # SHADE's X: standing still while the shadow step charges
		velocity = Vector2.ZERO
	if sub_t > 0:   # KIFF swims a little faster under the ground
		velocity *= SUB_SPEED
	var aim: Vector2 = inp.get("aim", Vector2.ZERO)
	if aim != Vector2.ZERO:
		aim_dir = aim.normalized()
	aim_pitch = inp.get("pitch", 0.0)
	if reb_busy():   # NEKHBET rising / in sand form: can't attack
		pass
	elif wolf_t > 0 and ability != "reaper":   # FENIR's wolf: claws, no gun (THANATOS as Death keeps his gun)
		if inp.get("fire", false) and fire_cd <= 0 and lock_t <= 0:
			fire_cd = 0.5 * (FRENZY_FIRE if frenzy_t > 0 else 1.0)
			claw_t = 0.25
			for u in game.units:
				var to: Vector2 = u.global_position - global_position
				if u.team != team and u.alive and to.length() < CLAW_RANGE and to.normalized().dot(aim_dir) > 0.35:
					u.take_hit(CLAW_DMG, self)
			game.hit_critter(global_position + aim_dir * 45.0, 0.6, team, CLAW_DMG)
	elif game.swd:   # SWORDSMAN: a sword swing, no gun
		if inp.get("fire", false) and fire_cd <= 0 and sub_t <= 0 and lock_t <= 0:
			fire_cd = game.SWORD_CD * (FRENZY_FIRE if frenzy_t > 0 else 1.0)
			_sword_swing()
	elif cur_gun == "knife":   # the knife: a stab in front
		if inp.get("fire", false) and fire_cd <= 0 and sub_t <= 0 and lock_t <= 0 and not (is_player and is_local() and game.recall_ui_open()):
			fire_cd = 1.0 / Guns.KNIFE.rate * (FRENZY_FIRE if frenzy_t > 0 else 1.0)
			shot_mult = LEAP_BONUS if leap_buff_t > 0 else 1.0
			_knife_stab()
			shot_mult = 1.0
			leap_buff_t = 0.0
	elif is_player and _ammo_tick(inp):
		pass   # reloading or empty: no shot
	elif inp.get("fire", false) and fire_cd <= 0 and sub_t <= 0 and not (is_player and is_local() and game.recall_ui_open()):
		var g: Dictionary = Guns.get_gun(cur_gun)
		if is_player:
			ammo[cur_gun] = ammo_left() - 1
		var spread: float = g.spread
		if g.get("scope", false) and not inp.get("scope", false):
			spread = HIP_SPREAD   # sniper without the scope: not accurate
		var ms := move_spread() if is_player else 0.0   # person: moving = bullets fly wild, standing still = accurate
		var aimed: bool = is_player and aiming(inp)   # person: right click on a gun without a scope = aim with a reticle, more accurate
		if aimed:
			spread *= 0.4
			ms *= 0.6
		spread += ms
		# person: holding fire too long = the bullets drift (first 2 shots stay accurate, then they climb and wander)
		if spray_t <= 0.0:
			spray_n = 0
		spray_n += 1
		var drift := 0.0
		var climb := 0.0
		if is_player and int(g.pellets) == 1 and not g.get("scope", false):
			var k := clampf((spray_n - 2) / 10.0, 0.0, 1.0)
			var am := 0.5 if aimed else 1.0   # aiming keeps the spray tighter
			spread += k * 0.05 * am
			drift = sin(spray_n * 0.7) * k * 0.06 * am  # sways left and right
			climb = k * 0.07 * am                        # goes up
		var p0 := aim_pitch
		shot_mult = LEAP_BONUS if leap_buff_t > 0 else 1.0   # NEKHBET: the shot right after her sand leap
		for i in int(g.pellets):
			aim_pitch = p0 + randf_range(-ms, ms) * 0.6 + climb
			_shoot(aim_dir.rotated(randf_range(-spread, spread) + drift), g)
		aim_pitch = p0
		shot_mult = 1.0
		leap_buff_t = 0.0
		spray_t = 1.0 / float(g.rate) + 0.25
		fire_cd = 1.0 / g.rate * (0.4 if rapid_t > 0 else 1.0) * (FRENZY_FIRE if frenzy_t > 0 else 1.0)


## Right click on a gun with no scope (not NOVA / HAWK / LONGSHOT, not the knife): aim with a reticle.
func aiming(inp: Dictionary) -> bool:
	if not inp.get("scope", false) or cur_gun == "knife" or game.swd or reload_t > 0:
		return false
	var g: Dictionary = Guns.get_gun(cur_gun)
	return not g.get("scope", false) and not g.get("ads", false)


func ammo_left() -> int:
	return int(ammo.get(cur_gun, Guns.mag(cur_gun)))


## Reloading: R starts it (if not full), an empty gun starts it on click. Switching guns stops it.
## Returns true while the gun can't shoot.
func _ammo_tick(inp: Dictionary) -> bool:
	if not Guns.LIST.has(cur_gun):
		return false
	var dt := get_physics_process_delta_time()
	if reload_t > 0 and reload_gun != cur_gun:
		reload_t = 0.0
	if reload_t > 0:
		reload_t -= dt
		if reload_t <= 0:
			reload_t = 0.0
			ammo[cur_gun] = Guns.mag(cur_gun)
			if is_local():
				game.sfx.play("reload")
			return false
		return true
	var left := ammo_left()
	if (inp.get("reload", false) and not game.sf_r_spot(self) and left < Guns.mag(cur_gun) and not game.game_over) or (left <= 0 and inp.get("fire", false)):
		reload_t = Guns.reload_time(cur_gun)
		reload_gun = cur_gun
		return true
	return left <= 0


var claw_t := 0.0   # FENIR's wolf: a claw swipe is showing (also the SWORDSMAN sword swing)


## SWORDSMAN: swing the sword. Hits every enemy close in front.
func _sword_swing() -> void:
	if lock_t > 0 or charge_t > 0 or rise_t > 0 or game.cam_open(self):
		return
	claw_t = 0.25
	for u in game.units:
		var to: Vector2 = u.global_position - global_position
		if u.team != team and u.alive and to.length() < game.SWORD_RANGE and (to.length() < 30.0 or to.normalized().dot(aim_dir) > 0.3):
			u.take_hit(game.SWORD_DMG, self)
	game.hit_critter(global_position + aim_dir * 50.0, 0.6, team, game.SWORD_DMG)


## The knife: hits the closest enemy right in front of me.
func _knife_stab() -> void:
	if charge_t > 0 or game.cam_open(self):
		return
	claw_t = 0.25
	var best = null
	var bd: float = Guns.KNIFE.range
	for u in game.units:
		var to: Vector2 = u.global_position - global_position
		if u.team != team and u.alive and not u.gone and to.length() < bd and (to.length() < 25.0 or to.normalized().dot(aim_dir) > 0.5):
			best = u
			bd = to.length()
	if best:
		best.take_hit(int(Guns.KNIFE.dmg * shot_mult), self)
	else:
		game.hit_critter(global_position + aim_dir * 40.0, 0.6, team, int(Guns.KNIFE.dmg))


## FENIR turns back into a human (the wolf lost all its HP).
func _end_wolf() -> void:
	wolf_t = 0.0
	fox_kills = 0
	gather_t = 0.0
	hp = clampi(human_hp, 1, MAX_HP)
	rend_t = 0.0
	skill_cd = Abilities.LIST[ability].cd if Abilities.LIST.has(ability) else 10.0
	skill2_cd = Abilities.LIST[ability].get("cd2", 10.0) if Abilities.LIST.has(ability) else 10.0
	game.add_blast(global_position)


## FENIR's blade lunge: enemies he passes through take damage once.
func _lunge_hits(dmg: int, r: float) -> void:
	for u in game.units:
		if u.team != team and u.alive and not lunge_hit.has(u) and u.global_position.distance_to(global_position) < r:
			lunge_hit.append(u)
			u.take_hit(dmg, self)


## FENIR's Q: a howl; enemies close to him are slowed for 3 s.
func _howl() -> void:
	game.add_blast(global_position)
	for u in game.units:
		if u.team != team and u.alive and u.global_position.distance_to(global_position) < HOWL_RANGE:
			u.slow_t = maxf(u.slow_t, 3.0)
	game.on_ability_used(self)


## F: use my ability, then wait for the cooldown.
func _use_ability() -> void:
	var a: Dictionary = Abilities.LIST.get(ability, {})
	if a.is_empty():
		return
	skill_cd = a.cd
	match ability:
		"dash":
			dash_t = a.time
		"shield":
			shield_t = a.time
		"heal":
			hp = mini(max_hp(), hp + 40)
		"rapid":
			rapid_t = a.time
		"ghost":
			ghost_t = a.time
	game.on_ability_used(self)


## KIFF comes up out of the ground; then the cooldown starts.
func _surface() -> void:
	if sub_t > 0 or skill_cd <= 0:
		skill_cd = Abilities.LIST["water"].cd
	sub_t = 0.0


const TIDE_SLOW := 0.4
const HIP_SPREAD := 0.09
const MOVE_SPREAD_WALK := 0.07    # extra spread (radians) while walking
const MOVE_SPREAD_CROUCH := 0.035 # crouch-walking
const MOVE_SPREAD_RUN := 0.13     # running (Shift)
const MOVE_SPREAD_AIR := 0.16     # jumping


## Person's rule: you can shoot while moving but the bullets go wild; only standing still is accurate.
func move_spread() -> float:
	if jump_h() > 0.05:
		return MOVE_SPREAD_AIR
	if velocity.length() < 15.0:
		return 0.0
	if running:
		return MOVE_SPREAD_RUN
	if crouching:
		return MOVE_SPREAD_CROUCH
	return MOVE_SPREAD_WALK


## Where shots start: at your eyes (so they fly along the crosshair); bots shoot from the chest.
func shot_h() -> float:
	return (0.85 if is_player else 0.75) - (0.3 if crouching else 0.0) + jump_h()


## How high the soldier is in a jump (metres in 3D, 0 on the ground).
func jump_h() -> float:
	if rise_t > 0:   # AZRAEL's X: rises up, then drops back
		var rk := 1.0 - rise_t / RISE_TIME
		return minf(rk * 4.0, 1.0) * 1.8 * (1.0 if rk < 0.85 else (1.0 - rk) / 0.15)
	if leap_t > 0:   # FENIR's feral leap: high arc
		return sin(PI * (1.0 - leap_t / LEAP_TIME)) * 1.6
	if jump_t <= 0:
		return 0.0
	return sin(PI * (1.0 - jump_t / JUMP_TIME)) * 0.45


## High in a jump, bullets fly under you.
func in_air() -> bool:
	return jump_h() > 0.3


## KAI's Q: a gust of wind in front of you. Pushes enemies back and hurts them a little.
func _use_wind() -> void:
	skill2_cd = Abilities.LIST[ability].get("cd2", 20.0)
	wind_t = 0.35
	for u in game.units:
		if u.team == team or not u.alive:
			continue
		var to: Vector2 = u.global_position - global_position
		if to.length() < WIND_RANGE and to.normalized().dot(aim_dir) > 0.5:
			u.knock = to.normalized() * 1100.0
			u.take_hit(WIND_DAMAGE, self)
	game.on_ability_used(self)


## BRUNO's F: a 50 HP shield on one teammate (the one you look at, else the nearest).
func _use_ally_shield() -> void:
	var best = null
	var best_s := -INF
	for u in game.units:
		if u == self or u.team != team or not u.alive or u.gone:
			continue
		var to: Vector2 = u.global_position - global_position
		if to.length() > 700:
			continue
		var s: float = to.normalized().dot(aim_dir) * 2.0 - to.length() / 700.0
		if s > best_s:
			best_s = s
			best = u
	if best == null:
		if is_local():
			game.show_msg("No teammate close enough for a shield", 1.5)
		return
	best.armor = minf(best.armor + 50.0, ARMOR_MAX)
	skill_cd = Abilities.LIST[ability].cd
	game.on_ability_used(self)


## SHADE's F: a swarm of crows that flies at the nearest enemy in front (25 damage).
func _throw_crows() -> void:
	var b = BulletScript.new()
	b.team = team
	b.shooter = self
	b.dir = aim_dir
	b.crow = true
	b.pitch = 0.0
	b.h = 1.1
	b.position = global_position + aim_dir * (RADIUS + 10)
	game.add_child(b)
	game.on_ability_used(self)


## MIA: throw a potion (F) or a pollen ball (Q). Where it lands, it makes an area.
func _throw_lob(kind: String) -> void:
	var b = BulletScript.new()
	b.team = team
	b.shooter = self
	b.dir = aim_dir
	b.lob = kind
	b.pitch = aim_pitch
	b.h = shot_h()
	b.position = global_position + aim_dir * (RADIUS + 8)
	game.add_child(b)
	game.on_ability_used(self)


## REX's Q: one fire arrow (the bow shoots 3 in a row).
func _shoot_arrow() -> void:
	var b = BulletScript.new()
	b.team = team
	b.shooter = self
	b.dir = aim_dir
	b.arrow = true
	b.pitch = aim_pitch
	b.h = shot_h()
	b.position = global_position + aim_dir * (RADIUS + 8)
	game.add_child(b)


## REX's X: where the light beam stops (a wall, or its full length).
func beam_end() -> Vector2:
	var to := global_position + aim_dir * BEAM_LEN
	var q := PhysicsRayQueryParameters2D.create(global_position, to, 2)
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	return hit.position if not hit.is_empty() else to


## The beam follows where you aim. Each enemy it touches takes 40 damage (once).
func _beam_tick() -> void:
	if not alive:
		beam_t = 0.0
		return
	var a := global_position
	var b := beam_end()
	for u in game.units:
		if u.team == team or not u.alive or beam_hit.has(u):
			continue
		var c := Geometry2D.get_closest_point_to_segment(u.global_position, a, b)
		if c.distance_to(u.global_position) < RADIUS + 10:
			beam_hit.append(u)
			u.take_hit(BEAM_DAMAGE, self)


## BRUNO's Q: throw a grenade that bounces off walls and explodes.
func _throw_grenade() -> void:
	skill2_cd = Abilities.LIST[ability].get("cd2", 10.0)
	var b = BulletScript.new()
	b.team = team
	b.shooter = self
	b.dir = aim_dir
	b.grenade = true
	b.pitch = aim_pitch
	b.h = shot_h()
	b.position = global_position + aim_dir * (RADIUS + 8)
	game.add_child(b)
	my_grenade = b
	game.on_ability_used(self)


## KAI's X: throw an air blast. An enemy it hits can't shoot for 5 seconds.
func _use_air_blast() -> void:
	ult_kills = 0
	var b = BulletScript.new()
	b.team = team
	b.shooter = self
	b.dir = aim_dir
	b.air = true
	b.pitch = aim_pitch
	b.h = shot_h()
	b.position = global_position + aim_dir * (RADIUS + 14)
	game.add_child(b)
	game.on_ability_used(self)


# ---------- bots ----------

func _bot_control(delta: float) -> void:
	if game.in_arena_pos(global_position):   # ASSOX's arena: just fight
		var foe = game.nearest_visible_enemy(self, 900.0)
		velocity = Vector2.ZERO
		if foe:
			var to_f: Vector2 = foe.global_position - global_position
			aim_dir = to_f.normalized()
			velocity = (aim_dir * speed if to_f.length() > (50.0 if game.swd else 170.0) else aim_dir.orthogonal() * speed * 0.6)
			if fire_cd <= 0:
				_shoot(aim_dir.rotated(randf_range(-0.16, 0.16)))
				fire_cd = randf_range(0.45, 0.75)
		return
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
	if game.swd and enemy:   # SWORDSMAN: run at the enemy (a flag carrier only fights when they come close)
		var to_e: Vector2 = enemy.global_position - global_position
		if (not carrying or to_e.length() < 120.0):
			velocity = to_e.normalized() * speed if to_e.length() > 50.0 else Vector2.ZERO
			if to_e.length() > game.SWORD_RANGE - 5.0:
				fire_cd = maxf(fire_cd, 0.05)   # too far to swing yet
	var bait = game.nearest_decoy(self, 380.0)   # ANNIE's clones and decoys fool the bots
	if bait != null and (enemy == null or global_position.distance_to(bait) < global_position.distance_to(enemy.global_position)):
		aim_dir = (bait - global_position).normalized()
		if fire_cd <= 0:
			_shoot(aim_dir.rotated(randf_range(-0.12, 0.12)))
			fire_cd = randf_range(0.45, 0.75)
	elif enemy:
		var dist := global_position.distance_to(enemy.global_position)
		var lead: Vector2 = enemy.velocity * (dist / BulletScript.SPEED) * 0.6
		aim_dir = (enemy.global_position + lead - global_position).normalized()
		if fire_cd <= 0:
			_shoot(aim_dir.rotated(randf_range(-0.16, 0.16)))
			fire_cd = randf_range(0.45, 0.75)
	elif velocity.length() > 1:
		aim_dir = velocity.normalized()


func _choose_goal() -> Vector2:
	if game.plant:   # STORM FLAG: carry, plant, guard, defend, pull out
		return game.sf_bot_goal(self)
	var my_flag = game.flags[team]
	var enemy_flag = game.target_flag(self) if game.swd else game.flags[1 - team]
	var home: Vector2 = game.base_pos[team]

	# ONE BY ONE (1 vs 1): no flags, hunt the enemy (or grab a potion when hurt).
	if game.obo:
		if hp <= 50:
			var hp_pot = game.potion_near(global_position, 400.0)
			if hp_pot != null:
				return hp_pot
		for u in game.units:
			if u.team != team and u.alive and not u.gone:
				return u.global_position
		return Vector2(game.mcols, game.mrows) * game.TILE / 2.0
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
		if role == "defend" or global_position.distance_to(c) < (700.0 if role == "help" else 400.0):
			return c
	# Our flag is on the ground: go save it.
	if my_flag.state == "dropped":
		if role == "defend" or global_position.distance_to(my_flag.global_position) < (600.0 if role == "help" else 350.0):
			return my_flag.global_position
	if role == "help":
		return _helper_goal(home, enemy_flag)
	if role == "defend":
		if patrol == Vector2.ZERO or global_position.distance_to(patrol) < 20:
			var out: Vector2 = (Vector2(game.mcols, game.mrows) * game.TILE / 2.0 - home).normalized() * 70.0
			patrol = _random_spot_near(home + out, 110)
		return patrol
	# A teammate has the enemy flag: stay close to protect them.
	if enemy_flag.carrier:
		return _random_spot_near(enemy_flag.carrier.global_position, 50)
	return enemy_flag.global_position


## HELPER: protect a teammate with the enemy flag, help defense when enemies come
## close to home, otherwise follow an attacker to help steal the flag.
func _helper_goal(home: Vector2, enemy_flag) -> Vector2:
	if enemy_flag.carrier:
		return _random_spot_near(enemy_flag.carrier.global_position, 60)
	var raider = null
	var best := 330.0
	for u in game.units:
		if u.team != team and u.alive and not u.gone and u.ghost_t <= 0 and u.sub_t <= 0:
			var d: float = u.global_position.distance_to(home)
			if d < best:
				best = d
				raider = u
	if raider:
		return raider.global_position
	var mate = null
	best = INF
	for u in game.units:
		if u.team == team and u != self and u.alive and not u.gone and u.role == "attack":
			var d: float = u.global_position.distance_to(global_position)
			if d < best:
				best = d
				mate = u
	if mate:
		if patrol == Vector2.ZERO or patrol.distance_to(mate.global_position) > 120 or global_position.distance_to(patrol) < 20:
			patrol = _random_spot_near(mate.global_position - (enemy_flag.home - home).normalized() * 50, 60)
		return patrol
	return enemy_flag.global_position


func _random_spot_near(center: Vector2, r: float) -> Vector2:
	for i in 10:
		var p := center + Vector2(randf_range(-r, r), randf_range(-r, r))
		if game.is_free(p):
			return p
	return center


# ---------- shared ----------

func _shoot(dir: Vector2, g := {}) -> void:
	if game.swd:   # SWORDSMAN: bots swing the sword instead
		aim_dir = dir.normalized()
		_sword_swing()
		return
	if lock_t > 0 or charge_t > 0 or rise_t > 0 or plant_t > 0 or game.cam_open(self):
		return   # gun locked by an air blast (or looking through the camera eye)
	if g.is_empty() and not is_player:   # bots: their gun's shot, in a straight line too
		g = Guns.get_gun(cur_gun if cur_gun != "" else "standard")
	if not g.is_empty():   # person (BUILD 171): every gun shot hits at once in a straight line (each pellet too)
		_snipe(dir, g)
		return
	var b = BulletScript.new()
	b.tint = str(Guns.SKINS.get(cur_skin, {}).get("fx", ""))
	if not g.is_empty():
		b.damage = g.dmg
		b.spd = g.spd
		b.life = g.life
	b.team = team
	b.shooter = self
	b.dir = dir
	b.pitch = aim_pitch if is_player else 0.0
	b.h = shot_h()
	b.position = global_position + dir * (RADIUS + 6)
	game.add_child(b)


## LONGSHOT: an instant straight shot (like a real sniper). It stops at the first wall,
## and hits the first enemy (or animal / clone) on the line at the height you aimed.
func _snipe(dir: Vector2, g: Dictionary) -> void:
	var a := global_position + dir * (RADIUS + 6)
	var far := a + dir * float(g.spd) * float(g.life)
	var q := PhysicsRayQueryParameters2D.create(a, far, 2)
	var wall := get_world_2d().direct_space_state.intersect_ray(q)
	if not wall.is_empty():
		far = wall.position
	var length := a.distance_to(far)
	var h0 := shot_h()
	var pitch := aim_pitch if is_player else 0.0   # bots shoot flat (as before)
	var slope := tan(pitch) / 32.0   # metres up per px
	var probe = BulletScript.new()   # used only to work out head / body / legs
	probe.pitch = pitch
	var end := far
	var step := 10.0
	var dist := 0.0
	var done := false
	while dist <= length and not done:
		var p := a + dir * dist
		var h: float = h0 + slope * dist
		if h < 0.0:   # went into the ground
			end = p
			break
		for u in game.units:
			if u.team == team or not u.alive or u.gone or u.sub_t > 0:
				continue
			if u.global_position.distance_to(p) < RADIUS + 2.0:
				probe.h = h
				if probe._hits_height(u):
					# LONGSHOT (person's rule): any hit kills, wherever it lands
					u.take_hit(probe.HEADSHOT_KILL if g.get("oneshot", false) else probe.gun_damage(u, float(g.dmg) * shot_mult), self)
					end = p
					done = true
					break
		if not done and game.hit_critter(p, h, team, int(g.dmg), self):
			end = p
			done = true
		dist += step
	probe.free()
	game.add_tracer(a, end, h0, h0 + slope * a.distance_to(end), str(Guns.SKINS.get(cur_skin, {}).get("fx", "")))


func take_hit(dmg: int, from = null) -> void:
	if not alive or shield_t > 0 or sub_t > 0 or reb_busy():   # under the ground: nothing can hit KIFF / NEKHBET as sand
		return
	if corrode_t > 0:   # HEZA's acid: 15% more damage
		dmg = int(round(dmg * 1.15))
	if game.in_ward(global_position, team):   # AZRAEL's ward: 20% less damage
		dmg = int(round(dmg * (1.0 - game.WARD_REDUCE)))
	if armor > 0:   # shields take the damage first
		var a := minf(armor, float(dmg))
		armor -= a
		dmg -= int(a)
	if wolf_t > 0 and hp - dmg <= 0:   # FENIR's wolf is beaten: back to human, with the HP he had before
		_end_wolf()
		if from and is_instance_valid(from):
			damaged_by[from] = Time.get_ticks_msec()
		return
	hp -= dmg
	if from and is_instance_valid(from):
		damaged_by[from] = Time.get_ticks_msec()
	if hp <= 0 and game.in_sanctum(global_position, team):   # AZRAEL's sanctum: allies can't die inside
		hp = 1
	if hp <= 0:
		_die(from)


func _die(killer = null) -> void:
	# Kill board: the killer gets a kill. Anyone else who hurt us
	# in the last 8 seconds gets an assist.
	deaths += 1
	if killer and is_instance_valid(killer):
		killer.kills += 1
		if killer.ability == "fox" and killer.wolf_t > 0:
			killer.fox_kills = mini(killer.fox_kills + 1, FOX_KILLS)
		if killer.ability == "reaper" and killer.wolf_t > 0:   # THANATOS as Death: a soul orb drops and flies to him
			game.thanatos_soul(killer, global_position)
		if killer.ability == "toxic" and killer.ult_kills >= ULT_KILLS:
			killer.bio_bonus = mini(killer.bio_bonus + 1, 6)
		killer.ult_kills = mini(killer.ult_kills + 1, ULT_KILLS)
		killer.frenzy_refund()
		if killer.reb_phase == 3:   # NEKHBET passed her judgement
			killer.reb_phase = 0
			killer.reb_t = 0.0
	var now := Time.get_ticks_msec()
	for u in damaged_by:
		if is_instance_valid(u) and u != killer and now - damaged_by[u] < 8000:
			u.assists += 1
			u.frenzy_refund()
			if u.reb_phase == 3:
				u.reb_phase = 0
				u.reb_t = 0.0
	damaged_by.clear()
	sand_t = 0.0
	leap_buff_t = 0.0
	var judged := reb_phase != 0
	reb_phase = 0
	reb_t = 0.0
	if ability == "anubis" and is_player and not judged and ult_kills >= ULT_KILLS and not game.swd:
		reb_window = REB_WINDOW   # NEKHBET: X within 2.5 s brings her back
		reb_armed = false
		reb_pos = global_position
	alive = false
	visible = false
	velocity = Vector2.ZERO
	shape_node.set_deferred("disabled", true)
	respawn_t = RESPAWN_TIME
	if carrying:
		game.drop_flag(carrying, global_position)
		carrying = null
	game.on_unit_died(self, killer)


## NEKHBET's rebirth: she comes back where she fell, rising from a sand mound.
func _rebirth() -> void:
	reb_window = 0.0
	ult_kills = 0
	alive = true
	visible = true
	global_position = reb_pos
	velocity = Vector2.ZERO
	shape_node.set_deferred("disabled", false)
	hp = 1
	reb_phase = 1
	reb_t = REB_EMERGE
	respawn_t = RESPAWN_TIME
	game.add_zone("sandmound", reb_pos, team)
	game.on_ability_used(self)


## Sand form ends: full HP, then 15 s to get a kill or an assist.
func _reb_return() -> void:
	reb_phase = 3
	reb_t = REB_JUDGE
	hp = max_hp()
	game.add_zone("sanddust", global_position, team)


## Rising from the sand or in sand form: can't be hurt, can't attack or hold a flag.
func reb_busy() -> bool:
	return reb_phase == 1 or reb_phase == 2


func _respawn() -> void:
	if gone:
		return
	alive = true
	reb_window = 0.0
	reb_phase = 0
	reb_t = 0.0
	sand_t = 0.0
	leap_buff_t = 0.0
	sandleap = false
	ammo = {}   # full magazines again
	reload_t = 0.0
	wolf_t = 0.0
	slam_t = 0.0
	charge_t = 0.0
	mute_t = 0.0
	damp_t = 0.0
	shock_t = 0.0
	volt_t = 0.0
	orbs = 0
	corrode_t = 0.0
	bio_bonus = 0
	fox_kills = 0
	gather_t = 0.0
	glitch_t = 0.0
	reveal_t = 0.0
	leaping = false
	leap_t = 0.0
	rend_t = 0.0
	bleed_t = 0.0
	collision_mask = 6
	frenzy_t = 0.0
	frenzy_cost = 0
	scent_t = 0.0
	step_t = 0.0
	hp = MAX_HP
	energy = 1.0
	tired = false
	dash_t = 0.0
	shield_t = 0.0
	armor = 0.0
	iron_hp = 0.0
	iron_t = 0.0
	ghost_t = 0.0
	tp_t = 0.0
	rapid_t = 0.0
	blind_t = 0.0
	burn_t = 0.0
	beam_t = 0.0
	arrows_left = 0
	wind_t = 0.0
	lock_t = 0.0
	stun_t = 0.0
	f_charges = CHAIN_CHARGES
	q_charges = CHAIN_CHARGES
	sub_t = 0.0
	jump_t = 0.0
	crouching = false
	knock = Vector2.ZERO
	visible = true
	global_position = game.spawn_point(team)
	shape_node.set_deferred("disabled", false)
	path = PackedVector2Array()
	think_t = 0.0
	patrol = Vector2.ZERO
	pick_lane()


## Ghost: see-through for my team, almost invisible for the enemy.
func _process(_delta: float) -> void:
	var a := 1.0
	if ghost_t > 0:
		a = 0.45 if game._my_team() == team else 0.08
	if sub_t > 0:
		a = 0.0   # under the ground
	if not is_equal_approx(modulate.a, a):
		modulate.a = a


func _draw() -> void:
	if armor > 0:   # BRUNO's shields: one ring per 50 HP
		var n := ceili(armor / 50.0)
		draw_circle(Vector2.ZERO, RADIUS + 7, Color(0.45, 0.8, 1.0, 0.18))
		for i in n:
			draw_arc(Vector2.ZERO, RADIUS + 5 + i * 3, 0, TAU, 32, Color(0.55, 0.85, 1.0, 0.85), 2)
	if shield_t > 0:
		draw_circle(Vector2.ZERO, RADIUS + 9, Color(0.4, 0.7, 1.0, 0.25))
		draw_arc(Vector2.ZERO, RADIUS + 9, 0, TAU, 32, Color(0.6, 0.85, 1.0, 0.9), 2)
	if rapid_t > 0:
		draw_arc(Vector2.ZERO, RADIUS + 5, 0, TAU, 32, Color(1.0, 0.6, 0.2, 0.9), 2)
	if beam_t > 0 and alive:   # REX's sun beam
		var e := beam_end() - global_position
		draw_line(Vector2.ZERO, e, Color(1.0, 0.85, 0.3, 0.45), 18)
		draw_line(Vector2.ZERO, e, Color(1.0, 0.97, 0.75), 6)
	if burn_t > 0:   # burning
		for i in 3:
			var fp := Vector2(-6 + i * 6, -RADIUS + 2 - fmod(Time.get_ticks_msec() / 90.0 + i * 3, 8))
			draw_circle(fp, 3.5, Color(1.0, 0.45 + i * 0.15, 0.1, 0.85))
	if dash_t > 0:
		for i in 3:
			draw_circle(-dash_dir * (10 + i * 9), RADIUS * (0.8 - i * 0.2), Color(color, 0.35 - i * 0.1))
	if wind_t > 0:
		# wind gust: arcs flying forward
		var p := 1.0 - wind_t / 0.35
		var ang := aim_dir.angle()
		for i in 3:
			var r := RADIUS + 10 + (WIND_RANGE - 20) * clampf(p - i * 0.15, 0, 1)
			draw_arc(Vector2.ZERO, r, ang - 0.9, ang + 0.9, 20, Color(0.7, 0.95, 1.0, 0.8 - i * 0.2), 4 - i)
	if jump_t > 0:   # shadow on the ground while in the air
		draw_circle(Vector2(0, 6), RADIUS * 0.9, Color(0, 0, 0, 0.3))
		draw_set_transform(Vector2(0, -jump_h() * 14), 0, Vector2.ONE * (1.0 + jump_h() * 0.4))
	elif crouching:
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * 0.85)
	draw_circle(Vector2.ZERO, RADIUS, color)
	var ch: Dictionary = Abilities.LIST[Abilities.char_of(ability, board_name)]
	draw_circle(Vector2.ZERO, RADIUS * 0.42, ch.color)   # character mark
	draw_arc(Vector2.ZERO, RADIUS * 0.42, 0, TAU, 20, Color(0, 0, 0, 0.5), 1.5)
	draw_line(Vector2.ZERO, aim_dir * (RADIUS + 8), Color(0.12, 0.12, 0.12), 5)
	if lock_t > 0:
		# gun locked: icy ring around the gun hand
		var hand := aim_dir * (RADIUS + 4)
		draw_circle(hand, 6, Color(0.7, 0.95, 1.0, 0.8))
		draw_arc(hand, 7, 0, TAU, 12, Color.WHITE, 1.5)
	if is_player:
		draw_arc(Vector2.ZERO, RADIUS + 3, 0, TAU, 32, Color.WHITE, 2)
	draw_set_transform(Vector2.ZERO)
	if pname != "":
		var font := ThemeDB.fallback_font
		var tw := font.get_string_size(pname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string_outline(font, Vector2(-tw / 2, -RADIUS - 14), pname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color.BLACK)
		draw_string(font, Vector2(-tw / 2, -RADIUS - 14), pname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	var w := 26.0
	draw_rect(Rect2(-w / 2, -RADIUS - 10, w, 4), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-w / 2, -RADIUS - 10, w * hp / max_hp(), 4), Color(0.3, 1, 0.3))
	if is_player:   # energy bar under the soldier (Shift = run)
		var ec := Color(0.55, 0.55, 0.6) if tired else Color(1, 0.8, 0.15)
		draw_rect(Rect2(-w / 2, RADIUS + 5, w, 4), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w / 2, RADIUS + 5, w * energy, 4), ec)
	# Progress ring while taking a flag (E) or scoring (Q).
	var t: float = maxf(take_t, score_t)
	if t > 0:
		var c := Color(1, 0.9, 0.2) if take_t > 0 else Color(0.3, 1, 0.4)
		draw_arc(Vector2.ZERO, RADIUS + 8, -PI / 2, -PI / 2 + TAU * minf(t / game.HOLD_TIME, 1.0), 32, c, 4)
