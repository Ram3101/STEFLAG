extends CanvasLayer
## First-person view: draws the same match in 3D, seen through your soldier's eyes.
## The game itself still runs on the 2D map; this only shows it in 3D.
## 1 map tile (32 px) = 1 meter.
const Abilities = preload("res://scripts/abilities.gd")
const Guns = preload("res://scripts/guns.gd")
const GunModel = preload("res://scripts/gun_model.gd")
const KaiModel = preload("res://scripts/kai_model.gd")
const BrunoModel = preload("res://scripts/bruno_model.gd")
const MiaModel = preload("res://scripts/mia_model.gd")
const RexModel = preload("res://scripts/rex_model.gd")
const ShadeModel = preload("res://scripts/shade_model.gd")
const KiffModel = preload("res://scripts/kiff_model.gd")
const NayarModel = preload("res://scripts/nayar_model.gd")
const AssoxModel = preload("res://scripts/assox_model.gd")
const FenirModel = preload("res://scripts/fenir_model.gd")
const AnnieModel = preload("res://scripts/annie_model.gd")
const BastionModel = preload("res://scripts/bastion_model.gd")
const GallahadModel = preload("res://scripts/gallahad_model.gd")
const ReelModel = preload("res://scripts/reel_model.gd")
const RioModel = preload("res://scripts/rio_model.gd")
const MiguModel = preload("res://scripts/migu_model.gd")
const NexusModel = preload("res://scripts/nexus_model.gd")
const HezaModel = preload("res://scripts/heza_model.gd")
const AstratModel = preload("res://scripts/astrat_model.gd")
const AstratFoxModel = preload("res://scripts/astrat_fox_model.gd")
const ThanatosModel = preload("res://scripts/thanatos_model.gd")
const AzraelModel = preload("res://scripts/azrael_model.gd")
const NekhbetModel = preload("res://scripts/nekhbet_model.gd")
const ThanatosDeathModel = preload("res://scripts/thanatos_death_model.gd")
const VexModel = preload("res://scripts/vex_model.gd")
const FenirWolfModel = preload("res://scripts/fenir_wolf_model.gd")
const Unit = preload("res://scripts/unit.gd")

const TILE := 32.0
const EYE := 0.85
const WALL_H := 1.5

var game
var vp: SubViewport
var cam: Camera3D
var world: Node3D
var unit_nodes := {}     # unit -> {root, body, label, hp_bar}
var flag_nodes := []
var car_nodes := []   # CABLE CAR ISLANDS: the two cabins
var potion_nodes := []
var bullet_pool: Array[MeshInstance3D] = []
var bullet_mat: StandardMaterial3D
var team_mats := []
var t := 0.0


func setup(g) -> void:
	game = g
	layer = 1   # under the HUD (top bar, mini-map, energy...)
	var box := SubViewportContainer.new()
	box.stretch = true
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	box.add_child(vp)
	world = Node3D.new()
	vp.add_child(world)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	# Each map has its own sky, light and fog: [sky, ambient, ambient energy, fog, fog density, sun energy, sun colour]
	var looks := {
		"Lunar New Year": [Color(0.06, 0.04, 0.14), Color(1.0, 0.75, 0.6), 0.6, Color(0.3, 0.1, 0.12), 0.015, 0.8, Color(1.0, 0.85, 0.7)],
		"Jungle": [Color(0.55, 0.75, 0.7), Color(0.75, 0.9, 0.7), 0.55, Color(0.45, 0.62, 0.5), 0.022, 1.0, Color(1.0, 0.95, 0.8)],
		"Underground Station": [Color(0.04, 0.05, 0.07), Color(0.85, 0.92, 1.0), 0.75, Color(0.12, 0.14, 0.18), 0.02, 0.25, Color(0.9, 0.95, 1.0)],
		"Crystal Cave": [Color(0.02, 0.02, 0.04), Color(0.6, 0.65, 0.9), 0.75, Color(0.06, 0.06, 0.12), 0.025, 0.15, Color(0.6, 0.7, 1.0)],
		"Roman Arena": [Color(0.55, 0.75, 0.98), Color(1.0, 0.93, 0.82), 0.62, Color(0.86, 0.8, 0.7), 0.006, 1.2, Color(1.0, 0.9, 0.75)],
		"Village": [Color(0.62, 0.78, 0.95), Color(0.95, 0.9, 0.8), 0.6, Color(0.75, 0.82, 0.85), 0.01, 1.15, Color(1.0, 0.92, 0.78)],
		"Japan Town": [Color(0.98, 0.68, 0.6), Color(1.0, 0.86, 0.84), 0.62, Color(0.95, 0.74, 0.7), 0.013, 1.0, Color(1.0, 0.85, 0.7)],
		"Paradise": [Color(0.7, 0.82, 1.0), Color(0.85, 0.85, 0.9), 0.45, Color(0.9, 0.9, 0.95), 0.006, 1.0, Color(1.0, 0.9, 0.7)],
		"Floating Island City": [Color(0.55, 0.78, 1.0), Color(0.9, 0.95, 1.0), 0.7, Color(0.78, 0.88, 1.0), 0.008, 1.2, Color(1.0, 0.98, 0.92)],
		"Cable Car Islands": [Color(0.55, 0.78, 0.98), Color(0.95, 0.95, 0.9), 0.62, Color(0.7, 0.85, 0.95), 0.006, 1.2, Color(1.0, 0.95, 0.85)],
		"Gauntlet": [Color(0.55, 0.75, 0.98), Color(1.0, 0.95, 0.88), 0.62, Color(0.8, 0.82, 0.85), 0.006, 1.15, Color(1.0, 0.93, 0.8)],
		"Grand Bridge": [Color(0.5, 0.7, 0.95), Color(0.95, 0.92, 0.88), 0.62, Color(0.72, 0.8, 0.9), 0.007, 1.2, Color(1.0, 0.92, 0.8)],
		"Neon Harbor": [Color(0.06, 0.05, 0.14), Color(0.6, 0.6, 0.9), 0.5, Color(0.1, 0.08, 0.2), 0.012, 0.35, Color(0.6, 0.65, 1.0)],
		"Sky Temple": [Color(0.55, 0.75, 1.0), Color(1.0, 0.95, 0.88), 0.65, Color(0.9, 0.92, 1.0), 0.008, 1.2, Color(1.0, 0.95, 0.85)],
		"Cyber Lab": [Color(0.75, 0.85, 0.92), Color(0.9, 0.95, 1.0), 0.75, Color(0.85, 0.92, 0.98), 0.006, 0.9, Color(0.95, 0.98, 1.0)],
		"Autumn Shrine": [Color(0.95, 0.7, 0.5), Color(1.0, 0.88, 0.78), 0.6, Color(0.95, 0.75, 0.6), 0.01, 1.1, Color(1.0, 0.85, 0.65)],
		"Red Canyon": [Color(0.75, 0.82, 0.95), Color(1.0, 0.9, 0.8), 0.6, Color(0.95, 0.75, 0.6), 0.008, 1.3, Color(1.0, 0.9, 0.75)],
		"Molten Forge": [Color(0.22, 0.1, 0.09), Color(0.85, 0.78, 0.75), 0.55, Color(0.25, 0.12, 0.1), 0.01, 1.0, Color(1.0, 0.75, 0.55)],
		"Summit Peak": [Color(0.6, 0.74, 0.92), Color(0.92, 0.96, 1.0), 0.66, Color(0.86, 0.91, 0.98), 0.011, 1.2, Color(1.0, 0.97, 0.92)],
		"Sandstone Outpost": [Color(0.78, 0.86, 0.95), Color(1.0, 0.92, 0.8), 0.6, Color(0.92, 0.84, 0.7), 0.009, 1.25, Color(1.0, 0.9, 0.72)],
		"Industrial Port": [Color(0.95, 0.6, 0.4), Color(1.0, 0.85, 0.7), 0.55, Color(0.75, 0.55, 0.45), 0.012, 1.1, Color(1.0, 0.8, 0.6)],
	}
	var lk: Array = looks.get(game.map_name, looks["Lunar New Year"])
	env.background_color = lk[0]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = lk[1]
	env.ambient_light_energy = lk[2]
	env.fog_enabled = true
	env.fog_light_color = lk[3]
	env.fog_density = lk[4]
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.light_energy = lk[5]
	sun.light_color = lk[6]
	world.add_child(sun)

	cam = Camera3D.new()
	cam.fov = 80
	cam.near = 0.05
	cam.far = 80
	world.add_child(cam)
	# your gun, in the bottom right of the screen
	var gun := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.03, 0.04, 0.2)
	gun.mesh = gm
	gun.material_override = _mat(Color(0.3, 0.3, 0.34))
	gun.position = Vector3(0.12, -0.1, -0.34)
	cam.add_child(gun)
	vm_gun = gun

	team_mats = []
	for c in game.TEAM_COLORS:   # 2 teams (8 in SWORDSMAN)
		team_mats.append(_mat(c))
	bullet_mat = _mat(Color(1, 0.9, 0.4))
	bullet_mat.emission_enabled = true
	bullet_mat.emission = Color(1, 0.85, 0.3)
	bullet_mat.emission_energy_multiplier = 2.0
	_build_map()


var vm_gun: MeshInstance3D   # old placeholder gun (hidden)
var vm_model: Node3D = null  # the 3D model of the gun in your hands
var vm_id := ""
var vm_kick := 0.0
var vm_shot := 0.0         # recoil of the last shot (1 -> 0)
var vm_roll := 0.0
var vm_last_cd := 0.0
var vm_last_claw := 0.0
var vm_alt := false        # knife: stab or slash
var vm_scy := false        # holding the DEATH SCYTHE knife skin
var vm_swing := 0.0        # scythe swing time left
var vm_aim := 0.0          # 0..1: a gun without a scope raised to aim
var vm_kat := false        # holding the BONEFORGE KATANA: its own inspect
var vm_khop := false       # holding the HYDROX khopesh: it swings in 4 directions
var vm_kdir := 0           # which way the next khopesh swing goes (0 right-left, 1 left-right, 2 down, 3 up)
var vm_inspect := 0.0      # Y: inspect the weapon (time left)
var vm_ads := 0.0          # NOVA aim down sights (0 hip -> 1 at the eye)
const INSPECT_TIME := 2.8
# inspect poses: [time 0..1, position offset, rotation offset]
const INSPECT_KEYS := [
	[0.0, Vector3.ZERO, Vector3.ZERO],
	[0.16, Vector3(-0.1, 0.06, 0.1), Vector3(0.2, -1.25, 0.45)],     # bring it closer, turn it: left side
	[0.42, Vector3(-0.11, 0.07, 0.1), Vector3(0.28, -1.35, 0.5)],
	[0.58, Vector3(-0.04, 0.08, 0.0), Vector3(0.3, 0.45, -0.95)],   # flip it over: right side
	[0.82, Vector3(-0.04, 0.08, 0.0), Vector3(0.26, 0.5, -1.05)],
	[1.0, Vector3.ZERO, Vector3.ZERO],
]


## BONEFORGE KATANA's own inspect (person: different from guns and knives): raise it upright, spin it
## around, lay it flat across the view to show the runes, slide along the blade, then a quick flick back.
const KATANA_KEYS := [
	[0.0, Vector3.ZERO, Vector3.ZERO],
	[0.14, Vector3(-0.06, 0.1, 0.02), Vector3(1.35, 0.0, 0.0)],          # blade straight up
	[0.3, Vector3(-0.06, 0.12, 0.02), Vector3(1.35, 0.0, PI)],           # spin it around
	[0.44, Vector3(-0.06, 0.12, 0.02), Vector3(1.35, 0.0, TAU)],
	[0.56, Vector3(-0.2, 0.1, -0.02), Vector3(0.1, -1.45, TAU + 1.5)],   # flat across the view: the runes
	[0.76, Vector3(-0.02, 0.1, -0.02), Vector3(0.1, -1.4, TAU + 1.5)],   # slide along the blade
	[0.88, Vector3(0.06, -0.03, -0.06), Vector3(-0.55, 0.45, TAU)],     # flick
	[1.0, Vector3.ZERO, Vector3(0, 0, TAU)],
]


## Y: start the weapon inspect (the hands turn it to show both sides).
func inspect() -> void:
	vm_inspect = INSPECT_TIME
var vm_hk := 1.0           # hand size fix when the model is scaled
const SCY_SWING := 0.55
const SCY_HELD_TILT := Vector3(0.0, 0.0, 0.0)
const SCY_SCALE := 0.85
const KAT_POS := Vector3(0.12, -0.2, -0.5)     # BONEFORGE KATANA: held up in front in both hands
const KAT_ROT := Vector3(0.55, 0.15, 0.1)
const KAT_SWING := 0.5
const SCY_POS := Vector3(0.26, -0.42, -0.42)
const SCY_ROT := Vector3(0.95, 0.42, PI - 0.18)   # shaft leaning up, blade on top facing forward
var vm_flash: MeshInstance3D = null
var vm_magn: Node3D = null
var vm_mag_home := Vector3.ZERO
var vm_claws: Node3D = null   # FENIR's wolf arms (first person)


func _make_claws() -> Node3D:
	var root := Node3D.new()
	var fur := _mat(Color(0.42, 0.42, 0.44))
	var claw := _mat(Color(0.1, 0.1, 0.1))
	for s in [-1, 1]:
		var arm := Node3D.new()
		arm.position = Vector3(s * 0.2, -0.2, -0.38)
		arm.rotation = Vector3(-1.2, 0, s * 0.5)
		var fa := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.06
		cm.height = 0.34
		fa.mesh = cm
		fa.material_override = fur
		arm.add_child(fa)
		for k in 4:
			var c := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = 0.0
			cy.bottom_radius = 0.009
			cy.height = 0.08
			c.mesh = cy
			c.material_override = claw
			c.position = Vector3(-0.03 + k * 0.02, 0.2, 0.02)
			arm.add_child(c)
		root.add_child(arm)
	return root


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


## FLAG PLANT: each plant spot = a glowing gold ring on the ground and a big A / B.
func _build_sites3d() -> void:
	if not game.plant or not (game.PLANT_SITES.has(game.map_name) or game.ROUND_SITES.has(game.map_name)):
		return
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.8, 0.3)
	gold.emission_enabled = true
	gold.emission = Color(1.0, 0.75, 0.25)
	gold.emission_energy_multiplier = 1.6
	var fill := StandardMaterial3D.new()
	fill.albedo_color = Color(1.0, 0.8, 0.3, 0.12)
	fill.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.75, 0.77, 0.8)
	steel.metallic = 0.8
	steel.roughness = 0.3
	var r: float = game.SITE_R
	for k in 2:
		var c := _to3(game.site_pos(k))
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = r - 0.12
		tm.outer_radius = r
		tm.rings = 48
		tm.ring_segments = 4
		ring.mesh = tm
		ring.material_override = gold
		ring.scale = Vector3(1, 0.3, 1)
		ring.position = c + Vector3(0, 0.03, 0)
		world.add_child(ring)
		var disc := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = r - 0.1
		cy.bottom_radius = r - 0.1
		cy.height = 0.01
		cy.radial_segments = 40
		disc.mesh = cy
		disc.material_override = fill
		disc.position = c + Vector3(0, 0.02, 0)
		world.add_child(disc)
		# (no flagpole: the person removed it; the pole + flag appear only when someone plants)
		var l := Label3D.new()
		l.text = "AB"[k]
		l.font_size = 160
		l.outline_size = 24
		l.modulate = Color(1.0, 0.85, 0.35)
		l.outline_modulate = Color(0.25, 0.15, 0.0)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = false
		l.pixel_size = 0.01
		l.position = c + Vector3(0, 5.4, 0)
		world.add_child(l)


func _to3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x / TILE, y, p.y / TILE)


func _build_map() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	# floor with a soft grid
	var img := Image.create(cols * 8, rows * 8, false, Image.FORMAT_RGB8)
	var jungle: bool = game.map_name == "Jungle"
	if jungle:
		_jungle_floor(img, cols, rows)
	elif game.map_name == "Underground Station":
		_station_floor(img, cols, rows)
	elif game.map_name == "Industrial Port":
		_port_floor(img, cols, rows)
	elif game.map_name == "Grand Bridge":
		_bridge_floor(img, cols, rows)
	elif game.map_name == "Gauntlet":
		_gaunt_floor(img, cols, rows)
	elif game.map_name == "Cable Car Islands":
		img.convert(Image.FORMAT_RGBA8)
		_cable_floor(img, cols, rows)
	elif game.map_name == "Crystal Cave":
		_cave_floor(img, cols, rows)
	elif game.map_name == "Japan Town":
		_japan_floor(img, cols, rows)
	elif game.map_name == "Village":
		_village_floor(img, cols, rows)
	elif game.map_name == "Roman Arena":
		_roman_floor(img, cols, rows)
	elif game.map_name == "Floating Island City":
		img.convert(Image.FORMAT_RGBA8)
		_sky_floor(img, cols, rows)
	elif game.map_name == "Paradise":
		img.convert(Image.FORMAT_RGBA8)
		_paradise_floor(img, cols, rows)
	elif game.map_name == "Sandstone Outpost":
		_outpost_floor(img, cols, rows)
	elif game.map_name == "Summit Peak":
		_summit_floor(img, cols, rows)
	elif game.map_name == "Molten Forge":
		_forge_floor(img, cols, rows)
	elif THEMES.has(game.map_name):
		_theme_floor(img, cols, rows, THEMES[game.map_name])
	else:
		img.fill(Color(0.36, 0.14, 0.1))
		for y in rows * 8:
			for x in cols * 8:
				if x % 16 == 0 or y % 16 == 0:
					img.set_pixel(x, y, Color(0.6, 0.42, 0.18))
				elif (x / 8 + y / 8) % 2 == 0:
					img.set_pixel(x, y, Color(0.4, 0.16, 0.11))
	var floor_m := _mat(Color.WHITE)
	floor_m.albedo_texture = ImageTexture.create_from_image(img)
	floor_m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if game.map_name == "Floating Island City" or game.map_name == "Cable Car Islands" or game.map_name == "Paradise":
		floor_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR   # holes where the island ends
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(cols, rows)
	fl.mesh = pm
	fl.material_override = floor_m
	fl.position = Vector3(cols / 2.0, 0, rows / 2.0)
	world.add_child(fl)
	# walls
	var walls: Array[Vector2i] = []
	for y in rows:
		for x in cols:
			if game.grid[y][x] == "#":
				walls.append(Vector2i(x, y))
	if jungle:
		_build_jungle(walls)
	elif game.map_name == "Underground Station":
		_build_station()
	elif game.map_name == "Industrial Port":
		_build_port()
	elif game.map_name == "Grand Bridge":
		_build_bridge()
	elif game.map_name == "Gauntlet":
		_build_gauntlet()
	elif game.map_name == "Cable Car Islands":
		_build_cable()
	elif game.map_name == "Crystal Cave":
		_build_cave()
	elif game.map_name == "Japan Town":
		_build_japan()
	elif game.map_name == "Village":
		_build_village()
	elif game.map_name == "Roman Arena":
		_build_roman()
	elif game.map_name == "Floating Island City":
		_build_sky()
	elif game.map_name == "Paradise":
		_build_paradise()
	elif game.map_name == "Sandstone Outpost":
		_build_outpost()
	elif game.map_name == "Summit Peak":
		_build_summit()
	elif game.map_name == "Molten Forge":
		_build_forge()
	elif THEMES.has(game.map_name):
		_build_theme(THEMES[game.map_name])
	else:
		_build_festival(walls)
	_lighten(world, 45.0)
	_build_sites3d()
	_build_arena3d()
	_build_rift3d()
	_build_forest3d()
	# bases (none in the SWORDSMAN tournament: they move every round, the flags show them)
	for tm in (0 if game.swd else game.team_count()):
		var b := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 40 / TILE
		cm.bottom_radius = 40 / TILE
		cm.height = 0.03
		b.mesh = cm
		b.material_override = _mat(Color(game.TEAM_COLORS[tm], 0.45))
		b.position = _to3(game.base_pos[tm], 0.02)
		world.add_child(b)
	# flags: pole + cloth
	for tm in game.team_count():
		var root := Node3D.new()
		var pole := MeshInstance3D.new()
		var pc := CylinderMesh.new()
		pc.top_radius = 0.03
		pc.bottom_radius = 0.03
		pc.height = 1.7
		pole.mesh = pc
		pole.position.y = 0.85
		pole.material_override = _mat(Color(0.9, 0.9, 0.9))
		root.add_child(pole)
		var cloth := MeshInstance3D.new()
		var cb := BoxMesh.new()
		cb.size = Vector3(0.55, 0.35, 0.03)
		cloth.mesh = cb
		cloth.position = Vector3(0.29, 1.5, 0)
		cloth.material_override = team_mats[tm]
		root.add_child(cloth)
		world.add_child(root)
		flag_nodes.append(root)


func _unit_node(u) -> Dictionary:
	if unit_nodes.has(u):
		return unit_nodes[u]
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.32
	cap.height = 1.15
	body.mesh = cap
	body.position.y = 0.58
	body.material_override = team_mats[u.team]
	root.add_child(body)
	var gun := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.5, 0.1, 0.1)
	gun.mesh = gm
	gun.position = Vector3(0.4, 0.75, 0.12)
	gun.material_override = _mat(Color(0.12, 0.12, 0.14))
	root.add_child(gun)
	var helmet := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.24
	hm.height = 0.3
	helmet.mesh = hm
	helmet.position.y = 1.12
	root.add_child(helmet)
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 40
	label.outline_size = 10
	label.pixel_size = 0.005
	label.position.y = 1.55
	label.modulate = game.TEAM_COLORS[u.team].lightened(0.4)
	world.add_child(root)
	world.add_child(label)
	var d := {"root": root, "label": label, "helmet": helmet, "char": "", "body": body, "gun": gun,
			"kai": null, "held": null, "held_id": "", "held_base": Transform3D(), "held_flash": null, "held_scy": false, "ring": null, "prev": u.global_position, "speed": 0.0}
	unit_nodes[u] = d
	return d


var wind_nodes := {}
var air_mat: StandardMaterial3D = null
var gren_mat: StandardMaterial3D = null
var blast_mat: StandardMaterial3D = null
var blast_pool := []
var zone_pool := []
var lob_mats := {}


const FAR_LOD := 24.0   # metres: past this, soldiers are drawn simple

func refresh() -> void:
	t += get_process_delta_time()
	var me = game._local_unit()
	# camera: your eyes, or a teammate's eyes while you wait to revive
	var watched = game.spectate_target()
	if watched:
		me = watched
	if me:
		var a: float = me.aim_dir.angle()
		var eye := _to3(me.global_position, EYE - (0.3 if me.crouching else 0.0) - (0.6 if me.sub_t > 0 else 0.0) + me.jump_h())
		var cv = game.cam_view() if not watched else null
		if cv != null:   # ASSOX looks through his camera eye
			eye = _to3(cv, 1.15)
		var pitch: float = 0.0 if watched else Unit.fps_pitch   # mouse up / down
		cam.look_at_from_position(eye, eye + Vector3(cos(a) * cos(pitch), sin(pitch), sin(a) * cos(pitch)), Vector3.UP)
	cam.fov = lerpf(cam.fov, 22.0 if game.scoped else ((40.0 if vm_ads > 0.9 else 60.0) if game.ads else (62.0 if game.aim else 80.0)), minf(1.0, get_process_delta_time() * 18.0))   # sniper zoom
	if vm_gun:
		vm_gun.visible = false   # old placeholder; the real gun model is below
		var gid: String = "sword" if game.swd else Guns.slot_gun(Unit.gun_slot)
		var gsk: String = "default" if game.swd else Guns.skin_of(gid)
		var gbd: String = "" if game.swd else Guns.buddy(gid)
		if gid + "/" + gsk + "/" + gbd != vm_id:   # switched gun (1 / 2 / mouse wheel): build the new model
			vm_id = gid + "/" + gsk + "/" + gbd
			if vm_model:
				vm_model.queue_free()
			vm_model = GunModel.make(gid, gsk, gbd)
			vm_scy = str(Guns.SKINS.get(gsk, {}).get("model", "")) in ["scythe", "spear"]
			vm_khop = str(Guns.SKINS.get(gsk, {}).get("model", "")) == "khopesh"
			vm_kat = str(Guns.SKINS.get(gsk, {}).get("model", "")) == "bonekatana"
			vm_model.position = Vector3(0.19, -0.19, -0.36)
			vm_model.scale = Vector3.ONE * (SCY_SCALE if vm_scy else 0.8)
			vm_model.rotation = SCY_ROT if vm_scy else Vector3(0.03, 0.06, 0)
			_vm_hands(vm_model, gid, vm_scy, vm_kat)
			cam.add_child(vm_model)
			vm_kick = 0.0
		if vm_model:   # recoil on every shot, a reload with a magazine swap, knife stab / slash
			var me2 = game._local_unit()
			var dt: float = get_process_delta_time()
			if me2 and me2.alive:
				if me2.fire_cd > vm_last_cd + 0.01 and gid != "knife" and not game.swd:   # a shot just went off
					vm_shot = 1.0
					vm_roll = randf_range(-1.0, 1.0)
				if me2.claw_t > vm_last_claw + 0.05:   # a new stab: alternate stab and slash
					vm_alt = not vm_alt
					vm_swing = SCY_SWING
					vm_kdir = (vm_kdir + 1) % (3 if vm_kat else 4)
				vm_last_cd = me2.fire_cd
				vm_last_claw = me2.claw_t
			vm_shot = maxf(vm_shot - dt * 11.0, 0.0)
			var gun: Dictionary = Guns.get_gun(gid)
			var heavy: float = clampf(float(gun.get("dmg", 20)) * float(gun.get("pellets", 1)) / 45.0, 0.5, 2.0)   # shotguns and snipers kick harder
			var kk: float = vm_shot * vm_shot
			vm_model.position = Vector3(0.19 + kk * 0.01 * vm_roll, -0.19 + kk * 0.018 * heavy, -0.36 + kk * 0.07 * heavy)
			vm_model.rotation = Vector3(0.03 + kk * 0.16 * heavy, 0.06, kk * 0.05 * vm_roll)
			var was_up := vm_ads > 0.9
			vm_ads = move_toward(vm_ads, 1.0 if game.ads else 0.0, dt * 7.0)   # NOVA: the scope comes to your eye
			if was_up != (vm_ads > 0.9):
				game.crosshair.queue_redraw()
			vm_aim = move_toward(vm_aim, 1.0 if game.aim else 0.0, dt * 8.0)   # aiming: the gun comes up toward the middle
			if vm_aim > 0:
				var am: float = smoothstep(0.0, 1.0, vm_aim)
				vm_model.position = vm_model.position.lerp(Vector3(0.08, -0.16, -0.4 + kk * 0.04), am)
				vm_model.rotation = vm_model.rotation.lerp(Vector3(kk * 0.08, 0.02, 0.0), am)
			if vm_ads > 0:
				var ae: float = smoothstep(0.0, 1.0, vm_ads)
				vm_model.position = vm_model.position.lerp(Vector3(0.0, -0.132 + kk * 0.01, -0.44 + kk * 0.03), ae)
				vm_model.rotation = vm_model.rotation.lerp(Vector3(kk * 0.05, 0.0, 0.0), ae)
			_vm_flash(vm_shot > 0.55 and gid != "knife" and not game.swd)
			var mag: Node3D = _vm_mag()
			mag.visible = false
			if me2 and me2.reload_t > 0 and Guns.LIST.has(gid):   # reloading: tilt, old magazine drops, new one in, slap, back
				var ph: float = clampf(1.0 - me2.reload_t / Guns.reload_time(gid), 0.0, 1.0)
				var tilt: float = clampf(ph / 0.2, 0.0, 1.0) * clampf((1.0 - ph) / 0.15, 0.0, 1.0)
				var slap: float = sin(clampf((ph - 0.72) / 0.1, 0.0, 1.0) * PI) if ph > 0.72 and ph < 0.82 else 0.0
				vm_model.position = Vector3(0.17, -0.19 - tilt * 0.1 + slap * 0.03, -0.36 + tilt * 0.04)
				vm_model.rotation = Vector3(0.03 + tilt * 0.35 - slap * 0.12, 0.06 - tilt * 0.25, tilt * 0.55)
				if ph > 0.22 and ph < 0.45:   # the old magazine falls out
					mag.visible = true
					var f: float = (ph - 0.22) / 0.23
					mag.position = vm_mag_home + Vector3(0.0, -0.32 * f * f, 0.02 * f)
					mag.rotation = Vector3(0.6 * f, 0, 0.3 * f)
				elif ph >= 0.45 and ph < 0.74:   # the new one comes up from below and clicks in
					mag.visible = true
					var f2: float = 1.0 - clampf((ph - 0.45) / 0.27, 0.0, 1.0)
					mag.position = vm_mag_home + Vector3(-0.05 * f2, -0.28 * f2, 0.0)
					mag.rotation = Vector3(0, 0, -0.4 * f2)
			vm_swing = maxf(vm_swing - dt, 0.0)
			if gid == "knife" and vm_scy:   # DEATH SCYTHE: held upright in both hands, big overhead swing down
				var k2: float = 1.0 - vm_swing / SCY_SWING if vm_swing > 0 else 0.0
				var up: float = _ease_out(clampf(k2 / 0.28, 0.0, 1.0))                 # wind up: raise it high
				var down: float = _ease_in(clampf((k2 - 0.28) / 0.22, 0.0, 1.0))      # strike: fast swing down
				var back: float = _ease_out(clampf((k2 - 0.62) / 0.38, 0.0, 1.0))     # recover
				var hit: float = down * (1.0 - back)
				var lift: float = up * (1.0 - down)
				vm_model.position = SCY_POS + Vector3(0.04 * lift - 0.2 * hit, 0.14 * lift + 0.04 * hit, 0.08 * lift - 0.1 * hit)
				vm_model.rotation = SCY_ROT + Vector3(0.55 * lift - 1.05 * hit, 0.1 * lift - 0.4 * hit, -0.12 * lift + 0.3 * hit)
				vm_model.position.y += sin(t * 2.0) * 0.004   # breathing
			elif gid == "knife" and vm_kat:   # KATANA (person): two hands; swings top-down, top-to-left, top-to-right in turn
				var k3: float = 1.0 - vm_swing / SCY_SWING if vm_swing > 0 else 0.0
				var up: float = _ease_out(clampf(k3 / 0.25, 0.0, 1.0))               # raise it over the head
				var down: float = _ease_in(clampf((k3 - 0.25) / 0.22, 0.0, 1.0))     # fast cut
				var back: float = _ease_out(clampf((k3 - 0.6) / 0.4, 0.0, 1.0))      # back to guard
				var hit: float = down * (1.0 - back)
				var lift: float = up * (1.0 - down)
				var end_p := Vector3(-0.02, -0.1, -0.1)
				var end_r := Vector3(-1.0, 0.0, 0.0)          # top to bottom
				if vm_kdir == 1:                               # top to left
					end_p = Vector3(-0.26, -0.08, -0.05)
					end_r = Vector3(-0.4, 0.9, 0.7)
				elif vm_kdir == 2:                             # top to right
					end_p = Vector3(0.2, -0.08, -0.05)
					end_r = Vector3(-0.4, -0.9, -0.7)
				vm_model.position = KAT_POS + Vector3(0.0, 0.08, 0.04) * lift + end_p * hit
				vm_model.rotation = KAT_ROT + Vector3(0.35, 0.0, 0.0) * lift + end_r * hit
				vm_model.position.y += sin(t * 2.0) * 0.004
			elif gid == "knife" and vm_khop and me2:   # KHOPESH (person): swings right-to-left, left-to-right, top-down, bottom-up in turn
				var k: float = 1.0 - clampf(me2.claw_t / 0.25, 0.0, 1.0)
				if me2.claw_t <= 0:
					k = 0.0
				var e: float = smoothstep(0.0, 1.0, k)
				var sw: float = sin(k * PI)   # reaches out in the middle of the swing
				match vm_kdir if me2.claw_t > 0 else -1:
					0:   # right to left
						vm_model.position = Vector3(0.3 - e * 0.42, -0.17 + sw * 0.04, -0.38 - sw * 0.1)
						vm_model.rotation = Vector3(0.1, 0.75 - e * 1.5, -1.2 + e * 0.3)
					1:   # left to right
						vm_model.position = Vector3(-0.12 + e * 0.42, -0.17 + sw * 0.04, -0.38 - sw * 0.1)
						vm_model.rotation = Vector3(0.1, -0.75 + e * 1.5, 1.2 - e * 0.3)
					2:   # top to bottom
						vm_model.position = Vector3(0.16, -0.02 - e * 0.3, -0.36 - sw * 0.12)
						vm_model.rotation = Vector3(0.9 - e * 1.8, 0.08, 0.0)
					3:   # bottom to top
						vm_model.position = Vector3(0.16, -0.32 + e * 0.3, -0.36 - sw * 0.12)
						vm_model.rotation = Vector3(-0.9 + e * 1.8, 0.08, 0.0)
			elif gid == "knife" and me2:   # the knife: stab (pull back, thrust) and slash (swing across), one after the other
				var k: float = 1.0 - clampf(me2.claw_t / 0.25, 0.0, 1.0)   # 0 -> 1 over the attack
				if me2.claw_t <= 0:
					k = 0.0
				if vm_alt:
					var back: float = clampf(k / 0.25, 0.0, 1.0) * (1.0 - clampf((k - 0.25) / 0.2, 0.0, 1.0))
					var thrust: float = sin(clampf((k - 0.2) / 0.8, 0.0, 1.0) * PI)
					vm_model.position = Vector3(0.2 - thrust * 0.1, -0.2 + thrust * 0.06, -0.36 + back * 0.08 - thrust * 0.26)
					vm_model.rotation = Vector3(0.03 - thrust * 0.25, 0.06 + thrust * 0.2, -back * 0.3)
				else:
					var sw: float = sin(k * PI)
					var across: float = k
					vm_model.position = Vector3(0.24 - across * 0.32, -0.18 + sw * 0.05, -0.4 - sw * 0.08)
					vm_model.rotation = Vector3(0.2 - sw * 0.4, 0.5 - across * 1.1, -0.6 + across * 1.2)
			if vm_inspect > 0:   # Y: inspect the weapon; shooting, reloading or attacking stops it
				vm_inspect = maxf(vm_inspect - dt, 0.0)
				if vm_shot > 0.5 or (me2 and (me2.reload_t > 0 or me2.claw_t > 0)) or me2 == null or not me2.alive:
					vm_inspect = 0.0
				else:
					var ik: float = 1.0 - vm_inspect / INSPECT_TIME
					var keys: Array = KATANA_KEYS if vm_kat else INSPECT_KEYS
					for ki in keys.size() - 1:
						var ka: Array = keys[ki]
						var kb: Array = keys[ki + 1]
						if ik >= ka[0] and ik <= kb[0]:
							var f: float = smoothstep(0.0, 1.0, (ik - ka[0]) / (kb[0] - ka[0]))
							vm_model.position += (ka[1] as Vector3).lerp(kb[1], f) * (0.6 if vm_scy else 1.0)
							vm_model.rotation += (ka[2] as Vector3).lerp(kb[2], f) * (0.5 if vm_scy else 1.0)
							break
			if game.swd:   # SWORDSMAN: the sword swings across on click
				var sw: float = clampf(me2.claw_t / 0.25, 0.0, 1.0) if me2 else 0.0
				vm_model.position = Vector3(0.22 - sw * 0.25, -0.2 + sw * 0.06, -0.4)
				vm_model.rotation = Vector3(0.35 - sw * 0.9, 0.1 + sw * 0.6, -0.25 + sw * 1.1)
			vm_model.visible = me2 != null and me2.alive and me2.sub_t <= 0 and (me2.wolf_t <= 0 or me2.ability == "reaper") and not game.scoped and game.spectate_target() == null and game.cam_view() == null and me2.plant_t <= 0 and not Unit.flag_hand and vm_ads <= 0.9
			# FENIR's wolf form: two furry clawed arms instead of the gun; they swipe on click
			var wolf_on: bool = me2 != null and me2.alive and me2.wolf_t > 0 and me2.ability != "reaper" and game.spectate_target() == null
			if wolf_on and vm_claws == null:
				vm_claws = _make_claws()
				cam.add_child(vm_claws)
			if vm_claws:
				vm_claws.visible = wolf_on
				if wolf_on:
					var sw: float = clampf(me2.claw_t / 0.25, 0.0, 1.0)
					vm_claws.get_child(1).position = Vector3(0.2 - sw * 0.3, -0.2 + sw * 0.08, -0.38 - sw * 0.1)
					vm_claws.get_child(1).rotation.z = -0.5 + sw * 1.2
	for u in game.units:
		var d := _unit_node(u)
		var vis: bool = u.alive and not u.gone and (u != me or game.cam_view() != null) and u.modulate.a > 0.2
		d.root.visible = vis
		d.label.visible = vis and u != me and u.team == game._my_team()   # no name or health above enemies
		if not vis:
			continue
		var ch: String = Abilities.char_of(u.ability, u.board_name)
		if ch == "wolf" and u.wolf_t > 0:
			ch = "wolf_form"   # FENIR turned into the wolf
		elif ch == "fox" and u.wolf_t > 0:
			ch = "fox_form"    # ASTRAT turned into the kitsune
		elif ch == "reaper" and u.wolf_t > 0:
			ch = "reaper_form"   # THANATOS turned into Death
		if d.char != ch:   # character color on the helmet
			d.char = ch
			d.helmet.material_override = _mat(Abilities.LIST.get(ch, Abilities.LIST["wolf"]).color)
			_set_kai(d, u, ch)
		if d.kai:   # real model (KAI, BRUNO) with walk / run / dash animation
			# far away: a simple soldier instead of the full model (much faster to draw)
			var far: bool = cam.global_position.distance_to(d.root.position) > FAR_LOD
			d.kai.visible = not far
			d.body.visible = far
			d.gun.visible = far
			d.helmet.visible = far
			var dt := maxf(get_process_delta_time(), 0.001)
			var v: float = u.global_position.distance_to(d.prev) / dt / TILE
			d.speed = lerpf(d.speed, minf(v, 40.0), minf(1.0, dt * 12.0))
			if not far:
				d.kai.animate(dt, d.speed, u.dash_t > 0, u.crouching or u.plant_t > 0)   # STORM FLAG: kneel while planting / pulling
			_update_held(d, u, ch)
			if not far:
				_anim_held(d, u, ch, dt)
		d.prev = u.global_position
		d.root.position = _to3(u.global_position, u.jump_h())
		if u.reb_phase == 1:   # NEKHBET rises out of the sand mound
			d.root.position.y -= 1.3 * clampf(u.reb_t / Unit.REB_EMERGE, 0.0, 1.0)
		_set_sand_ghost(d.root, u.reb_phase == 2)   # NEKHBET's sand form: see-through and golden
		d.body.scale.y = 0.7 if (u.crouching or u.plant_t > 0) else 1.0
		d.root.rotation.y = -u.aim_dir.angle()
		d.label.position = _to3(u.global_position, 1.25 if d.kai and d.kai.visible else 1.55)
		d.label.text = "%s  %d" % [u.board_name, u.hp] + ("  GUN LOCKED" if u.lock_t > 0 else "")
		if u.take_t > 0 or u.score_t > 0:   # others see who is stealing / planting a flag
			var hk := clampf(maxf(u.take_t, u.score_t) / game.HOLD_TIME, 0.0, 1.0)
			d.label.text += "\n%s [%s%s]" % ["STEALING" if u.take_t > 0 else "PLANTING", "|".repeat(int(hk * 10)), ".".repeat(10 - int(hk * 10))]
	_refresh_beams()
	_refresh_scent()
	# KAI's wind gust: a see-through wave flying forward
	for u in game.units:
		if u.wind_t <= 0 and not wind_nodes.has(u):
			continue
		if not wind_nodes.has(u):
			var wn := Node3D.new()
			var wm := _mat(Color(0.75, 0.95, 1.0, 0.28))
			wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			wm.cull_mode = BaseMaterial3D.CULL_DISABLED
			for k in 3:
				var w := MeshInstance3D.new()
				w.mesh = _box(Vector3(0.06, 0.7, 1.0))
				w.material_override = wm
				wn.add_child(w)
			world.add_child(wn)
			wind_nodes[u] = wn
		var node: Node3D = wind_nodes[u]
		node.visible = u.wind_t > 0 and u.alive
		if node.visible:
			var p: float = 1.0 - u.wind_t / 0.35
			node.position = _to3(u.global_position, 0.0)
			node.rotation.y = -u.aim_dir.angle()
			for k in 3:
				var q := clampf(p - k * 0.15, 0.0, 1.0)
				var w: MeshInstance3D = node.get_child(k)
				w.position = Vector3(0.4 + q * 3.6, 0.6 + k * 0.08, 0)
				w.scale = Vector3(1, 1, 0.6 + q * 3.5)
	for i in car_nodes.size():   # CABLE CAR ISLANDS: the cabins move
		car_nodes[i].position = _to3(game.car_state(i)[0], 0.0)
	for i in mini(flag_nodes.size(), game.flags.size()):
		var f = game.flags[i]
		flag_nodes[i].visible = f.visible   # no flag for empty SWORDSMAN teams (and none in 1 vs 1)
		flag_nodes[i].position = _to3(f.global_position, 0.6 if f.state == "carried" else 0.0)
	_sf_refresh(get_process_delta_time())
	if potion_nodes.size() != game.potions.size():
		for pn in potion_nodes:
			pn.queue_free()
		potion_nodes.clear()
		_build_potions()
	for i in potion_nodes.size():
		var p = game.potions[i]
		potion_nodes[i].visible = p.wait <= 0
		potion_nodes[i].position = _to3(p.pos, 0.45 + sin(t * 3.0) * 0.08)
	# bullets
	if air_mat == null:
		air_mat = _mat(Color(0.75, 0.97, 1.0, 0.45))
		air_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var list := []
	if game.together and not game.is_host:
		for b in game.net_bullets:
			list.append([b[0], b.size() > 2 and b[2], b.size() > 3 and b[3], b[4] if b.size() > 4 else 0.75, b[5] if b.size() > 5 else "", b.size() > 6 and b[6], b.size() > 8 and b[8], b[7] if b.size() > 7 else Vector2.RIGHT, b[9] if b.size() > 9 else ""])
	else:
		for b in game.get_tree().get_nodes_in_group("bullets"):
			list.append([b.global_position, b.air, b.grenade, b.h, b.lob, b.arrow, b.crow, b.dir, b.tint])
	if gren_mat == null:
		gren_mat = _mat(Color(0.25, 0.35, 0.18))
		blast_mat = _mat(Color(1.0, 0.65, 0.2, 0.6))
		blast_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# grenade explosions: orange balls that grow and fade
	while blast_pool.size() < game.blasts.size():
		var bm := MeshInstance3D.new()
		var bs := SphereMesh.new()
		bs.radius = 1.0
		bs.height = 2.0
		bm.mesh = bs
		bm.material_override = blast_mat.duplicate()
		world.add_child(bm)
		blast_pool.append(bm)
	for i in blast_pool.size():
		blast_pool[i].visible = i < game.blasts.size()
		if i < game.blasts.size():
			var k: float = clampf(game.blasts[i][1] / 0.45, 0.0, 1.0)
			blast_pool[i].position = _to3(game.blasts[i][0], 0.5)
			blast_pool[i].scale = Vector3.ONE * lerpf(0.3, 2.5, sqrt(k))
			blast_pool[i].material_override.albedo_color = Color(1.0, 0.65, 0.2, 0.65 * (1.0 - k))
	while bullet_pool.size() < list.size():
		var m := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.07
		sm.height = 0.14
		m.mesh = sm
		m.material_override = bullet_mat
		world.add_child(m)
		bullet_pool.append(m)
	for i in bullet_pool.size():
		bullet_pool[i].visible = i < list.size()
		if i < list.size():
			bullet_pool[i].position = _to3(list[i][0], 0.75)
			var big: bool = list[i][1]   # KAI's air blast: big see-through ball
			var gren: bool = list[i][2]  # BRUNO's grenade
			bullet_pool[i].position.y = list[i][3] + (0.1 if gren else 0.0)
			bullet_pool[i].scale = Vector3.ONE * (9.0 if big else (1.6 if gren else 1.0))
			bullet_pool[i].material_override = air_mat if big else (gren_mat if gren else bullet_mat)
			if list[i].size() > 8 and list[i][8] == "holy":   # EXFEL skins: glowing cyan-gold bullets
				if not lob_mats.has("holy_shot"):
					lob_mats["holy_shot"] = _glow(Color(0.5, 0.95, 1.0))
				bullet_pool[i].material_override = lob_mats["holy_shot"]
				bullet_pool[i].scale = Vector3.ONE * 1.25
			if list[i].size() > 8 and list[i][8] == "sun":   # HYDROX skins (person): gold and blue bullets, every other one
				if not lob_mats.has("sun_shot"):
					lob_mats["sun_shot"] = _glow(Color(1.0, 0.78, 0.2))
					lob_mats["sun_shot2"] = _glow(Color(0.2, 0.55, 1.0))
				bullet_pool[i].material_override = lob_mats["sun_shot" if i % 2 == 0 else "sun_shot2"]
				bullet_pool[i].scale = Vector3.ONE * 1.25
			if list[i].size() > 8 and list[i][8] == "bone":   # OSSIS skins: teal bullets
				if not lob_mats.has("bone_shot"):
					lob_mats["bone_shot"] = _glow(Color(0.35, 1.0, 0.85))
				bullet_pool[i].material_override = lob_mats["bone_shot"]
				bullet_pool[i].scale = Vector3.ONE * 1.2
			if list[i].size() > 8 and list[i][8] == "red":   # DEATH skins: red bullets
				if not lob_mats.has("red_shot"):
					lob_mats["red_shot"] = _glow(Color(1.0, 0.1, 0.05))
				bullet_pool[i].material_override = lob_mats["red_shot"]
				bullet_pool[i].scale = Vector3.ONE * 1.25
			if list[i][5]:   # REX's fire arrow
				if not lob_mats.has("arrow"):
					lob_mats["arrow"] = _glow(Color(1.0, 0.45, 0.1))
				bullet_pool[i].scale = Vector3.ONE * 1.4
				bullet_pool[i].material_override = lob_mats["arrow"]
			var lob: String = list[i][4]   # MIA's potion / pollen ball, REX's flash
			if lob != "":
				if not lob_mats.has(lob):
					lob_mats[lob] = _glow(Color(0.5, 1.0, 0.3)) if lob == "miasma" else _glow(Color(1.0, 1.0, 0.75)) if lob == "flash" else _glow(Color(0.2, 0.95, 0.95)) if lob == "ping" else _glow(Color(0.4, 0.8, 1.0)) if lob == "orb" else _mat(Color(0.4, 1.0, 0.55) if lob == "potion" else Color(1.0, 0.6, 0.8))
				bullet_pool[i].scale = Vector3.ONE * 1.8
				bullet_pool[i].material_override = lob_mats[lob]
			if list[i][6]:   # SHADE's crows: drawn as a flock below
				bullet_pool[i].visible = false
	_refresh_crows(list)
	_refresh_zones()
	_refresh_critters()
	_refresh_waves()
	_refresh_chains()


## BASTION's steel wall: thick metal plates with orange lights.
func _steel_wall() -> Node3D:
	var n := Node3D.new()
	var L: float = game.STEEL_LEN / TILE
	var T: float = game.STEEL_THICK / TILE
	var body := MeshInstance3D.new()
	body.mesh = _box(Vector3(L, 2.4, T))
	body.position.y = 1.2
	var mm := _mat(Color(0.62, 0.64, 0.67))
	mm.metallic = 0.25
	mm.roughness = 0.45
	body.material_override = mm
	n.add_child(body)
	for k in 5:
		var rib := MeshInstance3D.new()
		rib.mesh = _box(Vector3(0.12, 2.5, T + 0.08))
		rib.position = Vector3(-L / 2.0 + 0.1 + k * (L - 0.2) / 4.0, 1.25, 0)
		rib.material_override = _mat(Color(0.38, 0.4, 0.43))
		n.add_child(rib)
	for side in [-1, 1]:
		var lt := MeshInstance3D.new()
		lt.mesh = _box(Vector3(L * 0.8, 0.08, 0.04))
		lt.position = Vector3(0, 2.1, side * (T / 2.0 + 0.02))
		lt.material_override = _glow(Color(1.0, 0.5, 0.1))
		n.add_child(lt)
	return n


## KIFF's X: a tall wall of water rolling along its path, with white foam on top.
## BASTION's X uses the same list: a glowing orange steel-fist blast.
var wave_pool := []
var fist_pool := []
var slash_pool := []
## REEL's chains: links from his hand to the hook (gold for the binding chain).
var chain_mm: MultiMeshInstance3D = null
func _refresh_chains() -> void:
	if chain_mm == null:
		chain_mm = MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		var tm := TorusMesh.new()
		tm.inner_radius = 0.05
		tm.outer_radius = 0.085
		tm.rings = 8
		tm.ring_segments = 5
		mm.mesh = tm
		mm.instance_count = 400
		mm.visible_instance_count = 0
		chain_mm.multimesh = mm
		chain_mm.material_override = _vc_mat(0.3)
		world.add_child(chain_mm)
	var mm := chain_mm.multimesh
	var n := 0
	for c in game.chains_to_draw():
		var fl: Vector2 = c[1] - c[0]
		var start: Vector2 = c[0] + fl.limit_length(26.0)   # from his hand, a bit in front (not from the eyes)
		var a := _to3(start, 0.9)
		var b := _to3(c[1], 1.0)
		var d := b - a
		var links := mini(int(d.length() / 0.15) + 1, 400 - n - 1)
		if links <= 0 or d.length() < 0.01:
			continue
		var dirn := d.normalized()
		var side := dirn.cross(Vector3.UP).normalized() if absf(dirn.y) < 0.99 else Vector3.RIGHT
		var col := Color(1.0, 0.8, 0.3) if c[2] == "bind" else Color(0.6, 0.6, 0.64)
		for k in links:
			var p := a + d * (float(k) / links)
			var up := side if k % 2 == 0 else dirn.cross(side)
			var bas := Basis.looking_at(dirn, up)
			mm.set_instance_transform(n, Transform3D(bas * Basis(Vector3.RIGHT, PI / 2), p))
			mm.set_instance_color(n, col)
			n += 1
		# the hook
		mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * 1.3), b))
		mm.set_instance_color(n, Color(1.0, 0.55, 0.15))
		n += 1
	mm.visible_instance_count = n


var tracer_pool := []


## LONGSHOT shots: a bright thin line from the gun to where it hit, fading fast.
func _refresh_tracers() -> void:
	var ts: Array = game.tracers
	while tracer_pool.size() < ts.size():
		var m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.025, 0.025, 1.0)
		m.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1.0, 0.95, 0.7, 0.9)
		m.material_override = mat
		world.add_child(m)
		tracer_pool.append(m)
	for i in tracer_pool.size():
		var m: MeshInstance3D = tracer_pool[i]
		m.visible = i < ts.size()
		if i >= ts.size():
			continue
		var a3 := _to3(ts[i][0], ts[i][2])
		var b3 := _to3(ts[i][1], ts[i][3])
		var ln: float = maxf(a3.distance_to(b3), 0.05)
		m.position = (a3 + b3) / 2.0
		if ln > 0.06:
			m.look_at(b3, Vector3.UP if absf((b3 - a3).normalized().y) < 0.99 else Vector3.RIGHT)
		m.scale = Vector3(1, 1, ln)
		var tc := Color(1.0, 0.12, 0.05) if ts[i].size() > 5 and ts[i][5] == "red" else Color(1.0, 0.95, 0.7)
		if ts[i].size() > 5 and ts[i][5] == "holy":
			tc = Color(0.5, 0.95, 1.0)
		if ts[i].size() > 5 and ts[i][5] == "bone":   # OSSIS: teal lines
			tc = Color(0.35, 1.0, 0.85)
		if ts[i].size() > 5 and ts[i][5] == "sun":   # HYDROX: gold and blue lines, every other shot
			tc = Color(1.0, 0.8, 0.25) if i % 2 == 0 else Color(0.25, 0.6, 1.0)
		tc.a = 0.9 * clampf(ts[i][4] / game.TRACER_TIME, 0.0, 1.0)
		m.material_override.albedo_color = tc


func _refresh_waves() -> void:
	_refresh_tracers()
	var all: Array = game.waves
	var ws: Array = all.filter(func(w): return w[w.size() - 1] != "steel" and w[w.size() - 1] != "slash" and w[w.size() - 1] != "reap")
	var sl: Array = all.filter(func(w): return w[w.size() - 1] == "slash" or w[w.size() - 1] == "reap")
	_refresh_souls()
	while slash_pool.size() < sl.size():   # GALLAHAD's sword wave: a thin red-white crescent
		var sn := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.9
		tm.outer_radius = 1.15
		tm.rings = 24
		tm.ring_segments = 6
		sn.mesh = tm
		sn.scale = Vector3(1.0, 0.25, 0.55)
		sn.material_override = _glow(Color(1.0, 0.35, 0.3))
		world.add_child(sn)
		slash_pool.append(sn)
	for i in slash_pool.size():
		var sn: MeshInstance3D = slash_pool[i]
		sn.visible = i < sl.size()
		if i < sl.size():
			sn.position = _to3(sl[i][0], 0.9)
			sn.rotation.y = -sl[i][1].angle() - PI / 2.0
	var bl: Array = all.filter(func(w): return w[w.size() - 1] == "steel")
	while fist_pool.size() < bl.size():
		var bn := Node3D.new()
		var core := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.55
		sm.height = 1.1
		core.mesh = sm
		core.material_override = _glow(Color(1.0, 0.55, 0.15))
		core.position.y = 1.0
		bn.add_child(core)
		var halo := MeshInstance3D.new()
		var hs := SphereMesh.new()
		hs.radius = 1.3
		hs.height = 2.0
		halo.mesh = hs
		halo.scale = Vector3(1, 1, 1.8)
		var hm := _mat(Color(1.0, 0.45, 0.1, 0.35))
		hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		halo.material_override = hm
		halo.position.y = 1.0
		bn.add_child(halo)
		world.add_child(bn)
		fist_pool.append(bn)
	for i in fist_pool.size():
		var bn: Node3D = fist_pool[i]
		bn.visible = i < bl.size()
		if i < bl.size():
			bn.position = _to3(bl[i][0], 0.0)
			bn.rotation.y = -bl[i][1].angle() - PI / 2.0
	while wave_pool.size() < ws.size():
		var root := Node3D.new()
		var body := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(game.WAVE_W / TILE, 2.6, 1.1)
		body.mesh = bm
		body.position.y = 1.3
		var wm := _mat(Color(0.15, 0.55, 0.95, 0.7))
		wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wm.emission_enabled = true
		wm.emission = Color(0.05, 0.3, 0.6)
		body.material_override = wm
		root.add_child(body)
		var foam := MeshInstance3D.new()
		var fm := CapsuleMesh.new()
		fm.radius = 0.35
		fm.height = game.WAVE_W / TILE
		foam.mesh = fm
		foam.rotation.z = PI / 2
		foam.position = Vector3(0, 2.6, 0.35)
		foam.material_override = _mat(Color(0.92, 0.97, 1.0))
		root.add_child(foam)
		world.add_child(root)
		wave_pool.append(root)
	for i in wave_pool.size():
		var root: Node3D = wave_pool[i]
		root.visible = i < ws.size()
		if i >= ws.size():
			continue
		var d: Vector2 = ws[i][1]
		root.position = _to3(ws[i][0], 0.0)
		root.rotation.y = -d.orthogonal().angle()
		var left: float = ws[i][2]
		root.scale.y = clampf(left / 120.0, 0.2, 1.0)   # sinks at the end


## SHADE's F: a small flock of black crows with purple eyes, flapping.
var crow_pool := []
var crow_mat: StandardMaterial3D = null
func _refresh_crows(list: Array) -> void:
	var cs := list.filter(func(b): return b[6])
	if crow_mat == null:
		crow_mat = _mat(Color(0.06, 0.03, 0.09))
	while crow_pool.size() < cs.size():
		var flock := Node3D.new()
		for j in 5:
			var bird := Node3D.new()
			var body := MeshInstance3D.new()
			var bm := SphereMesh.new()
			bm.radius = 0.07
			bm.height = 0.2
			body.mesh = bm
			body.rotation.x = PI / 2
			body.material_override = crow_mat
			bird.add_child(body)
			for side in [-1, 1]:
				var w := MeshInstance3D.new()
				var wm := BoxMesh.new()
				wm.size = Vector3(0.24, 0.02, 0.1)
				w.mesh = wm
				w.material_override = crow_mat
				w.position = Vector3(side * 0.12, 0, 0)
				bird.add_child(w)
			var eye := MeshInstance3D.new()
			var em := SphereMesh.new()
			em.radius = 0.025
			em.height = 0.05
			eye.mesh = em
			eye.material_override = _glow(Color(0.75, 0.4, 1.0))
			eye.position = Vector3(0, 0.02, -0.1)
			bird.add_child(eye)
			flock.add_child(bird)
		var haze := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 0.35
		hm.height = 0.5
		haze.mesh = hm
		var hmat := _mat(Color(0.4, 0.1, 0.65, 0.25))
		hmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		haze.material_override = hmat
		flock.add_child(haze)
		world.add_child(flock)
		crow_pool.append(flock)
	var t := Time.get_ticks_msec() / 1000.0
	for i in crow_pool.size():
		var flock: Node3D = crow_pool[i]
		flock.visible = i < cs.size()
		if i >= cs.size():
			continue
		var d: Vector2 = cs[i][7]
		flock.position = _to3(cs[i][0], cs[i][3])
		flock.scale = Vector3.ONE * 1.7
		flock.rotation.y = atan2(-d.x, -d.y) if d != Vector2.ZERO else 0.0
		for j in 5:
			var bird: Node3D = flock.get_child(j)
			bird.position = Vector3((j - 2) * 0.16, sin(t * 7.0 + j * 1.7) * 0.06 + (j % 2) * 0.08, absf(j - 2) * 0.14)
			var flap := sin(t * 28.0 + j) * 0.7
			bird.get_child(1).rotation.z = flap
			bird.get_child(2).rotation.z = -flap


## REX's sun beam: a long glowing bar from his gun to where it stops.
var beam_nodes := {}
func _refresh_beams() -> void:
	for u in game.units:
		var on: bool = u.beam_t > 0 and u.alive
		if not on and not beam_nodes.has(u):
			continue
		if not beam_nodes.has(u):
			var bn := Node3D.new()
			var core := MeshInstance3D.new()
			core.mesh = _box(Vector3(0.12, 0.12, 1.0))
			core.material_override = _glow(Color(1.0, 0.97, 0.75))
			bn.add_child(core)
			var halo := MeshInstance3D.new()
			halo.mesh = _box(Vector3(0.26, 0.26, 1.0))
			var hm := _mat(Color(1.0, 0.85, 0.3, 0.35))
			hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			halo.material_override = hm
			bn.add_child(halo)
			world.add_child(bn)
			beam_nodes[u] = bn
		var node: Node3D = beam_nodes[u]
		node.visible = on
		if on:
			# from the gun hand (a bit right and low, so you can see your own beam) to where it stops
			var a: Vector2 = u.global_position + u.aim_dir.orthogonal() * -9.0 + u.aim_dir * 24.0
			var s3 := _to3(a, 0.55 + u.jump_h())
			var e3 := _to3(u.beam_end(), 0.85)
			node.position = (s3 + e3) / 2.0
			if s3.distance_to(e3) > 0.05:
				node.look_at(e3, Vector3.UP)
			for c in node.get_children():
				c.scale.z = maxf(s3.distance_to(e3), 0.1)


func _glow(c: Color) -> StandardMaterial3D:
	var m := _mat(c)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 2.5
	return m


## MIA's areas: pink pollen cloud (hard to see through) and green healing circle.
func _refresh_zones() -> void:
	var zs: Array = game.zones
	while zone_pool.size() < zs.size():
		var root := Node3D.new()
		var cloud := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 2.0
		cloud.mesh = sm
		var cm := StandardMaterial3D.new()
		cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cm.cull_mode = BaseMaterial3D.CULL_DISABLED
		cloud.material_override = cm
		root.add_child(cloud)
		world.add_child(root)
		zone_pool.append(root)
	for i in zone_pool.size():
		var root: Node3D = zone_pool[i]
		root.visible = i < zs.size()
		if i >= zs.size():
			continue
		var z: Array = zs[i]
		var r: float = game.zone_radius(z[1]) / TILE
		var a := clampf(z[3] / 0.4, 0.0, 1.0)
		var cloud: MeshInstance3D = root.get_child(0)
		var cm: StandardMaterial3D = cloud.material_override
		root.position = _to3(z[0], 0.0)
		root.rotation = Vector3.ZERO
		if root.get_child_count() > 1:
			root.get_child(1).visible = false
		if z[1] == "flash":
			var k: float = 1.0 - z[3] / 0.35
			var fr: float = lerpf(0.4, 3.5, k)
			cloud.scale = Vector3(fr, fr, fr)
			cloud.position.y = 0.9
			cm.albedo_color = Color(1.0, 1.0, 0.85, 0.9 * (1.0 - k))
		elif z[1] == "shadow":   # SHADE's shadow step: a dark purple column
			cloud.scale = Vector3(r, 1.3, r)
			cloud.position.y = 0.9
			cm.albedo_color = Color(0.3, 0.06, 0.5, 0.6 * a)
		elif z[1] == "darkstep":   # ANNIE's dark step: black-purple smoke behind her
			var k3: float = clampf(z[3] / 1.2, 0.0, 1.0)
			cloud.scale = Vector3(r * (1.3 - k3 * 0.3), 0.9 * k3 + 0.1, r * (1.3 - k3 * 0.3))
			cloud.position.y = 0.4
			cm.albedo_color = Color(0.07, 0.04, 0.16, 0.55 * k3)
		elif z[1] == "trail":   # KIFF under the ground: bubbling water on the surface
			var k2: float = clampf(z[3] / 1.6, 0.0, 1.0)
			cloud.scale = Vector3(r * (1.4 - k2 * 0.4), 0.05, r * (1.4 - k2 * 0.4))
			cloud.position.y = 0.03
			cm.albedo_color = Color(0.3, 0.75, 1.0, 0.7 * k2)
		elif z[1] == "ping":   # VEX's disc: a teal scan ring spreads out on the ground
			var ph: float = 1.0 - clampf(z[4] / game.PING_EVERY, 0.0, 1.0)
			cloud.scale = Vector3(r * ph + 0.2, 0.04, r * ph + 0.2)
			cloud.position.y = 0.05
			cm.albedo_color = Color(0.2, 1.0, 1.0, 0.45 * (1.0 - ph) * a + 0.05)
		elif z[1] == "mute":   # VEX's mute wave: a purple ripple in front of him
			var mk: float = 1.0 - z[3] / 0.6
			var fwd := Vector2.from_angle(z[5])
			root.position = _to3(z[0] + fwd * game.MUTE_RANGE * 0.5 * mk, 0.0)
			cloud.scale = Vector3(1.5 + mk * 4.0, 0.9, 1.5 + mk * 4.0)
			cloud.position.y = 0.9
			cm.albedo_color = Color(0.75, 0.4, 1.0, 0.4 * (1.0 - mk))
		elif z[1] == "damp":   # RIO's dampen field: a blue-purple pressure wave in front of him
			var dk2: float = 1.0 - z[3] / 0.5
			var dfw := Vector2.from_angle(z[5])
			root.position = _to3(z[0] + dfw * game.DAMP_RANGE * 0.5 * dk2, 0.0)
			cloud.scale = Vector3(1.2 + dk2 * 3.5, 0.5 + dk2 * 0.4, 1.2 + dk2 * 3.5)
			cloud.position.y = 0.6
			cm.albedo_color = Color(0.45, 0.4, 1.0, 0.45 * (1.0 - dk2))
		elif z[1] == "portal":   # NEXUS's portal: a swirling purple disc standing up
			var pt2 := Time.get_ticks_msec() / 1000.0
			cloud.scale = Vector3(r * 1.3, 0.35 + 0.05 * sin(pt2 * 6.0), r * 1.3)
			cloud.position.y = 0.0
			cm.albedo_color = Color(0.55, 0.25, 1.0, 0.55 if int(pt2 * 8) % 2 == 0 else 0.45)
		elif z[1] == "miasma" or z[1] == "biohazard":   # HEZA: a green toxic cloud
			var hr3: float = (z[6] / TILE) if z[1] == "biohazard" else r
			var wob3: float = 0.04 * sin(Time.get_ticks_msec() / 260.0)
			cloud.scale = Vector3(hr3, hr3 * (0.55 + wob3), hr3)
			cloud.position.y = 0.0
			cm.albedo_color = Color(0.35, 0.85, 0.15, (0.42 if z[1] == "biohazard" else 0.36) * a)
		elif z[1] == "acid":   # HEZA's hidden trap: a little green plate, only her team sees it
			if z[2] != game._my_team():
				root.visible = false
				continue
			cloud.scale = Vector3(0.35, 0.04, 0.35)
			cloud.position.y = 0.03
			cm.albedo_color = Color(0.45, 1.0, 0.25, 0.75)
		elif z[1] == "foxalert":   # only a HUD message
			root.visible = false
			continue
		elif z[1] == "ward" or z[1] == "sanctum":   # AZRAEL: a soft golden dome of light
			var wt := Time.get_ticks_msec() / 1000.0
			cloud.scale = Vector3(r, r * (0.55 if z[1] == "ward" else 0.75), r)
			cloud.position.y = 0.0
			cm.albedo_color = Color(1.0, 0.85, 0.4, (0.2 + 0.04 * sin(wt * 4.0)) * a)
		elif z[1] == "holy":   # AZRAEL's wing trail: golden light on the ground
			var hk: float = clampf(z[3] / game.HOLY_TIME, 0.0, 1.0)
			cloud.scale = Vector3(r, 0.05 + 0.25 * hk, r)
			cloud.position.y = 0.05
			cm.albedo_color = Color(1.0, 0.9, 0.55, 0.55 * hk)
		elif z[1] == "judge":   # AZRAEL's X: the beam grows down from the sky onto the target
			var jk: float = 1.0 - clampf(z[3] / Unit.RISE_TIME, 0.0, 1.0)
			cloud.scale = Vector3(0.25 + jk * 0.6, 14.0, 0.25 + jk * 0.6)
			cloud.position.y = 14.0
			cm.albedo_color = Color(1.0, 0.93, 0.6, 0.25 + jk * 0.5)
		elif z[1] == "judgeblast":   # the beam hits: a bright flash
			var bk: float = 1.0 - z[3] / 0.6
			cloud.scale = Vector3.ONE * r * (0.4 + 0.7 * bk)
			cloud.position.y = 0.4
			cm.albedo_color = Color(1.0, 0.95, 0.7, 0.85 * (1.0 - bk))
		elif z[1] == "ninefire":   # ASTRAT kitsune: a fire dome that grows and fades
			var nk: float = 1.0 - z[3] / 0.6
			cloud.scale = Vector3(r, r * 0.45, r) * (0.4 + 0.6 * nk)
			cloud.position.y = 0.0
			cm.albedo_color = Color(1.0, 0.5, 0.12, 0.6 * (1.0 - nk))
		elif z[1] == "tailbind":   # ASTRAT kitsune: a spectral tail stretched to the target
			var tb_a := _to3(z[0], 0.9)
			var tb_b := _to3(z[6], 0.9)
			var tl: float = maxf(tb_a.distance_to(tb_b), 0.1)
			root.position = (tb_a + tb_b) / 2.0
			root.look_at(tb_b, Vector3.UP, true)
			cloud.scale = Vector3(0.18, 0.18, tl / 2.0)
			cloud.position = Vector3.ZERO
			cm.albedo_color = Color(1.0, 0.85, 0.7, 0.7)
			continue
		elif z[1] == "foxfire":   # ASTRAT's fox spirit flame: a bright orange flame at head height
			var fw: float = 0.3 + 0.05 * sin(Time.get_ticks_msec() / 60.0)
			cloud.scale = Vector3(fw, fw * 1.5, fw)
			cloud.position.y = 1.0
			cm.albedo_color = Color(1.0, 0.6, 0.15, 0.9)
		elif z[1] == "acidburst":   # the trap goes off: a green splash
			var ak: float = 1.0 - z[3] / 0.6
			cloud.scale = Vector3.ONE * (0.5 + ak * r)
			cloud.position.y = 0.3
			cm.albedo_color = Color(0.5, 1.0, 0.2, 0.6 * (1.0 - ak))
		elif z[1] == "blackhole":   # NEXUS's black hole: dark core with spinning rings
			if root.get_meta("deco", "") != "blackhole":
				if root.get_child_count() > 1:
					root.get_child(1).queue_free()
					root.remove_child(root.get_child(1))
				var bd := _grav_deco("well", r)
				bd.scale = Vector3.ONE * 0.6
				root.add_child(bd)
				root.set_meta("deco", "blackhole")
			var bhd: Node3D = root.get_child(1)
			bhd.visible = true
			var bt := Time.get_ticks_msec() / 1000.0
			for bi in bhd.get_child_count():
				var bch := bhd.get_child(bi)
				if bch.has_meta("spin"):
					bch.rotation.y = bt * float(bch.get_meta("spin")) * 2.0
			cloud.scale = Vector3(0.5, 0.5, 0.5)
			cloud.position.y = 0.95
			cm.albedo_color = Color(0.01, 0.0, 0.03, 0.95 * a)
		elif z[1] == "shear":   # NEXUS's void shear: a quick purple flash in front of her
			var sk: float = 1.0 - z[3] / 0.3
			cloud.scale = Vector3(1.5 + sk * 2.0, 0.25, 1.5 + sk * 2.0)
			cloud.position.y = 1.0
			cm.albedo_color = Color(0.8, 0.5, 1.0, 0.6 * (1.0 - sk))
		elif z[1] == "orb":   # MIGU's electric orb: a crackling blue dome
			var fl2: bool = (Time.get_ticks_msec() / 70) % 3 == 0
			cloud.scale = Vector3(r, r * 0.75, r)
			cloud.position.y = 0.0
			cm.albedo_color = Color(0.35, 0.75, 1.0, (0.34 if fl2 else 0.24) * a)
		elif z[1] == "anchor" or z[1] == "well":   # RIO: gravity anchor / singularity well
			if root.get_meta("deco", "") != z[1]:
				if root.get_child_count() > 1:
					root.get_child(1).queue_free()
					root.remove_child(root.get_child(1))
				root.add_child(_grav_deco(z[1], r))
				root.set_meta("deco", z[1])
			var gd: Node3D = root.get_child(1)
			gd.visible = true
			var tt := Time.get_ticks_msec() / 1000.0
			for gi in gd.get_child_count():
				var ch := gd.get_child(gi)
				if ch.has_meta("spin"):
					ch.rotation.y = tt * float(ch.get_meta("spin"))
			if z[1] == "well":
				cloud.scale = Vector3(r, r * 0.6, r)
				cloud.position.y = 0.0
				cm.albedo_color = Color(0.12, 0.05, 0.3, 0.32 * a)
			else:
				cloud.scale = Vector3(r, 0.03, r)
				cloud.position.y = 0.03
				cm.albedo_color = Color(0.35, 0.25, 0.85, 0.28 * a)
		elif z[1] == "eclipse":   # GALLAHAD's shadow wave: a dark red dome spreading for 2 s
			var ek: float = clampf((game.ECLIPSE_SPREAD + game.ECLIPSE_DARK - z[3]) / game.ECLIPSE_SPREAD, 0.0, 1.0)
			cloud.scale = Vector3.ONE * (maxf(r * ek, 0.1) if ek < 1.0 else 0.01)
			cloud.position.y = 0.0
			cm.albedo_color = Color(0.25, 0.0, 0.02, 0.45 * (1.0 - ek))
		elif z[1] == "glitch":   # VEX's glitch wave: a flickering teal / pink dome
			var gk: float = 1.0 - z[3] / 0.8
			cloud.scale = Vector3.ONE * r * gk
			cloud.position.y = 0.0
			var flick: bool = (Time.get_ticks_msec() / 60) % 2 == 0
			cm.albedo_color = Color(0.2, 1.0, 1.0, 0.35 * (1.0 - gk)) if flick else Color(1.0, 0.2, 0.85, 0.35 * (1.0 - gk))
		elif z[1] == "steel":   # BASTION's steel wall: grey plates rising from the ground
			if root.get_meta("deco", "") != "steel":
				if root.get_child_count() > 1:
					root.get_child(1).queue_free()
					root.remove_child(root.get_child(1))
				root.add_child(_steel_wall())
				root.set_meta("deco", "steel")
			var sw: Node3D = root.get_child(1)
			sw.visible = true
			var rise: float = clampf((game.STEEL_TIME - z[3]) / 0.3, 0.05, 1.0) * clampf(z[3] / 0.4, 0.0, 1.0)
			sw.scale = Vector3(1, maxf(rise, 0.02), 1)
			root.rotation.y = -z[5]
			cloud.scale = Vector3(0.01, 0.01, 0.01)
		elif z[1] == "tide":   # KIFF's water wall
			cloud.scale = Vector3(game.TIDE_LEN / 2.0 / TILE, 1.5, game.TIDE_THICK / TILE * 1.4)
			cloud.position.y = 0.75
			root.rotation.y = -z[5]
			var wob := 0.05 * sin(Time.get_ticks_msec() / 200.0)
			cm.albedo_color = Color(0.25, 0.65, 1.0, (0.55 + wob) * a)
		elif z[1] == "roots" or z[1] == "shroom" or z[1] == "spores" or z[1] == "grove" or z[1] == "domain":
			var dk: String = "shroom" if z[1] == "spores" else z[1]
			if root.get_meta("deco", "") != dk:
				if root.get_child_count() > 1:
					root.get_child(1).queue_free()
					root.remove_child(root.get_child(1))
				root.add_child(_nature_deco(dk, r))
				root.set_meta("deco", dk)
			root.get_child(1).visible = true
			if z[1] == "domain":   # golden dome; the eyes slowly turn around it
				cloud.scale = Vector3(r, r * 0.55, r)
				cloud.position.y = 0.0
				cm.albedo_color = Color(1.0, 0.75, 0.3, 0.16 * a)
				root.get_child(1).rotation.y = Time.get_ticks_msec() / 4000.0
			elif z[1] == "spores":   # green-yellow toxic cloud
				var pulse := 1.0 + 0.08 * sin(Time.get_ticks_msec() / 120.0)
				cloud.scale = Vector3(r * pulse, r * 0.6, r * pulse)
				cloud.position.y = 0.5
				cm.albedo_color = Color(0.65, 0.95, 0.2, 0.32)
			elif z[1] == "roots":
				cloud.scale = Vector3(r, 0.03, r)
				cloud.position.y = 0.02
				cm.albedo_color = Color(0.25, 0.4, 0.1, 0.55 * a)
			elif z[1] == "grove":
				cloud.scale = Vector3(1.8, 0.03, 1.8)
				cloud.position.y = 0.02
				cm.albedo_color = Color(0.4, 1.0, 0.4, 0.35 * a)
			else:   # the mushroom waits: faint ring (only Nayar's team sees how close is too close)
				var lu = game._local_unit()
				cloud.scale = Vector3(r, 0.02, r)
				cloud.position.y = 0.02
				cm.albedo_color = Color(0.6, 0.3, 0.7, 0.18 if lu and lu.team == z[2] else 0.0)
		elif z[1] == "sandstorm":   # NEKHBET's sandstorm: a churning sand cloud
			var sw := 1.0 + 0.1 * sin(Time.get_ticks_msec() / 90.0)
			cloud.scale = Vector3(r * sw, r * 0.55, r * sw)
			cloud.position.y = 0.6
			cm.albedo_color = Color(0.82, 0.64, 0.36, 0.7 * a)
		elif z[1] == "sanddust" or z[1] == "sandmound":   # NEKHBET's sand puff / the mound she rises from
			cloud.scale = Vector3(r, r * (0.45 if z[1] == "sandmound" else 0.3), r)
			cloud.position.y = 0.05
			cm.albedo_color = Color(0.76, 0.6, 0.36, 0.85 * a)
		elif z[1] == "smoke":   # THANATOS's gray smoke
			cloud.scale = Vector3(r, r * 0.85, r)
			cloud.position.y = 0.7
			cm.albedo_color = Color(0.62, 0.64, 0.67, 0.93 * a)
		elif z[1] == "pollen":
			cloud.scale = Vector3(r, r * 0.7, r)
			cloud.position.y = 0.4
			cm.albedo_color = Color(1.0, 0.74, 0.86, 0.72 * a)
		else:
			cloud.scale = Vector3(r, 0.06, r)
			cloud.position.y = 0.03
			cm.albedo_color = Color(0.4, 1.0, 0.55, 0.45 * a)



# ---------- NAYAR in 3D: roots, mushroom, ancient tree, animals ----------
func _box3(parent: Node3D, size: Vector3, pos: Vector3, m: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _ball3(parent: Node3D, r: float, pos: Vector3, m: Material, sc := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	mi.material_override = m
	mi.position = pos
	mi.scale = sc
	parent.add_child(mi)
	return mi


func _cyl3(parent: Node3D, r_top: float, r_bot: float, hgt: float, pos: Vector3, m: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = hgt
	cm.radial_segments = 8
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _nglow(c: Color, e := 0.8) -> StandardMaterial3D:
	var m := _mat(c)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	return m


## Extra shapes for Nayar's areas (made once per kind).
## RIO's gravity in 3D: a floating core with spinning rings (the well is big and dark).
func _grav_deco(kind: String, r: float) -> Node3D:
	var d := Node3D.new()
	var well := kind == "well"
	var core := _nglow(Color(0.1, 0.03, 0.25) if well else Color(0.5, 0.45, 1.0), 0.6 if well else 1.4)
	var ring := _nglow(Color(0.6, 0.5, 1.0), 1.6)
	var ring2 := _nglow(Color(0.85, 0.5, 1.0), 1.3)
	var cy := 1.6 if well else 0.5
	_ball3(d, 0.55 if well else 0.16, Vector3(0, cy, 0), core)
	if not well:   # the anchor's metal base on the floor
		_cyl3(d, 0.22, 0.28, 0.12, Vector3(0, 0.06, 0), _mat(Color(0.3, 0.32, 0.38)))
		_cyl3(d, 0.04, 0.04, 0.35, Vector3(0, 0.25, 0), _mat(Color(0.45, 0.47, 0.52)))
	var n := 4 if well else 3
	for i in n:
		var holder := Node3D.new()
		holder.set_meta("spin", (1.6 if i % 2 == 0 else -1.1) * (0.6 if well else 1.0))
		holder.position = Vector3(0, cy, 0)
		d.add_child(holder)
		var tm := TorusMesh.new()
		var rr: float = (0.9 + i * 0.6) if well else (0.3 + i * 0.18)
		tm.inner_radius = rr
		tm.outer_radius = rr + (0.06 if well else 0.03)
		tm.rings = 32
		tm.ring_segments = 6
		var mi := MeshInstance3D.new()
		mi.mesh = tm
		mi.material_override = ring if i % 2 == 0 else ring2
		mi.rotation = Vector3(0.5 - i * 0.35, 0, 0.3 + i * 0.4)
		holder.add_child(mi)
	if well:   # rings on the ground pulling in
		for i in 3:
			var g := TorusMesh.new()
			g.inner_radius = r * (0.4 + i * 0.27)
			g.outer_radius = g.inner_radius + 0.08
			g.rings = 40
			g.ring_segments = 4
			var gm := MeshInstance3D.new()
			gm.mesh = g
			gm.material_override = ring2
			gm.position.y = 0.05
			gm.scale = Vector3(1, 0.2, 1)
			d.add_child(gm)
	return d


func _nature_deco(kind: String, r: float) -> Node3D:
	var d := Node3D.new()
	var wood := _mat(Color(0.36, 0.22, 0.12))
	var leaf := _nglow(Color(0.35, 0.85, 0.25), 0.5)
	if kind == "roots":
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for i in 14:
			var ang := rng.randf() * TAU
			var dist := sqrt(rng.randf()) * r * 0.9
			var hgt := rng.randf_range(0.4, 1.0)
			var lean := Vector3(rng.randf_range(-0.5, 0.5), ang, rng.randf_range(-0.5, 0.5))
			_cyl3(d, 0.02, 0.09, hgt, Vector3(cos(ang) * dist, hgt / 2.0, sin(ang) * dist), wood, lean)
			if i % 3 == 0:
				_ball3(d, 0.07, Vector3(cos(ang) * dist, hgt, sin(ang) * dist), leaf)
	elif kind == "shroom" or kind == "spores":
		var cap := _nglow(Color(0.55, 0.2, 0.65), 0.35)
		_cyl3(d, 0.09, 0.13, 0.42, Vector3(0, 0.21, 0), _mat(Color(0.93, 0.9, 0.8)))
		_ball3(d, 0.32, Vector3(0, 0.44, 0), cap, Vector3(1.0, 0.5, 1.0))
		var dot := _nglow(Color(0.8, 1.0, 0.3), 1.2)
		for i in 6:
			var ang := i * TAU / 6.0
			_ball3(d, 0.045, Vector3(cos(ang) * 0.2, 0.55, sin(ang) * 0.2), dot)
		_ball3(d, 0.05, Vector3(0, 0.6, 0), dot)
	elif kind == "domain":   # ASSOX: a ring of many golden eyes
		for i in 18:
			var ang := i * TAU / 18.0
			var ey := _eye_ball(d, 0.22 if i % 2 == 0 else 0.16)
			ey.position = Vector3(cos(ang) * r * 0.95, 1.0 + 1.2 * float(i % 3) / 2.0, sin(ang) * r * 0.95)
			ey.rotation.y = -ang - PI / 2   # look into the middle
		for i in 6:
			var ang2 := i * TAU / 6.0 + 0.3
			var ey2 := _eye_ball(d, 0.3)
			ey2.position = Vector3(cos(ang2) * r * 0.5, 3.0, sin(ang2) * r * 0.5)
			ey2.rotation.x = 0.9
			ey2.rotation.y = -ang2 - PI / 2
	elif kind == "grove":
		var bark := _mat(Color(0.3, 0.19, 0.1))
		_cyl3(d, 0.35, 0.6, 4.0, Vector3(0, 2.0, 0), bark)
		for i in 5:   # big roots at the foot
			var ang := i * TAU / 5.0
			_cyl3(d, 0.08, 0.2, 1.4, Vector3(cos(ang) * 0.6, 0.2, sin(ang) * 0.6), bark, Vector3(0, -ang, 1.2))
		var crown := _nglow(Color(0.25, 0.75, 0.3), 0.35)
		_ball3(d, 1.7, Vector3(0, 4.6, 0), crown, Vector3(1.2, 0.8, 1.2))
		_ball3(d, 1.2, Vector3(1.1, 4.0, 0.4), crown)
		_ball3(d, 1.2, Vector3(-1.0, 4.1, -0.5), crown)
		_ball3(d, 1.0, Vector3(0.2, 5.4, -0.8), crown)
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(0.5, 1.0, 0.5)
		lamp.light_energy = 1.4
		lamp.omni_range = 6.0
		lamp.position = Vector3(0, 2.5, 0)
		d.add_child(lamp)
	return d



## ASSOX: one floating eye (white ball, gold iris, black pupil, glowing gold ring).
func _eye_ball(parent: Node3D, r: float) -> Node3D:
	var e := Node3D.new()
	parent.add_child(e)
	_ball3(e, r, Vector3.ZERO, _mat(Color(0.97, 0.95, 0.9)))
	_ball3(e, r * 0.55, Vector3(0, 0, r * 0.62), _nglow(Color(1.0, 0.72, 0.2), 0.9), Vector3(1, 1, 0.5))
	_ball3(e, r * 0.26, Vector3(0, 0, r * 0.9), _mat(Color(0.03, 0.02, 0.02)), Vector3(1, 1, 0.4))
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r * 1.25
	tm.outer_radius = r * 1.4
	ring.mesh = tm
	ring.material_override = _nglow(Color(1.0, 0.8, 0.3), 1.2)
	ring.rotation.x = PI / 2
	e.add_child(ring)
	return e


## ASSOX's ocular arena, far away from the map: dark floor with gold lines,
## tall walls covered in golden eyes, four pillars to hide behind.
func _build_arena3d() -> void:
	var half: int = game.ARENA_HALF
	var c3 := _to3(game.arena_spot())
	var ar := Node3D.new()
	ar.position = c3
	world.add_child(ar)
	var img := Image.create(half * 16, half * 16, false, Image.FORMAT_RGB8)
	img.fill(Color(0.1, 0.06, 0.14))
	for y in half * 16:
		for x in half * 16:
			if x % 16 == 0 or y % 16 == 0:
				img.set_pixel(x, y, Color(0.55, 0.4, 0.12))
	var fm := _mat(Color.WHITE)
	fm.albedo_texture = ImageTexture.create_from_image(img)
	fm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(half * 2, half * 2)
	fl.mesh = pm
	fl.material_override = fm
	ar.add_child(fl)
	var wall := _mat(Color(0.16, 0.1, 0.2))
	var gold := _nglow(Color(1.0, 0.75, 0.3), 0.8)
	var n := float(half * 2)
	for side in 4:   # one long wall per side
		var along := Vector3(1, 0, 0) if side < 2 else Vector3(0, 0, 1)
		var off := (half - 0.5) * (1.0 if side % 2 == 0 else -1.0)
		var pos := Vector3(0, 2.0, off) if side < 2 else Vector3(off, 2.0, 0)
		var sz := Vector3(n, 4.0, 1.0) if side < 2 else Vector3(1.0, 4.0, n)
		_box3(ar, sz, pos, wall)
		_box3(ar, sz * Vector3(1, 0, 1) + Vector3(0, 0.12, 0) + (Vector3(0, 0, 0.1) if side < 2 else Vector3(0.1, 0, 0)), pos + Vector3(0, 2.0, 0), gold)
		for k in 5:   # golden eyes watching the fight
			var ey := _eye_ball(ar, 0.4)
			var t := (k - 2) * 3.4
			var inward := -signf(off)
			ey.position = pos + along * t + Vector3(0, 0.8 + 0.6 * (k % 2), 0) + (Vector3(0, 0, inward * 0.55) if side < 2 else Vector3(inward * 0.55, 0, 0))
			ey.rotation.y = (0.0 if inward > 0 else PI) if side < 2 else (PI / 2 if inward > 0 else -PI / 2)
	for px in [-4, 3]:
		for py in [-4, 3]:
			_box3(ar, Vector3(1, 3.0, 1), Vector3(px + 0.5, 1.5, py + 0.5), wall)
			_eye_ball(ar, 0.25).position = Vector3(px + 0.5, 3.3, py + 0.5)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.8, 0.5)
	lamp.light_energy = 2.0
	lamp.omni_range = 18.0
	lamp.position = Vector3(0, 6, 0)
	ar.add_child(lamp)



## NEXUS's rift room: deep blue space, cyan lines, floating light specks. No eyes.
## ASTRAT's Japanese forest: mossy ground, a bamboo and cedar fence, cherry trees,
## a red torii gate, stone lanterns and floating petals, under a misty dusk sky.
func _build_forest3d() -> void:
	var half: int = game.ARENA_HALF
	var ar := Node3D.new()
	ar.position = _to3(game.forest_spot())
	world.add_child(ar)
	var img := Image.create(half * 8, half * 8, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for y in half * 8:
		for x in half * 8:
			var g := rng.randf_range(-0.04, 0.04)
			img.set_pixel(x, y, Color(0.2 + g, 0.36 + g, 0.16 + g))
	for k in 60:   # fallen pink petals on the moss
		img.set_pixel(rng.randi_range(0, half * 8 - 1), rng.randi_range(0, half * 8 - 1), Color(0.95, 0.65, 0.75))
	var fm := _mat(Color.WHITE)
	fm.albedo_texture = ImageTexture.create_from_image(img)
	fm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(half * 2, half * 2)
	fl.mesh = pm
	fl.material_override = fm
	ar.add_child(fl)
	var bamboo := _mat(Color(0.42, 0.55, 0.25))
	var bark := _mat(Color(0.3, 0.2, 0.14))
	var cedar := _mat(Color(0.12, 0.28, 0.16))
	var blossom := _mat(Color(0.98, 0.72, 0.82))
	var red := _mat(Color(0.78, 0.15, 0.1))
	var black := _mat(Color(0.08, 0.07, 0.07))
	var stone := _mat(Color(0.55, 0.55, 0.52))
	var lampg := _nglow(Color(1.0, 0.75, 0.4), 1.3)
	var n := float(half * 2)
	# the edge: a thick wall of bamboo stalks and dark cedars (blocks like the arena wall)
	for side in 4:
		var off := (half - 0.5) * (1.0 if side % 2 == 0 else -1.0)
		var pos := Vector3(0, 2.0, off) if side < 2 else Vector3(off, 2.0, 0)
		var sz := Vector3(n, 4.0, 1.0) if side < 2 else Vector3(1.0, 4.0, n)
		_box3(ar, sz, pos, cedar)
		for k in int(n * 1.5):
			var t := -half + 0.3 + k * (n - 0.6) / (n * 1.5)
			var bp := Vector3(t, 0, off - 0.6 * signf(off)) if side < 2 else Vector3(off - 0.6 * signf(off), 0, t)
			var cy := CylinderMesh.new()
			cy.top_radius = 0.07
			cy.bottom_radius = 0.08
			cy.height = rng.randf_range(4.5, 6.5)
			cy.radial_segments = 6
			var mi := MeshInstance3D.new()
			mi.mesh = cy
			mi.material_override = bamboo
			mi.position = bp + Vector3(0, cy.height / 2.0, 0)
			ar.add_child(mi)
	# the four pillars become cherry trees: a trunk with a big pink crown
	for px in [-4, 3]:
		for py in [-4, 3]:
			var tr := MeshInstance3D.new()
			var tc := CylinderMesh.new()
			tc.top_radius = 0.28
			tc.bottom_radius = 0.42
			tc.height = 3.0
			tr.mesh = tc
			tr.material_override = bark
			tr.position = Vector3(px + 0.5, 1.5, py + 0.5)
			ar.add_child(tr)
			for c in 5:
				var cr := MeshInstance3D.new()
				var cs := SphereMesh.new()
				cs.radius = rng.randf_range(0.9, 1.3)
				cs.height = cs.radius * 1.6
				cr.mesh = cs
				cr.material_override = blossom
				cr.position = Vector3(px + 0.5 + rng.randf_range(-0.8, 0.8), 3.4 + rng.randf_range(-0.2, 0.5), py + 0.5 + rng.randf_range(-0.8, 0.8))
				ar.add_child(cr)
	# a red torii gate in the middle and stone lanterns around it
	for s in [-1, 1]:
		_box3(ar, Vector3(0.3, 3.2, 0.3), Vector3(s * 1.6, 1.6, 0), red)
		_box3(ar, Vector3(0.36, 0.3, 0.36), Vector3(s * 1.6, 0.15, 0), black)
	_box3(ar, Vector3(4.4, 0.25, 0.4), Vector3(0, 3.25, 0), black)
	_box3(ar, Vector3(4.0, 0.25, 0.35), Vector3(0, 3.0, 0), red)
	_box3(ar, Vector3(3.6, 0.18, 0.25), Vector3(0, 2.5, 0), red)
	for lp in [Vector3(-2.6, 0, -2.6), Vector3(2.6, 0, -2.6), Vector3(-2.6, 0, 2.6), Vector3(2.6, 0, 2.6)]:
		_box3(ar, Vector3(0.25, 0.9, 0.25), lp + Vector3(0, 0.45, 0), stone)
		_box3(ar, Vector3(0.5, 0.35, 0.5), lp + Vector3(0, 1.05, 0), lampg)
		_box3(ar, Vector3(0.7, 0.15, 0.7), lp + Vector3(0, 1.3, 0), stone)
	# a misty dusk roof so it feels far away, and petals drifting in the air
	var sky := StandardMaterial3D.new()
	sky.albedo_color = Color(0.55, 0.45, 0.6)
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_box3(ar, Vector3(n, 0.2, n), Vector3(0, 6.6, 0), sky)
	var pet := SphereMesh.new()
	pet.radius = 0.05
	pet.height = 0.04
	pet.radial_segments = 6
	pet.rings = 2
	for k in 50:
		var d := MeshInstance3D.new()
		d.mesh = pet
		d.material_override = blossom
		d.position = Vector3(rng.randf_range(-half + 1.5, half - 1.5), rng.randf_range(0.5, 4.5), rng.randf_range(-half + 1.5, half - 1.5))
		ar.add_child(d)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.8, 0.75)
	lamp.light_energy = 1.6
	lamp.omni_range = 18.0
	lamp.position = Vector3(0, 5, 0)
	ar.add_child(lamp)


func _build_rift3d() -> void:
	var half: int = game.ARENA_HALF
	var ar := Node3D.new()
	ar.position = _to3(game.rift_spot())
	world.add_child(ar)
	var img := Image.create(half * 16, half * 16, false, Image.FORMAT_RGB8)
	img.fill(Color(0.03, 0.05, 0.13))
	for y in half * 16:
		for x in half * 16:
			if x % 16 == 0 or y % 16 == 0:
				img.set_pixel(x, y, Color(0.15, 0.6, 0.95))
			elif (x * 7 + y * 13) % 97 == 0:
				img.set_pixel(x, y, Color(0.8, 0.9, 1.0))   # little stars in the floor
	var fm := _mat(Color.WHITE)
	fm.albedo_texture = ImageTexture.create_from_image(img)
	fm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(half * 2, half * 2)
	fl.mesh = pm
	fl.material_override = fm
	ar.add_child(fl)
	var wall := StandardMaterial3D.new()   # deep blue that stays dark in daylight
	wall.albedo_color = Color(0.04, 0.07, 0.2)
	wall.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var cyan := _nglow(Color(0.3, 0.85, 1.0), 1.0)
	var white := _nglow(Color(0.85, 0.95, 1.0), 1.2)
	var n := float(half * 2)
	for side in 4:
		var off := (half - 0.5) * (1.0 if side % 2 == 0 else -1.0)
		var pos := Vector3(0, 2.0, off) if side < 2 else Vector3(off, 2.0, 0)
		var sz := Vector3(n, 4.0, 1.0) if side < 2 else Vector3(1.0, 4.0, n)
		_box3(ar, sz, pos, wall)
		_box3(ar, sz * Vector3(1, 0, 1) + Vector3(0, 0.1, 0) + (Vector3(0, 0, 0.1) if side < 2 else Vector3(0.1, 0, 0)), pos + Vector3(0, 2.0, 0), cyan)
		_box3(ar, sz * Vector3(1, 0, 1) + Vector3(0, 0.06, 0) + (Vector3(0, 0, 0.1) if side < 2 else Vector3(0.1, 0, 0)), pos + Vector3(0, -0.6, 0), cyan)
	for px in [-4, 3]:
		for py in [-4, 3]:
			_box3(ar, Vector3(1, 3.0, 1), Vector3(px + 0.5, 1.5, py + 0.5), wall)
			_box3(ar, Vector3(1.1, 0.12, 1.1), Vector3(px + 0.5, 3.0, py + 0.5), cyan)
			var cr := MeshInstance3D.new()   # a crystal floating over each pillar
			var pr := PrismMesh.new()
			pr.size = Vector3(0.4, 0.7, 0.4)
			cr.mesh = pr
			cr.material_override = white
			cr.position = Vector3(px + 0.5, 3.6, py + 0.5)
			ar.add_child(cr)
	var sky := StandardMaterial3D.new()   # a dark roof, so it feels like space
	sky.albedo_color = Color(0.02, 0.03, 0.1)
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_box3(ar, Vector3(n, 0.2, n), Vector3(0, 4.2, 0), sky)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var dot := SphereMesh.new()
	dot.radius = 0.05
	dot.height = 0.1
	dot.radial_segments = 6
	dot.rings = 3
	for k in 40:   # light specks floating in the air
		var d := MeshInstance3D.new()
		d.mesh = dot
		d.material_override = white if k % 3 else cyan
		d.position = Vector3(rng.randf_range(-half + 1.5, half - 1.5), rng.randf_range(0.8, 3.8), rng.randf_range(-half + 1.5, half - 1.5))
		ar.add_child(d)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(0.5, 0.8, 1.0)
	lamp.light_energy = 2.0
	lamp.omni_range = 18.0
	lamp.position = Vector3(0, 6, 0)
	ar.add_child(lamp)

var critter_pool := []

func _make_critter(kind: String) -> Node3D:
	var c := Node3D.new()
	var body := Node3D.new()
	body.name = "Body"
	c.add_child(body)
	var eye := _mat(Color(0.05, 0.05, 0.05))
	var glow := _nglow(Color(0.45, 1.0, 0.4), 0.6)
	match kind:
		"foxdecoy":   # ASTRAT's decoy: a glowing see-through kitsune
			var fm = AstratFoxModel.new()
			fm.scale = Vector3.ONE * 0.75
			fm.rotation_degrees.y = 90
			body.add_child(fm)
			fm.animate(0.016, 0.0, false)
			var gm := _nglow(Color(1.0, 0.6, 0.2), 1.2)
			gm.albedo_color = Color(1.0, 0.7, 0.3, 0.55)
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			for mi in fm.find_children("*", "MeshInstance3D", true, false):
				mi.material_override = gm
			_merge_parts(fm)
		"clone", "decoy":   # ANNIE's clone and ghostly decoys: look just like her
			var am = AnnieModel.new()
			am.scale = Vector3.ONE * 0.55
			am.rotation_degrees.y = 90   # the model faces +Z, the game faces +X
			body.add_child(am)
			_lighten(am, 0.0)
			_merge_parts(am)
			am.animate(0.016, 0.0, false)
		"wire":   # MIGU's electric wire: two little posts and a glowing line between them
			var post := _mat(Color(0.18, 0.2, 0.24))
			var zap := _nglow(Color(0.3, 0.85, 1.0), 2.0)
			for k in [-1, 1]:
				var pn := Node3D.new()
				pn.name = "P%d" % (k + 1)
				body.add_child(pn)
				_cyl3(pn, 0.05, 0.08, 0.45, Vector3(0, 0.22, 0), post)
				_ball3(pn, 0.06, Vector3(0, 0.42, 0), zap)
			var beam := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(1.0, 0.025, 0.025)
			beam.mesh = bm
			beam.material_override = zap
			beam.name = "Beam"
			beam.position.y = 0.38
			body.add_child(beam)
		"siphon":
			_eye_ball(body, 0.32).position.y = 1.5
			var lamp := OmniLight3D.new()
			lamp.light_color = Color(1.0, 0.75, 0.3)
			lamp.light_energy = 1.0
			lamp.omni_range = 4.0
			lamp.position.y = 1.5
			body.add_child(lamp)
		"camera":
			var op := _eye_ball(body, 0.15)
			op.name = "Open"
			op.position.y = 1.15
			var cl := _ball3(body, 0.15, Vector3(0, 1.15, 0), _mat(Color(0.35, 0.3, 0.25, 0.6)), Vector3(1, 0.35, 1))   # closed eyelid
			cl.name = "Closed"
		"wolf":
			var fur := _mat(Color(0.45, 0.47, 0.5))
			var light := _mat(Color(0.75, 0.75, 0.75))
			_ball3(body, 0.3, Vector3(0, 0.55, 0), fur, Vector3(0.9, 0.85, 1.7))
			_ball3(body, 0.22, Vector3(0, 0.78, 0.55), fur)
			_box3(body, Vector3(0.14, 0.12, 0.26), Vector3(0, 0.72, 0.78), light)
			_cyl3(body, 0.0, 0.07, 0.2, Vector3(-0.11, 1.0, 0.52), fur)
			_cyl3(body, 0.0, 0.07, 0.2, Vector3(0.11, 1.0, 0.52), fur)
			_ball3(body, 0.03, Vector3(-0.09, 0.83, 0.74), glow)
			_ball3(body, 0.03, Vector3(0.09, 0.83, 0.74), glow)
			for lx in [-0.15, 0.15]:
				for lz in [-0.3, 0.3]:
					_cyl3(body, 0.05, 0.05, 0.45, Vector3(lx, 0.22, lz), fur)
			_cyl3(body, 0.03, 0.08, 0.5, Vector3(0, 0.65, -0.6), fur, Vector3(-0.9, 0, 0))
		"fox":
			var fur := _mat(Color(0.95, 0.5, 0.15))
			var white := _mat(Color(0.97, 0.95, 0.9))
			_ball3(body, 0.22, Vector3(0, 0.38, 0), fur, Vector3(0.85, 0.85, 1.6))
			_ball3(body, 0.16, Vector3(0, 0.55, 0.38), fur)
			_cyl3(body, 0.0, 0.07, 0.2, Vector3(0, 0.52, 0.56), white, Vector3(PI / 2, 0, 0))
			_cyl3(body, 0.0, 0.06, 0.18, Vector3(-0.09, 0.74, 0.36), fur)
			_cyl3(body, 0.0, 0.06, 0.18, Vector3(0.09, 0.74, 0.36), fur)
			_ball3(body, 0.025, Vector3(-0.07, 0.6, 0.52), eye)
			_ball3(body, 0.025, Vector3(0.07, 0.6, 0.52), eye)
			for lx in [-0.1, 0.1]:
				for lz in [-0.2, 0.2]:
					_cyl3(body, 0.035, 0.035, 0.3, Vector3(lx, 0.15, lz), _mat(Color(0.15, 0.1, 0.08)))
			_ball3(body, 0.14, Vector3(0, 0.42, -0.45), fur, Vector3(0.9, 0.9, 2.0))
			_ball3(body, 0.08, Vector3(0, 0.42, -0.72), white)
		"rabbit":
			var fur := _mat(Color(0.96, 0.95, 0.92))
			var pink := _mat(Color(1.0, 0.7, 0.75))
			_ball3(body, 0.18, Vector3(0, 0.22, 0), fur, Vector3(1.0, 0.9, 1.2))
			_ball3(body, 0.13, Vector3(0, 0.38, 0.17), fur)
			_box3(body, Vector3(0.05, 0.3, 0.03), Vector3(-0.05, 0.62, 0.14), fur, Vector3(0, 0, 0.15))
			_box3(body, Vector3(0.05, 0.3, 0.03), Vector3(0.05, 0.62, 0.14), fur, Vector3(0, 0, -0.15))
			_box3(body, Vector3(0.025, 0.22, 0.02), Vector3(-0.05, 0.62, 0.16), pink, Vector3(0, 0, 0.15))
			_box3(body, Vector3(0.025, 0.22, 0.02), Vector3(0.05, 0.62, 0.16), pink, Vector3(0, 0, -0.15))
			_ball3(body, 0.022, Vector3(-0.06, 0.42, 0.28), eye)
			_ball3(body, 0.022, Vector3(0.06, 0.42, 0.28), eye)
			_ball3(body, 0.07, Vector3(0, 0.24, -0.2), fur)
	# a soft green glow ring: Nayar's guardians
	var ring := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.45
	rm.bottom_radius = 0.45
	rm.height = 0.02
	ring.mesh = rm
	var rmat := _nglow(Color(0.4, 1.0, 0.4, 0.35), 0.6)
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = rmat
	ring.position.y = 0.02
	c.add_child(ring)
	c.set_meta("kind", kind)
	return c


func _refresh_critters() -> void:
	var cs: Array = game.critters
	var t := Time.get_ticks_msec() / 1000.0
	for i in maxi(cs.size(), critter_pool.size()):
		if i >= cs.size():
			critter_pool[i].visible = false
			continue
		var c: Array = cs[i]
		if i >= critter_pool.size() or critter_pool[i].get_meta("kind") != c[1]:
			var nc := _make_critter(c[1])
			world.add_child(nc)
			if i < critter_pool.size():
				critter_pool[i].queue_free()
				critter_pool[i] = nc
			else:
				critter_pool.append(nc)
		var n: Node3D = critter_pool[i]
		n.visible = true
		var np := _to3(c[0])
		var last: Vector3 = n.get_meta("last", np)
		var mv := np - last
		if mv.length() > 0.005:
			n.rotation.y = atan2(mv.x, mv.z)
		n.set_meta("last", np)
		n.position = np
		var body: Node3D = n.get_node("Body")
		if c[1] == "wire":
			n.get_child(1).visible = false
			n.rotation.y = -float(c[7])
			var hl: float = float(c[8]) / TILE
			body.get_node("P0").position.x = -hl
			body.get_node("P2").position.x = hl
			var bmi: MeshInstance3D = body.get_node("Beam")
			bmi.scale = Vector3(hl * 2.0, 1.0 + 0.6 * absf(sin(t * 18.0)), 1.0)
			continue
		if c[1] == "foxdecoy":   # faces back the way Astrat came
			n.get_child(1).visible = false
			body.rotation.y = -float(c[7])
			continue
		if c[1] == "clone":   # stands still, looking where Annie looked
			n.get_child(1).visible = false
			body.rotation.y = -float(c[7])
			continue
		if c[1] == "decoy":   # ANNIE's decoys: run when they dart, stand and look around otherwise
			n.get_child(1).visible = false
			n.rotation.y = 0.0
			body.rotation.y = -float(c[7])
			var am: Node3D = body.get_child(0)
			if am.has_method("animate"):
				am.animate(get_process_delta_time(), 10.0 if float(c[8]) > 0 else 0.0, false)
			continue
		if c[1] == "siphon" or c[1] == "camera":   # ASSOX's eyes: float and look around
			n.get_child(1).visible = false   # no ring on the ground
			body.position.y = 0.06 * sin(t * 2.0 + i)
			if c[1] == "siphon":
				body.rotation.y = t * 0.9
			else:
				var lu = game._local_unit()
				var mine: bool = lu != null and lu.team == c[2]
				body.get_node("Open").visible = c[7]
				body.get_node("Closed").visible = not c[7] and mine
				n.visible = (c[7] or mine) and not (c[7] and lu != null and c[4] == game.units.find(lu))   # a closed camera is invisible to enemies; hidden while you look through it
				if c[7] and c[4] >= 0 and c[4] < game.units.size():
					body.rotation.y = -game.units[c[4]].aim_dir.angle() + PI / 2
			continue
		var hop := absf(sin(t * (14.0 if c[1] == "rabbit" else 10.0) + i)) * (0.18 if c[1] == "rabbit" else 0.05)
		body.position.y = hop if mv.length() > 0.005 else 0.0


## Healing potions (made when the match has placed them).
func _build_potions() -> void:
	for p in game.potions:
		var pot := Node3D.new()
		var orb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.32
		sm.height = 0.64
		orb.mesh = sm
		var pmat := _mat(Color(1, 0.25, 0.3))
		pmat.emission_enabled = true
		pmat.emission = Color(1, 0.2, 0.25)
		pmat.emission_energy_multiplier = 1.2
		orb.material_override = pmat
		pot.add_child(orb)
		var beam := MeshInstance3D.new()   # light beam so you can find it from far away
		var cm := CylinderMesh.new()
		cm.top_radius = 0.07
		cm.bottom_radius = 0.07
		cm.height = 4.0
		beam.mesh = cm
		beam.position.y = 2.0
		var bmat := StandardMaterial3D.new()
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.albedo_color = Color(0.4, 1.0, 0.5, 0.45)
		beam.material_override = bmat
		pot.add_child(beam)
		world.add_child(pot)
		potion_nodes.append(pot)


## Characters that have a real 3D model (the others are a plain capsule).
const MODELS := {"dash": KaiModel, "shield": BrunoModel, "heal": MiaModel, "rapid": RexModel, "ghost": ShadeModel, "water": KiffModel, "nature": NayarModel, "eyes": AssoxModel, "wolf": FenirModel, "wolf_form": FenirWolfModel, "ninja": AnnieModel, "steel": BastionModel, "iron": GallahadModel, "scan": VexModel, "chain": ReelModel, "grav": RioModel, "volt": MiguModel, "void": NexusModel, "toxic": HezaModel, "fox": AstratModel, "fox_form": AstratFoxModel, "reaper": ThanatosModel, "angel": AzraelModel, "anubis": NekhbetModel, "reaper_form": ThanatosDeathModel}


## The weapon a soldier holds is the one they really use (gun, knife or sword), so enemies can see it.
func _update_held(d: Dictionary, u, ch: String) -> void:
	if ch == "wolf_form" or ch == "fox_form" or not d.kai.get("arms") or d.kai.arms.size() < 2:
		return
	var gid: String = "sword" if game.swd else u.cur_gun
	var gsk: String = "default" if game.swd else u.cur_skin
	var gbd: String = "" if game.swd else u.cur_buddy
	if gid + "/" + gsk + "/" + gbd == d.held_id and d.held != null and is_instance_valid(d.held):
		return
	if d.held != null and is_instance_valid(d.held):
		d.held.queue_free()
	var w: Node3D = GunModel.make(gid, gsk, gbd)
	# barrel down the forearm, top of the gun facing up (not upside down)
	w.basis = Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0))
	w.position = Vector3(-0.02, -0.32, -0.03)
	d.kai.arms[1][1].add_child(w)
	d.held = w
	d.held_id = gid + "/" + gsk + "/" + gbd
	d.held_scy = str(Guns.SKINS.get(gsk, {}).get("model", "")) in ["scythe", "spear"]
	if d.held_scy:   # the scythe stands upright in the fist (grip in the middle of the shaft), blade on top facing forward
		w.basis = Basis(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, -1)) * Basis.from_euler(SCY_HELD_TILT)
		w.position = Vector3(-0.02, -0.32, -0.03) - w.basis * Vector3(0, 0, -0.22)
	d.held_base = w.transform
	# muzzle flash at the front of their gun
	var lo := 0.0
	for m in w.get_children():
		if m is MeshInstance3D and m.mesh:
			lo = minf(lo, (m.transform * m.mesh.get_aabb()).position.z)
	var fl := MeshInstance3D.new()
	var qm := SphereMesh.new()
	qm.radius = 0.09
	qm.height = 0.18
	qm.radial_segments = 6
	qm.rings = 3
	fl.mesh = qm
	fl.material_override = _glow(Color(1.0, 0.85, 0.4))
	fl.position = Vector3(0, 0.04, lo - 0.05)
	fl.visible = false
	w.add_child(fl)
	d.held_flash = fl


## Other soldiers' weapon animations (everyone sees them): recoil + flash on each shot,
## the reload (gun down to the chest, left hand on it), knife stab / slash, scythe overhead swing.
func _anim_held(d: Dictionary, u, ch: String, dt: float) -> void:
	if ch == "wolf_form" or ch == "fox_form" or d.held == null or not is_instance_valid(d.held):
		return
	var arms: Array = d.kai.arms
	if arms.size() < 2:
		return
	var gid: String = "sword" if game.swd else u.cur_gun
	var melee: bool = gid == "knife" or gid == "sword"
	if u.fire_cd > d.get("last_cd", 0.0) + 0.01 and not melee:
		d.shot = 1.0
	d.last_cd = u.fire_cd
	if u.claw_t > d.get("last_claw", 0.0) + 0.05:
		d.alt = not d.get("alt", false)
		d.swing = SCY_SWING
	d.last_claw = u.claw_t
	d.shot = maxf(d.get("shot", 0.0) - dt * 9.0, 0.0)
	d.swing = maxf(d.get("swing", 0.0) - dt, 0.0)
	var sh: Node3D = arms[1][0]
	var el: Node3D = arms[1][1]
	var w: Node3D = d.held
	w.transform = d.held_base
	var kk: float = d.shot * d.shot
	if kk > 0:   # recoil: the arm kicks up, the gun jumps back
		sh.rotation_degrees.x -= 16.0 * kk
		sh.rotation_degrees.y += 4.0 * kk
		w.position += w.basis.z * 0.12 * kk
	d.held_flash.visible = d.shot > 0.6
	if d.held_flash.visible:
		d.held_flash.scale = Vector3.ONE * randf_range(0.8, 1.4)
	if u.reload_t > 0 and Guns.LIST.has(gid):   # reload: gun comes down to the chest and tilts, left hand on it
		var ph: float = clampf(1.0 - u.reload_t / Guns.reload_time(gid), 0.0, 1.0)
		var r: float = clampf(ph / 0.2, 0.0, 1.0) * clampf((1.0 - ph) / 0.15, 0.0, 1.0)
		var slap: float = sin(clampf((ph - 0.6) / 0.25, 0.0, 1.0) * PI)
		sh.rotation_degrees.x += 38.0 * r
		sh.rotation_degrees.y -= 25.0 * r
		el.rotation_degrees.x -= 15.0 * r
		w.rotate_object_local(Vector3(0, 0, 1), 1.1 * r)
		w.rotate_object_local(Vector3(1, 0, 0), -0.35 * r - 0.25 * slap)
		arms[0][0].rotation_degrees = Vector3(-55.0 * r - 10.0 * slap, 0, 10.0 * r)
		arms[0][1].rotation_degrees.x = -70.0 * r
	if melee and d.get("held_scy", false):   # scythe: held upright by the side (hand low, forearm forward)
		sh.rotation_degrees = Vector3(-22.0, 0, 14)
		el.rotation_degrees.x = -68.0
		arms[0][0].rotation_degrees = Vector3(-28.0, 0, -6)
		arms[0][1].rotation_degrees.x = -40.0
	if melee and d.get("held_scy", false):   # scythe: raise it over the head, slam it down
		var k2: float = 1.0 - d.swing / SCY_SWING if d.swing > 0 else 0.0
		var lift: float = _ease_out(clampf(k2 / 0.28, 0.0, 1.0))
		var down: float = _ease_in(clampf((k2 - 0.28) / 0.22, 0.0, 1.0))
		var back: float = _ease_out(clampf((k2 - 0.62) / 0.38, 0.0, 1.0))
		var hit: float = down * (1.0 - back)
		lift *= 1.0 - down
		sh.rotation_degrees.x += -85.0 * lift + 70.0 * hit
		el.rotation_degrees.x += -20.0 * lift + 10.0 * hit
		arms[0][0].rotation_degrees = Vector3(-160.0 * lift - 40.0 * hit, 0, 12)
	elif melee and u.claw_t > 0:   # knife: stab forward, or slash across
		var k: float = 1.0 - clampf(u.claw_t / 0.25, 0.0, 1.0)
		var sw: float = sin(k * PI)
		if d.get("alt", false):
			sh.rotation_degrees.x -= 15.0 * sw
			el.rotation_degrees.x += 12.0 * (1.0 - sw) - 10.0 * sw
			w.position += -w.basis.z * 0.08 * sw
		else:
			sh.rotation_degrees.y += 60.0 - 120.0 * k
			sh.rotation_degrees.x -= 10.0 * sw


## Swap the plain capsule for the character's model (and back).
func _set_kai(d: Dictionary, u, ch: String) -> void:
	var on := MODELS.has(ch)
	d.body.visible = not on
	d.gun.visible = not on
	d.helmet.visible = not on
	if d.kai:
		d.kai.queue_free()
		d.kai = null
	if on:
		var k: Node3D = MODELS[ch].new()
		k.scale = Vector3.ONE * (0.6 if ch == "wolf_form" else (0.75 if ch == "fox_form" else 0.55))
		k.rotation_degrees.y = 90   # the model faces +Z, the game faces +X
		d.root.add_child(k)
		_lighten(k, 0.0)
		d.held_id = ""
		if ch != "wolf_form" and ch != "fox_form" and k.get("arms") and k.arms.size() > 1:
			for c in k.arms[1][1].get_children():   # hide the gun built into the model: the real weapon goes there
				if c is MeshInstance3D and c.position.y < -0.335:
					c.visible = false
		_merge_parts(k)
		d.kai = k
		if d.ring == null:
			var ring := MeshInstance3D.new()   # team colour under the feet
			var rm := CylinderMesh.new()
			rm.top_radius = 0.34
			rm.bottom_radius = 0.34
			rm.height = 0.02
			ring.mesh = rm
			ring.position.y = 0.012
			ring.material_override = team_mats[u.team]
			d.root.add_child(ring)
			d.ring = ring
	if d.ring:
		d.ring.visible = on


## Lunar New Year street market (3D only; the game itself still uses the 2D walls).
## Inside walls = market stalls or tall buildings, outer walls = high-rise buildings,
## around the map, lantern strings over the streets, and fireworks in the sky.
## Faster drawing: round shapes with fewer sides, and small decorations
## (lanterns, crates, signs) are not drawn when they are far away.
func _lighten(n: Node, far: float) -> void:
	if n is MeshInstance3D and n.mesh:
		var m: Mesh = n.mesh
		if m is SphereMesh:
			m.radial_segments = mini(m.radial_segments, 14)
			m.rings = mini(m.rings, 7)
		elif m is CapsuleMesh:
			m.radial_segments = mini(m.radial_segments, 12)
			m.rings = mini(m.rings, 3)
		elif m is CylinderMesh:
			m.radial_segments = mini(m.radial_segments, 12)
			m.rings = 0
		if far > 0.0 and m.get_aabb().get_longest_axis_size() * n.scale.x < 2.5:
			n.visibility_range_end = far
	for c in n.get_children():
		_lighten(c, far)


## Faster drawing: parts of a model that sit on the same joint and use the same
## material become one mesh (a whole head of hair is drawn at once, not strand by strand).
func _merge_parts(n: Node) -> void:
	var groups := {}
	for c in n.get_children():
		if c is MeshInstance3D and c.get_child_count() == 0 and c.mesh and c.visible and c.material_override:
			if not groups.has(c.material_override):
				groups[c.material_override] = []
			groups[c.material_override].append(c)
		else:
			_merge_parts(c)
	for mat in groups:
		var parts: Array = groups[mat]
		if parts.size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for c in parts:
			for si in c.mesh.get_surface_count():
				st.append_from(c.mesh, si, c.transform)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mat
		n.add_child(mi)
		for c in parts:
			n.remove_child(c)
			c.free()


func _build_festival(walls: Array[Vector2i]) -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 2027
	var gold := _mat(Color(0.95, 0.72, 0.2))
	gold.metallic = 0.6
	gold.roughness = 0.35
	var lamp := _mat(Color(1.0, 0.15, 0.08))
	lamp.emission_enabled = true
	lamp.emission = Color(1.0, 0.25, 0.1)
	lamp.emission_energy_multiplier = 1.6
	var wood := _mat(Color(0.42, 0.22, 0.12))
	var inner: Array[Vector2i] = []
	var outer: Array[Vector2i] = []
	for w in walls:
		if w.x == 0 or w.y == 0 or w.x == cols - 1 or w.y == rows - 1:
			outer.append(w)
		else:
			inner.append(w)

	# Group touching inside walls into blocks. Blocks in the middle of the map are the
	# market (stalls); the other blocks become tall city buildings.
	var market: Array[Vector2i] = []
	var city: Array = []   # [[cells], height]
	var left := {}
	for w in inner:
		left[w] = true
	for w in inner:
		if not left.has(w):
			continue
		var cells: Array[Vector2i] = []
		var todo: Array[Vector2i] = [w]
		left.erase(w)
		while todo.size() > 0:
			var c0: Vector2i = todo.pop_back()
			cells.append(c0)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if left.has(c0 + d):
					left.erase(c0 + d)
					todo.append(c0 + d)
		var mx := 0.0
		for c1 in cells:
			mx += c1.x + 0.5
		mx /= cells.size()
		if absf(mx - cols / 2.0) < 8.0:
			market.append_array(cells)
		else:
			city.append([cells, rng.randf_range(6.0, 12.0)])

	# ---- market stalls (one per wall tile in the middle) ----
	var awn_cols := [Color(0.85, 0.1, 0.08), Color(0.95, 0.7, 0.15), Color(0.9, 0.35, 0.1), Color(0.75, 0.08, 0.2)]
	var goods_cols := [Color(1, 0.55, 0.1), Color(0.95, 0.85, 0.2), Color(0.9, 0.15, 0.15), Color(0.3, 0.7, 0.3), Color(1, 0.4, 0.6)]
	var awnings: Array = []
	var stripes: Array = []
	var poles: Array = []
	var goods: Array = []
	var stall_lamps: Array[Vector3] = []
	var pole_spots := {}
	for w in market:
		var c := Vector3(w.x + 0.5, 0, w.y + 0.5)
		var ac: Color = awn_cols[(w.x * 3 + w.y * 5) % awn_cols.size()]
		# flat awning on poles that stand on the ground
		awnings.append([Transform3D(Basis(), c + Vector3(0, 2.05, 0)), ac])
		stripes.append([Transform3D(Basis(), c + Vector3(0, 2.07, 0)), Color(1, 0.95, 0.85)])
		for dx in [0, 1]:
			for dz in [0, 1]:
				pole_spots[Vector2i(w.x + dx, w.y + dz)] = true   # shared corners get one pole
		# goods on the ground: 4 neat crates, sometimes one more on top
		for dx in [-0.22, 0.22]:
			for dz in [-0.22, 0.22]:
				goods.append([Transform3D(Basis().scaled(Vector3(2, 2, 2)), c + Vector3(dx, 0.16, dz)), goods_cols[rng.randi() % goods_cols.size()]])
		if rng.randf() < 0.5:
			goods.append([Transform3D(Basis().scaled(Vector3(2, 2, 2)), c + Vector3(-0.22, 0.48, -0.22)), goods_cols[rng.randi() % goods_cols.size()]])
		if (w.x * 7 + w.y * 3) % 3 == 0:
			stall_lamps.append(c + Vector3(0.42, 1.72, 0.42))
	for ps in pole_spots:
		poles.append([Transform3D(Basis(), Vector3(ps.x, 1.03, ps.y)), Color(0.3, 0.18, 0.1)])
	_multi(_box(Vector3(1.1, 0.06, 1.1)), awnings, _vc_mat(0.7))
	_multi(_box(Vector3(0.18, 0.065, 1.11)), stripes, _vc_mat(0.7))
	_multi(_cyl(0.035, 2.06), poles, _vc_mat(0.8))
	_multi(_box(Vector3(0.18, 0.16, 0.18)), goods, _vc_mat(0.6))

	# ---- tall buildings on the city blocks inside the map ----
	var city_mat := StandardMaterial3D.new()
	city_mat.albedo_texture = _window_texture(rng)
	city_mat.emission_enabled = true
	city_mat.emission_texture = city_mat.albedo_texture
	city_mat.emission_energy_multiplier = 1.2
	city_mat.uv1_triplanar = true
	city_mat.uv1_world_triplanar = true
	city_mat.uv1_scale = Vector3(0.125, 0.125, 0.125)
	city_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	city_mat.vertex_color_use_as_albedo = true
	var towers: Array = []
	var tops: Array = []
	var neon: Array = []
	for blk in city:
		var h: float = blk[1]
		var tint: Color = [Color(1, 1, 1), Color(0.85, 0.9, 1), Color(1, 0.88, 0.85)][rng.randi() % 3]
		for cc in blk[0]:
			var base := Vector3(cc.x + 0.5, 0, cc.y + 0.5)
			towers.append([Transform3D(Basis().scaled(Vector3(1, h, 1)), base + Vector3(0, h / 2, 0)), tint])
			tops.append([Transform3D(Basis().scaled(Vector3(1.06, 0.3, 1.06)), base + Vector3(0, h + 0.15, 0)), Color(0.12, 0.1, 0.12)])
		# one neon sign per building
		var first: Vector2i = blk[0][0]
		neon.append([Transform3D(Basis().scaled(Vector3(1.12, 0.5, 1.12)), Vector3(first.x + 0.5, rng.randf_range(2.5, 4.5), first.y + 0.5)),
			[Color(1, 0.2, 0.15), Color(1, 0.8, 0.2), Color(1, 0.35, 0.7), Color(0.3, 0.9, 1)][rng.randi() % 4]])
		stall_lamps.append(Vector3(first.x + 0.5, 1.8, first.y + 1.15))
	if towers.size() > 0:
		_multi(_box(Vector3.ONE), towers, city_mat)
		_multi(_box(Vector3.ONE), tops, _vc_mat(0.9))
		var shop_mat := _vc_mat(0.5)
		shop_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_multi(_box(Vector3.ONE), neon, shop_mat)
	# ---- high-rise buildings around the market ----
	var win_mat := StandardMaterial3D.new()
	win_mat.albedo_texture = _window_texture(rng)
	win_mat.emission_enabled = true
	win_mat.emission_texture = win_mat.albedo_texture
	win_mat.emission_energy_multiplier = 1.2
	win_mat.uv1_triplanar = true
	win_mat.uv1_world_triplanar = true
	win_mat.uv1_scale = Vector3(0.125, 0.125, 0.125)
	win_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var tints := [Color(1, 1, 1), Color(0.85, 0.9, 1), Color(1, 0.9, 0.85), Color(0.9, 1, 0.95)]
	var blds: Array = []
	var roofs: Array = []
	var signs: Array = []
	var rects: Array = []   # [center x, center z, size x, size z]
	var x := -6.0
	while x < cols + 6:
		var wd := rng.randf_range(4.0, 7.0)
		rects.append([x + wd / 2, -2.0, wd - 0.3, 6.0])
		rects.append([x + wd / 2, rows + 2.0, wd - 0.3, 6.0])
		x += wd
	var z := 0.5
	while z < rows - 0.5:
		var dp := rng.randf_range(4.0, 6.5)
		dp = minf(dp, rows - 0.5 - z)
		rects.append([-2.0, z + dp / 2, 6.0, dp - 0.3])
		rects.append([cols + 2.0, z + dp / 2, 6.0, dp - 0.3])
		z += dp
	for r in rects:
		var h := rng.randf_range(7.0, 18.0)
		var pos := Vector3(r[0], h / 2, r[1])
		blds.append([Transform3D(Basis().scaled(Vector3(r[2], h, r[3])), pos), tints[rng.randi() % tints.size()]])
		roofs.append([Transform3D(Basis().scaled(Vector3(r[2] + 0.3, 0.4, r[3] + 0.3)), Vector3(r[0], h + 0.2, r[1])), Color(0.12, 0.1, 0.12)])
		# a glowing vertical shop sign on the side that faces the market
		var to_map := Vector3(cols / 2.0 - r[0], 0, rows / 2.0 - r[1])
		var face := Vector3(signf(to_map.x), 0, 0) if absf(r[0] - cols / 2.0) > cols / 2.0 else Vector3(0, 0, signf(to_map.z))
		var half := Vector3(r[2] / 2, 0, r[3] / 2)
		var sp := Vector3(r[0], rng.randf_range(3.5, 6.0), r[1]) + face * (half.dot(face.abs()) + 0.12)
		var sign_col: Color = [Color(1, 0.15, 0.1), Color(1, 0.75, 0.15), Color(1, 0.3, 0.6), Color(0.3, 0.9, 1)][rng.randi() % 4]
		var sb := Basis().scaled(Vector3(0.6, rng.randf_range(2.0, 4.0), 0.2))
		if face.x != 0:
			sb = Basis(Vector3.UP, PI / 2) * sb
		signs.append([Transform3D(sb, sp), sign_col])
		# a few red lanterns hanging from the roof edge
		stall_lamps.append(Vector3(r[0], 2.9, r[1]) + face * (half.dot(face.abs()) + 0.3))
	_multi(_box(Vector3.ONE), blds, win_mat, true)
	_multi(_box(Vector3.ONE), roofs, _vc_mat(0.9))
	var sign_mat := _vc_mat(0.4)
	sign_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED   # glowing neon look
	_multi(_box(Vector3.ONE), signs, sign_mat)

	# ---- lantern strings across the streets ----
	var spots: Array[Vector3] = stall_lamps.duplicate()
	var wires: Array = []
	for sx in [6.5, 13.5, 26.5, 33.5]:
		var n := 12
		var prev := Vector3(sx, 4.2, -0.6)
		for i in range(1, n + 1):
			var t := float(i) / n
			var pz := lerpf(-0.6, rows + 0.6, t)
			var py := 4.2 - sin(t * PI) * 1.0
			var cur := Vector3(sx, py, pz)
			var mid := (prev + cur) / 2
			var ln := prev.distance_to(cur)
			var bas := Basis.looking_at(cur - prev, Vector3.UP).scaled(Vector3(0.02, 0.02, ln))
			wires.append([Transform3D(bas, mid), Color(0.1, 0.08, 0.06)])
			if i < n:
				spots.append(cur + Vector3(0, -0.35, 0))
			prev = cur
	for sz in [5.5, rows - 5.5]:
		var n2 := 16
		var prev2 := Vector3(-0.6, 4.0, sz)
		for i in range(1, n2 + 1):
			var t2 := float(i) / n2
			var cur2 := Vector3(lerpf(-0.6, cols + 0.6, t2), 4.0 - sin(t2 * PI) * 0.8, sz)
			var bas2 := Basis.looking_at(cur2 - prev2, Vector3.UP).scaled(Vector3(0.02, 0.02, prev2.distance_to(cur2)))
			wires.append([Transform3D(bas2, (prev2 + cur2) / 2), Color(0.1, 0.08, 0.06)])
			if i < n2 and i % 2 == 0:
				spots.append(cur2 + Vector3(0, -0.35, 0))
			prev2 = cur2
	_multi(_box(Vector3.ONE), wires, _vc_mat(0.9))
	var parts := [
		[_sphere(0.2, 0.26), lamp, Vector3.ZERO],
		[_cyl(0.11, 0.05), gold, Vector3(0, 0.25, 0)],
		[_cyl(0.11, 0.05), gold, Vector3(0, -0.25, 0)],
		[_cyl(0.012, 0.25), gold, Vector3(0, 0.4, 0)],
		[_cyl(0.025, 0.18), gold, Vector3(0, -0.36, 0)],
	]
	for pr in parts:
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = pr[0]
		m.instance_count = spots.size()
		for i in spots.size():
			m.set_instance_transform(i, Transform3D(Basis(), spots[i] + pr[2]))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = m
		mi.material_override = pr[1]
		world.add_child(mi)

	# ---- fireworks over the market ----
	var colors := [Color(1, 0.3, 0.2), Color(1, 0.85, 0.3), Color(0.4, 1, 0.5), Color(1, 0.5, 0.9), Color(0.5, 0.8, 1)]
	var places := [Vector3(5, 16, 4), Vector3(15, 19, 18), Vector3(25, 17, 3), Vector3(35, 18, 17),
		Vector3(-6, 22, 11), Vector3(cols + 6, 21, 11), Vector3(20, 22, -8), Vector3(20, 20, rows + 8)]
	for i in places.size():
		var fw := CPUParticles3D.new()
		fw.amount = 80
		fw.lifetime = 2.0
		fw.explosiveness = 1.0
		fw.preprocess = 0.35 * i
		fw.direction = Vector3.UP
		fw.spread = 180.0
		fw.initial_velocity_min = 4.0
		fw.initial_velocity_max = 5.0
		fw.gravity = Vector3(0, -1.5, 0)
		fw.damping_min = 1.0
		fw.damping_max = 1.5
		var dm := SphereMesh.new()
		dm.radius = 0.1
		dm.height = 0.2
		dm.radial_segments = 6
		dm.rings = 3
		var fm := StandardMaterial3D.new()
		fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fm.albedo_color = colors[i % colors.size()]
		fm.disable_fog = true
		dm.material = fm
		fw.mesh = dm
		var ramp := Curve.new()
		ramp.add_point(Vector2(0, 1))
		ramp.add_point(Vector2(1, 0))
		fw.scale_amount_curve = ramp
		fw.position = places[i]
		world.add_child(fw)


# ---------- JUNGLE map ----------
# A cave at each end (rock walls, a roof, 3 ways in) holds the team flag.
# Trees, bushes and mossy rocks everywhere else; thick jungle all around the edge.

func _in_cave(c: Vector2i) -> bool:
	var cols: int = game.mcols
	return c.y >= 10 and c.y <= 25 and (c.x <= 10 or c.x >= cols - 11)


func _jungle_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for y in rows * 8:
		for x in cols * 8:
			var c := Vector2i(x / 8, y / 8)
			var col: Color
			if _in_cave(c):
				col = Color(0.3, 0.27, 0.24).darkened(rng.randf() * 0.15)   # cave stone
			elif c.y == 17 or c.y == 18 or c.y == 1 or c.y == 2 or c.y == rows - 2 or c.y == rows - 3:
				col = Color(0.48, 0.36, 0.22).darkened(rng.randf() * 0.12)   # dirt paths
			else:
				col = Color(0.24, 0.45, 0.18).darkened(rng.randf() * 0.2)   # grass
				if rng.randf() < 0.04:
					col = Color(0.35, 0.58, 0.22)
			img.set_pixel(x, y, col)


func _build_jungle(walls: Array[Vector2i]) -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var set := {}
	for w in walls:
		set[w] = true
	var rock_items := []     # cave walls
	var hedge_items := []    # jungle wall around the edge
	var bush_items := []
	var trunk_items := []
	var leaf_items := []
	var stone_items := []    # mossy rocks in the field
	var moss_items := []
	var seen := {}
	for w in walls:
		var p := Vector3(w.x + 0.5, 0, w.y + 0.5)
		if w.x == 0 or w.y == 0 or w.x == cols - 1 or w.y == rows - 1:
			hedge_items.append([Transform3D(Basis().scaled(Vector3(1.05, 3.2, 1.05)), p + Vector3(0, 1.6, 0)), Color(0.12, 0.3, 0.1).lightened(rng.randf() * 0.15)])
			bush_items.append([Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.9, 1.3)), p + Vector3(0, 3.2, 0)), Color(0.15, 0.38, 0.12).lightened(rng.randf() * 0.2)])
			continue
		if _in_cave(w):
			rock_items.append([Transform3D(Basis().scaled(Vector3(1.02, 3.0, 1.02)), p + Vector3(0, 1.5, 0)), Color(0.36, 0.33, 0.3).darkened(rng.randf() * 0.25)])
			continue
		if seen.has(w):
			continue
		# a group of touching blocks = one tree (1 tile), a rock (2-3 tiles) or a big tree (4+)
		var cells := [w]
		var todo := [w]
		seen[w] = true
		while not todo.is_empty():
			var c: Vector2i = todo.pop_back()
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = c + d
				if set.has(n) and not seen.has(n) and not _in_cave(n) and n.x > 0 and n.y > 0 and n.x < cols - 1 and n.y < rows - 1:
					seen[n] = true
					cells.append(n)
					todo.append(n)
		var mid := Vector3.ZERO
		for c in cells:
			mid += Vector3(c.x + 0.5, 0, c.y + 0.5)
		mid /= cells.size()
		if cells.size() == 2 or cells.size() == 3:
			for c in cells:   # mossy rock
				var rp := Vector3(c.x + 0.5, 0, c.y + 0.5)
				var rh := rng.randf_range(1.0, 1.6)
				stone_items.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.05, rh, 1.05)), rp + Vector3(0, rh / 2, 0)), Color(0.42, 0.4, 0.36).darkened(rng.randf() * 0.2)])
				moss_items.append([Transform3D(Basis().scaled(Vector3(0.9, 0.35, 0.9)), rp + Vector3(0, rh, 0)), Color(0.25, 0.5, 0.18)])
			continue
		# tree: trunk on each block, a leafy crown above
		var big := cells.size() >= 4
		for c in cells:
			var tp := Vector3(c.x + 0.5, 0, c.y + 0.5)
			var th := rng.randf_range(3.5, 5.0) * (1.3 if big else 1.0)
			trunk_items.append([Transform3D(Basis().scaled(Vector3(1, th, 1)), tp + Vector3(0, th / 2, 0)), Color(0.36, 0.24, 0.13).darkened(rng.randf() * 0.2)])
			bush_items.append([Transform3D(Basis().scaled(Vector3.ONE * 0.8), tp + Vector3(0, 0.35, 0)), Color(0.18, 0.42, 0.14)])
		var crown_h := 4.6 if big else 3.8
		var n_leaf := 6 if big else 3
		for i in n_leaf:
			var off := Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.3, 0.6), rng.randf_range(-0.8, 0.8)) * (1.5 if big else 1.0)
			var sc := rng.randf_range(1.3, 1.9) * (1.4 if big else 1.0)
			leaf_items.append([Transform3D(Basis().scaled(Vector3(sc, sc * 0.75, sc)), mid + Vector3(0, crown_h, 0) + off), Color(0.16, 0.45, 0.14).lightened(rng.randf() * 0.18)])
	# tall trees outside the map, so the jungle goes on
	for i in 160:
		var side := i % 4
		var tp: Vector3
		if side == 0:
			tp = Vector3(rng.randf_range(-6, cols + 6), 0, rng.randf_range(-7, -1))
		elif side == 1:
			tp = Vector3(rng.randf_range(-6, cols + 6), 0, rng.randf_range(rows + 1, rows + 7))
		elif side == 2:
			tp = Vector3(rng.randf_range(-7, -1), 0, rng.randf_range(0, rows))
		else:
			tp = Vector3(rng.randf_range(cols + 1, cols + 7), 0, rng.randf_range(0, rows))
		var th := rng.randf_range(6.0, 10.0)
		trunk_items.append([Transform3D(Basis().scaled(Vector3(1.6, th, 1.6)), tp + Vector3(0, th / 2, 0)), Color(0.3, 0.2, 0.11)])
		var sc := rng.randf_range(2.5, 3.6)
		leaf_items.append([Transform3D(Basis().scaled(Vector3(sc, sc * 0.7, sc)), tp + Vector3(0, th, 0)), Color(0.12, 0.36, 0.12).lightened(rng.randf() * 0.15)])
	# ---- the two caves: rock walls, a roof, a torch inside ----
	var roof_items := []
	var spike_items := []
	for tm in 2:
		var x0 := 0.0 if tm == 0 else cols - 11.0
		roof_items.append([Transform3D(Basis().scaled(Vector3(11.4, 0.8, 16.4)), Vector3(x0 + 5.5, 3.4, 18.0)), Color(0.28, 0.25, 0.22)])
		roof_items.append([Transform3D(Basis().scaled(Vector3(9.0, 1.2, 13.0)), Vector3(x0 + 5.5, 4.2, 18.0)), Color(0.32, 0.3, 0.26)])
		moss_items.append([Transform3D(Basis().scaled(Vector3(10.0, 0.3, 14.5)), Vector3(x0 + 5.5, 4.9, 18.0)), Color(0.22, 0.45, 0.16)])
		for i in 14:   # stalactites hanging from the roof
			var sp := Vector3(x0 + rng.randf_range(1.5, 9.5), 2.8, rng.randf_range(11.5, 24.5))
			spike_items.append([Transform3D(Basis().scaled(Vector3(0.25, rng.randf_range(0.4, 0.8), 0.25)), sp), Color(0.35, 0.32, 0.28)])
		var torch_x := 1.6 if tm == 0 else cols - 1.6
		for tz in [12.0, 24.0]:
			var fl := MeshInstance3D.new()
			fl.mesh = _sphere(0.16, 0.22)
			fl.material_override = _glow(Color(1.0, 0.6, 0.2))
			fl.position = Vector3(torch_x, 1.9, tz)
			world.add_child(fl)
			var st := MeshInstance3D.new()
			st.mesh = _cyl(0.05, 0.6)
			st.material_override = _mat(Color(0.3, 0.2, 0.1))
			st.position = Vector3(torch_x, 1.55, tz)
			world.add_child(st)
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.7, 0.4)
		light.light_energy = 1.6
		light.omni_range = 9.0
		light.position = Vector3(x0 + 5.5, 2.3, 18.0)
		world.add_child(light)
	var rock_m := _vc_mat(0.95)
	_multi(_box(Vector3.ONE), rock_items, rock_m)
	_multi(_box(Vector3.ONE), roof_items, rock_m)
	_multi(_box(Vector3.ONE), hedge_items, _vc_mat(1.0))
	_multi(_sphere(0.7, 0.7), bush_items, _vc_mat(1.0))
	_multi(_cyl(0.22, 1.0), trunk_items, _vc_mat(1.0))
	_multi(_sphere(1.0, 1.0), leaf_items, _vc_mat(1.0))
	var stone_mesh := _sphere(0.62, 0.5)
	_multi(stone_mesh, stone_items, _vc_mat(0.95))
	_multi(_sphere(0.6, 0.6), moss_items, _vc_mat(1.0))
	var spike := CylinderMesh.new()
	spike.top_radius = 1.0
	spike.bottom_radius = 0.0
	spike.height = 1.0
	spike.radial_segments = 6
	_multi(spike, spike_items, rock_m)


## Material whose colour comes from each MultiMesh instance.
func _vc_mat(rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = rough
	return m


## Adds many copies of one mesh. items = [[Transform3D, Color], ...]
func _multi(mesh: Mesh, items: Array, mat: Material, tint := false) -> void:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.mesh = mesh
	m.instance_count = items.size()
	for i in items.size():
		m.set_instance_transform(i, items[i][0])
		m.set_instance_color(i, items[i][1])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = m
	mi.material_override = mat
	if tint:
		(mat as StandardMaterial3D).vertex_color_use_as_albedo = true
	world.add_child(mi)


func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


## Building wall texture: dark facade with rows of windows, some lit warm.
func _window_texture(rng: RandomNumberGenerator) -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	img.fill(Color(0.16, 0.13, 0.16))
	for wy in 8:
		for wx in 8:
			var lit := rng.randf() < 0.55
			var col := Color(1.0, 0.8, 0.45) if lit else Color(0.08, 0.1, 0.16)
			if lit and rng.randf() < 0.2:
				col = Color(1.0, 0.45, 0.3)
			for py in range(wy * 8 + 2, wy * 8 + 6):
				for px in range(wx * 8 + 2, wx * 8 + 6):
					img.set_pixel(px, py, col)
	return ImageTexture.create_from_image(img)


func _sphere(r: float, h: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = h * 2
	m.radial_segments = 12
	m.rings = 6
	return m


func _cyl(r: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	m.radial_segments = 10
	return m


# ---------- UNDERGROUND STATION and INDUSTRIAL PORT (person's ask) ----------
# The map rows use letters for the walls (main.deco), so each block gets its own look.

func _deco(x: int, y: int) -> String:
	if y < 0 or x < 0 or y >= game.deco.size() or x >= game.deco[y].length():
		return "~" if game.cars_on() else ""   # past the edge (CABLE CAR ISLANDS: the sea)
	return game.deco[y][x]


## Groups touching blocks with the same letter: [[letter, Rect2i], ...]
# ---------- ROMAN ARENA (ONE BY ONE, 1 vs 1) ----------
# The sand is a rounded oval (same shape as in arena.py); stone seats with a crowd rise around it.
const ROMAN_A := 23.0
const ROMAN_B := 14.0


## A point on the oval edge, pushed d tiles outward.
func _roman_edge(t: float, d: float) -> Vector3:
	var c := cos(t)
	var sn := sin(t)
	var x := (ROMAN_A + d) * signf(c) * pow(absf(c), 0.5)
	var z := (ROMAN_B + d) * signf(sn) * pow(absf(sn), 0.5)
	return Vector3(game.mcols / 2.0 + x, 0, game.mrows / 2.0 + z)


func _roman_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for y in rows * 8:
		for x in cols * 8:
			var dx := (x / 8.0 - cols / 2.0) / ROMAN_A
			var dz := (y / 8.0 - rows / 2.0) / ROMAN_B
			var e := dx * dx * dx * dx + dz * dz * dz * dz
			var col := Color(0.86, 0.74, 0.52).darkened(rng.randf() * 0.1)   # raked sand
			if (y + int(sin(x * 0.15) * 2.0)) % 6 == 0:
				col = col.darkened(0.06)
			var r := Vector2(x / 8.0 - cols / 2.0, (y / 8.0 - rows / 2.0) * 1.4).length()
			if absf(r - 5.0) < 0.18 or absf(r - 5.6) < 0.1:
				col = Color(0.62, 0.42, 0.3)   # the ring in the middle
			if e > 0.82:
				col = col.darkened(0.12)   # darker sand along the wall
			if rng.randf() < 0.004:
				col = Color(0.55, 0.45, 0.35)   # pebbles
			img.set_pixel(x, y, col)


func _build_roman() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var solid := []
	var round := []
	var people := []
	var heads := []
	var glow := []
	var marble := Color(0.9, 0.88, 0.82)
	var stone := Color(0.78, 0.68, 0.52)
	var bronze := Color(0.62, 0.42, 0.2)
	var cloth := [Color(0.75, 0.15, 0.12), Color(0.9, 0.85, 0.75), Color(0.35, 0.3, 0.6), Color(0.2, 0.45, 0.3), Color(0.85, 0.6, 0.2), Color(0.55, 0.35, 0.25)]
	var skin := [Color(0.95, 0.78, 0.62), Color(0.8, 0.6, 0.45), Color(0.6, 0.42, 0.3), Color(0.98, 0.85, 0.72)]
	# podium wall, rows of seats with people, and the tall outer wall with arches
	var n := 180
	for i in n:
		var t0 := TAU * i / n
		var t1 := TAU * (i + 1) / n
		for k in 10:
			var d := 0.5 if k == 0 else 1.0 + (k - 1) * 0.95 + 0.48
			var h := 2.6 if k == 0 else 2.6 + k * 0.7
			if k == 9:
				h = 12.0   # outer wall
			var a := _roman_edge(t0, d)
			var b := _roman_edge(t1, d)
			var mid := (a + b) / 2.0
			var along := b - a
			var ang := atan2(along.z, along.x)
			var bas := Basis(Vector3.UP, -ang)
			var c: Color = marble if k == 0 else (stone if k % 2 == 1 else stone.darkened(0.08))
			if k == 9:
				c = Color(0.82, 0.7, 0.52)
			solid.append([Transform3D(bas * Basis.from_scale(Vector3(along.length() + 0.08, h, 1.0 if k > 0 else 1.0)), mid + Vector3(0, h / 2.0, 0)), c])
			if k == 0:   # red painted band on top of the podium
				solid.append([Transform3D(bas * Basis.from_scale(Vector3(along.length() + 0.08, 0.3, 1.04)), mid + Vector3(0, 2.3, 0)), Color(0.65, 0.12, 0.1)])
			elif k < 9 and rng.randf() < 0.55:   # someone watching
				var pc: Color = cloth[rng.randi() % cloth.size()]
				var out := (mid - Vector3(cols / 2.0, 0, rows / 2.0)).normalized()
				var pp := mid + out * 0.15 + bas.x * rng.randf_range(-0.2, 0.2)
				people.append([Transform3D(Basis.from_scale(Vector3(0.42, 0.75, 0.32)), pp + Vector3(0, h + 0.37, 0)), pc])
				heads.append([Transform3D(Basis.from_scale(Vector3(0.26, 0.28, 0.26)), pp + Vector3(0, h + 0.9, 0)), skin[rng.randi() % skin.size()]])
			elif k == 9:
				# dark arches on the inside of the outer wall, two floors
				if i % 2 == 0:
					var inward := (Vector3(cols / 2.0, 0, rows / 2.0) - mid).normalized()
					for ay in [9.0, 10.9]:
						solid.append([Transform3D(bas * Basis.from_scale(Vector3(0.7, 1.3, 0.06)), mid + inward * 0.51 + Vector3(0, ay, 0)), Color(0.25, 0.2, 0.16)])
				if i % 9 == 0:   # tall poles with red flags on top
					round.append([Transform3D(Basis.from_scale(Vector3(0.12, 3.0, 0.12)), mid + Vector3(0, 13.5, 0)), Color(0.45, 0.32, 0.2)])
					glow.append([Transform3D(bas * Basis.from_scale(Vector3(0.9, 0.55, 0.04)), mid + Vector3(0.45, 14.6, 0)), Color(0.85, 0.15, 0.1)])
	# the emperor's box: red canopy and columns in the middle of the top side
	var eb := _roman_edge(-PI / 2.0, 3.0)
	solid.append([Transform3D(Basis.from_scale(Vector3(6.0, 0.4, 3.0)), eb + Vector3(0, 5.4, -0.5)), marble])
	for cx in [-2.6, -0.9, 0.9, 2.6]:
		round.append([Transform3D(Basis.from_scale(Vector3(0.35, 2.6, 0.35)), eb + Vector3(cx, 6.9, 0.6)), marble])
	solid.append([Transform3D(Basis.from_scale(Vector3(6.6, 0.25, 3.4)), eb + Vector3(0, 8.3, -0.4)), Color(0.7, 0.12, 0.1)])
	solid.append([Transform3D(Basis.from_scale(Vector3(6.6, 0.6, 0.05)), eb + Vector3(0, 7.9, 1.3)), Color(0.85, 0.65, 0.2)])
	# team gates behind each flag: a big dark arch with team banners
	for tm in 2:
		var g := _roman_edge(PI if tm == 0 else 0.0, 0.5)
		var sx := 1.0 if tm == 0 else -1.0
		solid.append([Transform3D(Basis.from_scale(Vector3(0.08, 2.0, 2.4)), g + Vector3(sx * 0.53, 1.0, 0)), Color(0.12, 0.1, 0.08)])
		solid.append([Transform3D(Basis.from_scale(Vector3(0.3, 0.5, 3.2)), g + Vector3(sx * 0.55, 2.25, 0)), marble])
		for bz in [-2.6, 2.6]:
			glow.append([Transform3D(Basis.from_scale(Vector3(0.05, 2.0, 1.0)), g + Vector3(sx * 0.53, 1.45, bz)), Color(game.TEAM_COLORS[tm]).darkened(0.15)])
			glow.append([Transform3D(Basis.from_scale(Vector3(0.06, 0.25, 0.4)), g + Vector3(sx * 0.54, 1.45, bz)), Color(0.95, 0.8, 0.3)])
	# things on the sand
	var fires := []
	for gr in _deco_groups("LPBZTR"):
		var ch: String = gr[0]
		var r: Rect2i = gr[1]
		var p := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
		match ch:
			"L":   # low marble wall with a cap
				solid.append(_rect_item(r, 1.1, marble.darkened(0.05), 0.0, 0.1))
				solid.append(_rect_item(r, 0.14, marble, 1.1, -0.06))
			"P":   # tall column
				solid.append([Transform3D(Basis.from_scale(Vector3(1.0, 0.4, 1.0)), p + Vector3(0, 0.2, 0)), marble.darkened(0.05)])
				round.append([Transform3D(Basis.from_scale(Vector3(0.72, 5.0, 0.72)), p + Vector3(0, 2.9, 0)), marble])
				for f in 6:   # flutes
					var fa := f * TAU / 6.0
					round.append([Transform3D(Basis.from_scale(Vector3(0.1, 4.9, 0.1)), p + Vector3(cos(fa) * 0.36, 2.9, sin(fa) * 0.36)), marble.darkened(0.08)])
				solid.append([Transform3D(Basis.from_scale(Vector3(1.05, 0.35, 1.05)), p + Vector3(0, 5.55, 0)), marble.darkened(0.03)])
			"B":   # broken column, with the top piece lying on the sand
				solid.append([Transform3D(Basis.from_scale(Vector3(0.95, 0.35, 0.95)), p + Vector3(0, 0.17, 0)), marble.darkened(0.08)])
				var hb := rng.randf_range(1.3, 2.1)
				round.append([Transform3D(Basis.from_scale(Vector3(0.7, hb, 0.7)), p + Vector3(0, hb / 2.0 + 0.3, 0)), marble.darkened(0.04)])
				var lie := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.FORWARD, PI / 2.0) * Basis.from_scale(Vector3(0.6, 1.6, 0.6))
				round.append([Transform3D(lie, p + Vector3(0.0, 0.3, 0.0) + Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9)).limit_length(0.8)), marble.darkened(0.1)])
			"Z":   # statue of a fighter with spear and shield on a pedestal
				var mar := Color(0.93, 0.92, 0.88)
				solid.append([Transform3D(Basis.from_scale(Vector3(1.9, 1.3, 1.9)), p + Vector3(0, 0.65, 0)), Color(0.7, 0.62, 0.5)])
				solid.append([Transform3D(Basis.from_scale(Vector3(2.0, 0.15, 2.0)), p + Vector3(0, 1.35, 0)), marble])
				var face := -1.0 if p.z < rows / 2.0 else 1.0   # looks at the middle
				var top := p + Vector3(0, 1.42, 0)
				for lx in [-0.22, 0.22]:
					round.append([Transform3D(Basis.from_scale(Vector3(0.28, 1.4, 0.28)), top + Vector3(lx, 0.7, 0)), mar])
				solid.append([Transform3D(Basis.from_scale(Vector3(0.8, 0.55, 0.5)), top + Vector3(0, 1.55, 0)), mar])   # skirt
				solid.append([Transform3D(Basis.from_scale(Vector3(0.85, 1.0, 0.5)), top + Vector3(0, 2.25, 0)), mar])   # chest
				heads.append([Transform3D(Basis.from_scale(Vector3(0.48, 0.55, 0.48)), top + Vector3(0, 3.05, 0)), mar])
				solid.append([Transform3D(Basis.from_scale(Vector3(0.12, 0.45, 0.55)), top + Vector3(0, 3.45, 0)), Color(0.75, 0.2, 0.15)])   # helmet crest
				round.append([Transform3D(Basis(Vector3.RIGHT, 0.3 * face) * Basis.from_scale(Vector3(0.18, 1.0, 0.18)), top + Vector3(0.55, 2.3, 0.15 * face)), mar])   # arm
				round.append([Transform3D(Basis.from_scale(Vector3(0.08, 4.2, 0.08)), top + Vector3(0.6, 2.4, 0.3 * face)), bronze])   # spear
				solid.append([Transform3D(Basis.from_scale(Vector3(0.12, 0.4, 0.12)), top + Vector3(0.6, 4.6, 0.3 * face)), bronze])
				round.append([Transform3D(Basis(Vector3.FORWARD, PI / 2.0) * Basis.from_scale(Vector3(1.0, 0.1, 1.0)), top + Vector3(-0.55, 2.1, 0.05 * face)), bronze])   # shield
			"T":   # bronze fire bowl on three legs
				for f in 3:
					var fa := f * TAU / 3.0
					round.append([Transform3D(Basis(Vector3(cos(fa + PI / 2), 0, sin(fa + PI / 2)), 0.25) * Basis.from_scale(Vector3(0.08, 1.4, 0.08)), p + Vector3(cos(fa) * 0.22, 0.68, sin(fa) * 0.22)), bronze.darkened(0.2)])
				round.append([Transform3D(Basis.from_scale(Vector3(0.95, 0.35, 0.95)), p + Vector3(0, 1.45, 0)), bronze])
				glow.append([Transform3D(Basis.from_scale(Vector3(0.6, 0.18, 0.6)), p + Vector3(0, 1.66, 0)), Color(1.0, 0.55, 0.15)])
				fires.append(p + Vector3(0, 1.7, 0))
			"R":   # weapon rack: swords and round shields
				solid.append([Transform3D(Basis.from_scale(Vector3(0.9, 0.1, 0.3)), p + Vector3(0, 1.2, 0)), Color(0.45, 0.3, 0.18)])
				for sx in [-0.42, 0.42]:
					solid.append([Transform3D(Basis.from_scale(Vector3(0.1, 1.3, 0.3)), p + Vector3(sx, 0.65, 0)), Color(0.4, 0.27, 0.16)])
				for k in 3:
					solid.append([Transform3D(Basis.from_scale(Vector3(0.06, 1.0, 0.03)), p + Vector3(-0.25 + k * 0.25, 0.75, 0.18)), Color(0.75, 0.75, 0.78)])
				round.append([Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(0.7, 0.06, 0.7)), p + Vector3(0, 0.45, -0.2)), Color(0.7, 0.15, 0.12)])
				round.append([Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(0.2, 0.08, 0.2)), p + Vector3(0, 0.45, -0.24)), Color(0.85, 0.7, 0.3)])
	for f in fires:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.65, 0.3)
		lamp.light_energy = 1.4
		lamp.omni_range = 6.0
		lamp.position = f + Vector3(0, 0.6, 0)
		world.add_child(lamp)
		var fl := CPUParticles3D.new()
		fl.amount = 12
		fl.lifetime = 0.7
		fl.position = f
		fl.direction = Vector3.UP
		fl.spread = 12.0
		fl.initial_velocity_min = 0.8
		fl.initial_velocity_max = 1.6
		fl.scale_amount_min = 0.4
		fl.scale_amount_max = 0.8
		var fm := _box(Vector3(0.08, 0.08, 0.08))
		fm.material = _glow(Color(1.0, 0.5, 0.1))
		fl.mesh = fm
		world.add_child(fl)
	# hills and cypress trees far outside
	for i in 8:
		var hill := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 40.0
		hm.height = 30.0
		hill.mesh = hm
		hill.material_override = _mat(Color(0.55, 0.6, 0.4).lerp(Color(0.7, 0.68, 0.5), i / 8.0))
		var ang := i * TAU / 8.0
		hill.position = Vector3(cols / 2.0 + cos(ang) * 110.0, -6.0, rows / 2.0 + sin(ang) * 90.0)
		world.add_child(hill)
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.85))
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.5
	cyl.bottom_radius = 0.5
	cyl.height = 1.0
	cyl.radial_segments = 12
	_multi(cyl, round, _vc_mat(0.6))
	_multi(_box(Vector3.ONE), people, _vc_mat(0.9))
	_multi(_sphere(0.5, 0.5), heads, _vc_mat(0.8))
	var gm := _glow(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.emission_enabled = false
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)


func _deco_groups(letters: String) -> Array:
	var out := []
	var seen := {}
	var cols: int = game.mcols
	var rows: int = game.mrows
	for y in rows:
		for x in cols:
			var ch := _deco(x, y)
			if not letters.contains(ch) or seen.has(Vector2i(x, y)):
				continue
			var r := Rect2i(x, y, 1, 1)
			var todo := [Vector2i(x, y)]
			var cells := [Vector2i(x, y)]
			seen[Vector2i(x, y)] = true
			while not todo.is_empty():
				var c: Vector2i = todo.pop_back()
				r = r.expand(c).expand(c + Vector2i.ONE)
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var n: Vector2i = c + d
					if n.x >= 0 and n.y >= 0 and n.x < cols and n.y < rows and not seen.has(n) and _deco(n.x, n.y) == ch:
						seen[n] = true
						todo.append(n)
						cells.append(n)
			if cells.size() == r.get_area():
				out.append([ch, r])
				continue
			# not a plain rectangle (an L-shaped wall): cut it into rectangles
			for rr in _cut_rects(cells):
				out.append([ch, rr])
	return out


## Cuts a set of tiles into rectangles: rows of tiles, then rows with the same span joined.
func _cut_rects(cells: Array) -> Array[Rect2i]:
	var set := {}
	for c in cells:
		set[c] = true
	var runs: Array[Rect2i] = []
	cells.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	for c in cells:
		if set.has(c - Vector2i(1, 0)):
			continue   # not the start of a run
		var w := 1
		while set.has(c + Vector2i(w, 0)):
			w += 1
		runs.append(Rect2i(c.x, c.y, w, 1))
	var out: Array[Rect2i] = []
	for r in runs:
		var joined := false
		for i in out.size():
			var o := out[i]
			if o.position.x == r.position.x and o.size.x == r.size.x and o.end.y == r.position.y:
				out[i] = Rect2i(o.position, Vector2i(o.size.x, o.size.y + 1))
				joined = true
				break
		if not joined:
			out.append(r)
	return out


## A box over a group of tiles: [Transform3D, Color] for _multi with a 1x1x1 box.
func _rect_item(r: Rect2i, h: float, c: Color, y0 := 0.0, shrink := 0.0) -> Array:
	var size := Vector3(r.size.x - shrink, h, r.size.y - shrink)
	var mid := Vector3(r.position.x + r.size.x / 2.0, y0 + h / 2.0, r.position.y + r.size.y / 2.0)
	return [Transform3D(Basis().scaled(size), mid), c]


func _station_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var track_rows := {}
	for y in rows:
		if game.deco[y].contains("T"):
			track_rows[y] = true
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col: Color
			if track_rows.has(t.y):
				col = Color(0.2, 0.19, 0.18).darkened(rng.randf() * 0.3)   # gravel
				if x % 8 == 1 or x % 8 == 6:
					col = Color(0.35, 0.33, 0.3)   # sleepers
				if (y % 16 == 4 or y % 16 == 11):
					col = Color(0.62, 0.62, 0.66)   # rails
			elif track_rows.has(t.y - 1) or track_rows.has(t.y + 1):
				col = Color(0.85, 0.72, 0.15) if (y % 8 == 0 or y % 8 == 7) and (track_rows.has(t.y + 1) and y % 8 == 7 or track_rows.has(t.y - 1) and y % 8 == 0) else Color(0.55, 0.56, 0.58)   # yellow safety line
			elif t.x <= 10 or t.x >= cols - 11:
				col = Color(0.32, 0.36, 0.45) if (x / 8 + y / 8) % 2 == 0 else Color(0.28, 0.31, 0.4)   # concourse
			else:
				col = Color(0.55, 0.56, 0.58) if (x / 8 + y / 8) % 2 == 0 else Color(0.5, 0.51, 0.53)   # platform tiles
				if x % 8 == 0 or y % 8 == 0:
					col = col.darkened(0.15)
			img.set_pixel(x, y, col)


## SANDSTONE OUTPOST floor: warm sand, paved stone in the spawns and on the two sites.
func _outpost_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col: Color
			var paved := t.x <= 9 or t.x >= cols - 10 or (t.x >= 52 and t.x <= 66 and (t.y <= 15 or t.y >= 28))
			if paved:
				col = Color(0.78, 0.66, 0.5) if (t.x + t.y) % 2 == 0 else Color(0.74, 0.62, 0.46)
				if x % 8 == 0 or y % 8 == 0:
					col = col.darkened(0.2)
			else:
				col = Color(0.86, 0.74, 0.52).darkened(rng.randf() * 0.08)
				if rng.randf() < 0.01:
					col = Color(0.7, 0.58, 0.4)
			img.set_pixel(x, y, col)


## SANDSTONE OUTPOST: a desert outpost. W tall outer wall, H sandstone buildings (flat roofs, dark windows,
## awnings), X wooden crates, S sandbags (low), P palm trees.
func _build_outpost() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var solid := []
	var dark := []
	var cloth := []
	var leaves := []
	var sand := Color(0.86, 0.72, 0.5)
	for g in _deco_groups("WHXSP"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"W":
				solid.append(_rect_item(r, 5.5, Color(0.72, 0.58, 0.4)))
				solid.append(_rect_item(r, 0.3, Color(0.62, 0.48, 0.32), 5.5, -0.1))
			"H":
				var h := 4.0 + float(rng.randi_range(0, 3)) * 0.9
				var c := sand.darkened(rng.randf() * 0.12).lerp(Color(0.92, 0.82, 0.62), rng.randf() * 0.3)
				solid.append(_rect_item(r, h, c))
				solid.append(_rect_item(r, 0.35, c.darkened(0.15), h, -0.12))   # roof edge
				solid.append(_rect_item(r, 0.5, c.darkened(0.25), 0.0, -0.04))  # base
				# dark windows on the long sides (only big enough blocks)
				if r.size.x >= 3:
					for wx in range(r.position.x + 1, r.end.x - 1, 3):
						for floor in int(h / 2.2):
							var wy := 1.4 + floor * 2.2
							dark.append([Transform3D(Basis().scaled(Vector3(0.9, 1.0, r.size.y + 0.06)), Vector3(wx + 0.5, wy, r.position.y + r.size.y / 2.0)), Color(0.18, 0.13, 0.1)])
				if rng.randf() < 0.35 and r.size.x >= 3:   # cloth awning
					var cc: Color = [Color(0.75, 0.25, 0.2), Color(0.2, 0.5, 0.65), Color(0.85, 0.7, 0.3)][rng.randi() % 3]
					cloth.append([Transform3D(Basis().scaled(Vector3(min(r.size.x, 4) - 0.2, 0.08, r.size.y + 1.2)), Vector3(r.position.x + min(r.size.x, 4) / 2.0, 2.6, r.position.y + r.size.y / 2.0)), cc])
			"X":
				for yy in range(r.position.y, r.end.y):
					for xx in range(r.position.x, r.end.x):
						var cw := Color(0.55, 0.38, 0.2).darkened(rng.randf() * 0.15)
						solid.append([Transform3D(Basis().scaled(Vector3(0.94, 1.1, 0.94)), Vector3(xx + 0.5, 0.55, yy + 0.5)), cw])
						solid.append([Transform3D(Basis().scaled(Vector3(0.98, 0.08, 0.98)), Vector3(xx + 0.5, 1.1, yy + 0.5)), cw.darkened(0.3)])
						if rng.randf() < 0.4:   # a second crate on top
							solid.append([Transform3D(Basis(Vector3.UP, rng.randf() * 0.5).scaled(Vector3(0.7, 0.7, 0.7)), Vector3(xx + 0.5, 1.45, yy + 0.5)), cw.lightened(0.1)])
			"S":
				for yy in range(r.position.y, r.end.y):
					for xx in range(r.position.x, r.end.x):
						for layer in 3:
							solid.append([Transform3D(Basis().scaled(Vector3(0.95, 0.28, 0.9)), Vector3(xx + 0.5, 0.15 + layer * 0.29, yy + 0.5)), Color(0.66, 0.6, 0.45).darkened(rng.randf() * 0.1)])
			"P":
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				for k in 6:   # bent trunk
					solid.append([Transform3D(Basis().scaled(Vector3(0.32 - k * 0.025, 0.85, 0.32 - k * 0.025)), p + Vector3(k * 0.06, 0.42 + k * 0.8, 0)), Color(0.5, 0.38, 0.24).darkened(k * 0.03)])
				var top := p + Vector3(0.36, 5.0, 0)
				for k in 7:
					var a := k * TAU / 7.0
					var d := Vector3(cos(a), 0, sin(a))
					var b := Basis.looking_at(d * 1.0 + Vector3(0, -0.45, 0), Vector3.UP) * Basis.from_scale(Vector3(0.5, 0.06, 2.0))
					leaves.append([Transform3D(b, top + d * 0.9 + Vector3(0, -0.2, 0)), Color(0.25, 0.55, 0.2).darkened(rng.randf() * 0.15)])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.85))
	_multi(_box(Vector3.ONE), dark, _vc_mat(0.9))
	_multi(_box(Vector3.ONE), cloth, _vc_mat(0.8))
	_multi(_box(Vector3.ONE), leaves, _vc_mat(0.7))
	# far dunes all around the outpost
	var dunes := []
	var cols: int = game.mcols
	var rows: int = game.mrows
	for i in 40:
		var ang := i * TAU / 40.0 + rng.randf() * 0.1
		var dist := 70.0 + rng.randf() * 30.0
		var pos := Vector3(cols / 2.0 + cos(ang) * dist, -2.0, rows / 2.0 + sin(ang) * dist * 0.75)
		dunes.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(28 + rng.randf() * 20, 8 + rng.randf() * 8, 14 + rng.randf() * 10)), pos), Color(0.88, 0.74, 0.5).darkened(rng.randf() * 0.1)])
	var sp := SphereMesh.new()
	sp.radial_segments = 12
	sp.rings = 6
	_multi(sp, dunes, _vc_mat(1.0))


func _build_station() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var H := 4.6   # ceiling height
	var solid := []      # walls, pillars, kiosks (vertex colour)
	var glow := []       # light strips, signs
	var glass := []
	var train := []
	for g in _deco_groups("WPKBSGT"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"W":
				solid.append(_rect_item(r, H, Color(0.78, 0.76, 0.7)))
				# blue tile band along the wall
				solid.append(_rect_item(r, 0.35, Color(0.15, 0.35, 0.7), 1.4, -0.04))
			"P":
				solid.append(_rect_item(r, H, Color(0.82, 0.8, 0.74), 0.0, 0.2))
				solid.append(_rect_item(r, 0.3, Color(0.15, 0.35, 0.7), 1.9, 0.15))
				solid.append(_rect_item(r, 0.25, Color(0.3, 0.3, 0.32), 0.0, 0.12))
			"K":
				solid.append(_rect_item(r, 2.3, Color(0.2, 0.4, 0.65), 0.0, 0.1))
				solid.append(_rect_item(r, 0.15, Color(0.9, 0.9, 0.92), 2.3, 0.0))
				glow.append(_rect_item(r, 0.45, Color(0.3, 0.85, 1.0), 2.45, 0.3))
			"B":
				solid.append(_rect_item(r, 0.55, Color(0.55, 0.35, 0.18), 0.45, 0.3))
				solid.append(_rect_item(r, 0.45, Color(0.3, 0.3, 0.32), 0.0, 0.5))
				solid.append(_rect_item(r, 0.5, Color(0.25, 0.5, 0.2), 1.0, 0.4))   # plants on top
			"S":
				for i in 4:   # stairs going up to the street
					solid.append(_rect_item(Rect2i(r.position, r.size), 0.4, Color(0.6, 0.6, 0.62).darkened(i * 0.06), i * 0.4, i * 0.12))
				glow.append(_rect_item(Rect2i(r.position.x + 1, r.position.y, 1, 1), 0.35, Color(0.2, 1.0, 0.4), 2.6, 0.2))
			"G":
				solid.append(_rect_item(r, 1.0, Color(0.35, 0.36, 0.4), 0.0, 0.5))
				glass.append(_rect_item(r, 1.4, Color(0.6, 0.85, 1.0, 0.35), 1.0, 0.75))
			"T":
				var c := Color(0.75, 0.77, 0.8)
				train.append(_rect_item(r, 2.7, c, 0.15, 0.1))
				train.append(_rect_item(r, 0.35, Color(0.1, 0.3, 0.8), 0.6, 0.04))           # blue stripe
				train.append(_rect_item(r, 0.7, Color(0.08, 0.1, 0.14), 1.55, 0.05))         # windows
				train.append(_rect_item(r, 0.2, Color(0.55, 0.57, 0.6), 2.85, 0.4))          # roof
				for dx in range(2, r.size.x - 1, 3):   # doors
					train.append([Transform3D(Basis().scaled(Vector3(0.9, 2.1, r.size.y + 0.02)), Vector3(r.position.x + dx + 0.5, 1.2, r.position.y + r.size.y / 2.0)), Color(0.6, 0.62, 0.66)])
				for side in [0, 1]:   # head lights
					var hx: float = r.position.x + (0.0 if side == 0 else float(r.size.x))
					for dz in [0.5, r.size.y - 0.5]:
						glow.append([Transform3D(Basis().scaled(Vector3(0.1, 0.2, 0.3)), Vector3(hx, 0.9, r.position.y + dz)), Color(1, 0.95, 0.7)])
	# ceiling with light strips
	var ceil_items := [[Transform3D(Basis().scaled(Vector3(cols, 0.3, rows)), Vector3(cols / 2.0, H + 0.15, rows / 2.0)), Color(0.22, 0.23, 0.26)]]
	for z in range(3, rows - 2, 5):
		for x in range(4, cols - 3, 8):
			glow.append([Transform3D(Basis().scaled(Vector3(3.0, 0.08, 0.25)), Vector3(x, H - 0.05, z)), Color(0.9, 0.97, 1.0)])
	# beams under the ceiling
	for x in range(2, cols, 6):
		ceil_items.append([Transform3D(Basis().scaled(Vector3(0.4, 0.5, rows)), Vector3(x, H - 0.25, rows / 2.0)), Color(0.3, 0.31, 0.34)])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.6))
	_multi(_box(Vector3.ONE), ceil_items, _vc_mat(0.9))
	_multi(_box(Vector3.ONE), train, _vc_mat(0.35))
	var gm := _glow(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.emission_enabled = false
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)
	var glm := _mat(Color(1, 1, 1, 0.35))
	glm.vertex_color_use_as_albedo = true
	_multi(_box(Vector3.ONE), glass, glm)
	# a few cool lights so the station feels lit
	for i in 4:
		var l := OmniLight3D.new()
		l.light_color = Color(0.85, 0.92, 1.0)
		l.light_energy = 1.2
		l.omni_range = 16.0
		l.position = Vector3(cols * (0.15 + i * 0.233), H - 0.6, rows / 2.0)
		world.add_child(l)


func _port_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col := Color(0.5, 0.5, 0.48).darkened(rng.randf() * 0.12)   # concrete
			if t.y == 0 or t.y == rows - 1:
				col = Color(0.1, 0.3, 0.4)   # water
			elif (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:
				col = Color(0.42, 0.36, 0.3).darkened(rng.randf() * 0.1)   # warehouse floor
			elif (t.y == 2 or t.y == rows - 3) and y % 8 == 0 and (x / 4) % 3 != 0:
				col = Color(0.95, 0.78, 0.1)   # yellow road line
			elif (t.y == rows / 2) and y % 8 == 0 and (x / 4) % 3 != 0:
				col = Color(0.95, 0.95, 0.9)
			elif x % 64 == 0 or y % 64 == 0:
				col = col.darkened(0.25)   # concrete slabs
			img.set_pixel(x, y, col)


func _build_port() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var solid := []
	var cont := []
	var crane := []
	var glow := []
	var palette := [Color(0.75, 0.2, 0.15), Color(0.15, 0.4, 0.7), Color(0.2, 0.55, 0.3), Color(0.9, 0.55, 0.1), Color(0.55, 0.55, 0.58), Color(0.6, 0.15, 0.4)]
	var legs := []
	for g in _deco_groups("WHCRXA"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"A":   # dock edge: low concrete lip, water below
				solid.append(_rect_item(r, 0.3, Color(0.4, 0.4, 0.38), 0.0, 0.0))
			"W":   # fence: posts + wire
				solid.append(_rect_item(r, 0.25, Color(0.4, 0.4, 0.4)))
				for z in range(r.position.y, r.end.y, 2):
					solid.append([Transform3D(Basis().scaled(Vector3(0.12, 3.0, 0.12)), Vector3(r.position.x + 0.5, 1.5, z + 0.5)), Color(0.45, 0.47, 0.5)])
				solid.append(_rect_item(r, 2.8, Color(0.55, 0.58, 0.6), 0.2, 0.85))
			"H":   # warehouse wall, corrugated steel
				solid.append(_rect_item(r, 4.2, Color(0.42, 0.5, 0.55)))
				solid.append(_rect_item(r, 0.3, Color(0.85, 0.65, 0.1), 0.0, -0.04))
			"C":   # shipping container (two high when big)
				var c: Color = palette[rng.randi() % palette.size()]
				cont.append(_rect_item(r, 2.6, c, 0.0, 0.08))
				cont.append(_rect_item(r, 0.12, c.darkened(0.35), 2.6, 0.0))
				for i in range(0, maxi(r.size.x, r.size.y) * 3):   # ridges on the long side
					var along := r.size.x >= r.size.y
					var f := (i + 0.5) / 3.0
					var pos := Vector3(r.position.x + (f if along else r.size.x / 2.0), 1.3, r.position.y + (r.size.y / 2.0 if along else f))
					var sz := Vector3(0.08, 2.4, r.size.y + 0.02) if along else Vector3(r.size.x + 0.02, 2.4, 0.08)
					cont.append([Transform3D(Basis().scaled(sz), pos), c.darkened(0.2)])
				if r.size.x * r.size.y >= 12:
					var c2: Color = palette[rng.randi() % palette.size()]
					cont.append(_rect_item(r, 2.6, c2, 2.72, 0.12))
			"R":   # crane leg
				crane.append(_rect_item(r, 10.0, Color(0.95, 0.75, 0.1), 0.0, 0.3))
				legs.append(Vector2(r.position.x + 0.5, r.position.y + 0.5))
			"X":   # wooden crates
				solid.append(_rect_item(r, 1.1, Color(0.6, 0.42, 0.22), 0.0, 0.1))
				solid.append(_rect_item(Rect2i(r.position, Vector2i(1, 1)), 0.9, Color(0.55, 0.38, 0.2), 1.1, 0.2))
	# crane beams: join legs on the same column, then across the top
	for a in legs:
		for b in legs:
			if a.x == b.x and b.y > a.y and b.y - a.y < 20:
				crane.append([Transform3D(Basis().scaled(Vector3(0.6, 0.8, b.y - a.y)), Vector3(a.x, 9.6, (a.y + b.y) / 2.0)), Color(0.95, 0.75, 0.1)])
			if a.y == b.y and b.x > a.x and b.x - a.x < 18:
				crane.append([Transform3D(Basis().scaled(Vector3(b.x - a.x, 1.0, 0.8)), Vector3((a.x + b.x) / 2.0, 10.0, a.y)), Color(0.9, 0.7, 0.08)])
				crane.append([Transform3D(Basis().scaled(Vector3(1.6, 1.2, 1.6)), Vector3((a.x + b.x) / 2.0, 9.2, a.y)), Color(0.2, 0.2, 0.22)])   # trolley
				glow.append([Transform3D(Basis().scaled(Vector3(0.3, 0.3, 0.3)), Vector3((a.x + b.x) / 2.0, 10.7, a.y)), Color(1, 0.3, 0.2)])
	# warehouse roofs over both bases
	for tm in 2:
		var x0 := 0.0 if tm == 0 else cols - 11.0
		solid.append([Transform3D(Basis().scaled(Vector3(11.2, 0.4, rows - 27.6)), Vector3(x0 + 5.5, 4.4, rows / 2.0)), Color(0.35, 0.4, 0.45)])
		glow.append([Transform3D(Basis().scaled(Vector3(4.0, 0.1, 0.3)), Vector3(x0 + 5.5, 4.15, rows / 2.0)), Color(1, 0.95, 0.8)])
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.9, 0.7)
		l.light_energy = 1.3
		l.omni_range = 10.0
		l.position = Vector3(x0 + 5.5, 3.6, rows / 2.0)
		world.add_child(l)
	# outside: sea on both long sides, a cargo ship, big cranes, mooring posts
	var outside := []
	for side in [0, 1]:
		var z := -9.0 if side == 0 else rows + 9.0
		outside.append([Transform3D(Basis().scaled(Vector3(cols * 0.6, 4.5, 7.0)), Vector3(cols / 2.0, 1.0, z + (-4.0 if side == 0 else 4.0))), Color(0.55, 0.12, 0.1)])   # ship hull
		outside.append([Transform3D(Basis().scaled(Vector3(cols * 0.6, 0.6, 7.2)), Vector3(cols / 2.0, 3.5, z + (-4.0 if side == 0 else 4.0))), Color(0.15, 0.15, 0.17)])
		outside.append([Transform3D(Basis().scaled(Vector3(6.0, 6.0, 5.0)), Vector3(cols * 0.27, 6.0, z + (-4.0 if side == 0 else 4.0))), Color(0.92, 0.92, 0.9)])   # bridge
		for i in 8:   # containers on deck
			outside.append([Transform3D(Basis().scaled(Vector3(4.0, 2.4, 5.5)), Vector3(cols * 0.38 + i * 4.3, 5.0, z + (-4.0 if side == 0 else 4.0))), palette[(i + side) % palette.size()]])
		for x in range(2, cols, 6):   # bollards on the dock edge
			solid.append([Transform3D(Basis().scaled(Vector3(0.35, 0.5, 0.35)), Vector3(x, 0.25, 0.5 if side == 0 else rows - 0.5)), Color(0.2, 0.2, 0.22)])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.75))
	_multi(_box(Vector3.ONE), cont, _vc_mat(0.55))
	_multi(_box(Vector3.ONE), crane, _vc_mat(0.5))
	_multi(_box(Vector3.ONE), outside, _vc_mat(0.7))
	var gm := _mat(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)
	# water around the port
	var water := MeshInstance3D.new()
	var wp := PlaneMesh.new()
	wp.size = Vector2(cols + 120, rows + 120)
	water.mesh = wp
	var wm := _mat(Color(0.12, 0.35, 0.45))
	wm.metallic = 0.3
	wm.roughness = 0.15
	water.material_override = wm
	water.position = Vector3(cols / 2.0, -0.6, rows / 2.0)
	world.add_child(water)


# ---------- CRYSTAL CAVE (person's ask: "the map in the cave") ----------
# W rock wall, F wooden camp fence, R big rocks, S stalagmites, L lava pools,
# C glowing crystals, M glowing mushrooms. A rock ceiling with stalactites over everything.

func _cave_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col := Color(0.25, 0.23, 0.24).darkened(rng.randf() * 0.25)   # cave stone
			if _deco(t.x, t.y) == "L":
				col = Color(1.0, 0.35 + rng.randf() * 0.25, 0.05)   # lava
			elif (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:
				col = Color(0.36, 0.28, 0.2).darkened(rng.randf() * 0.15)   # camp: packed dirt
			elif rng.randf() < 0.004:
				col = Color(0.35, 0.55, 0.8)   # crystal dust
			img.set_pixel(x, y, col)


func _build_cave() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var H := 5.5   # ceiling
	var rock := []     # boxes
	var lumps := []    # spheres
	var cones := []    # stalagmites / stalactites (point up, flipped for the roof)
	var wood := []
	var crystal := []  # glowing
	var lava := []     # glowing
	var caps := []     # mushroom caps (glowing)
	var crystal_cols := [Color(0.3, 0.85, 1.0), Color(0.7, 0.4, 1.0), Color(0.3, 1.0, 0.75)]
	var lights := []
	for g in _deco_groups("WFRSLCM"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		var mid := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
		match ch:
			"W":
				rock.append(_rect_item(r, H, Color(0.24, 0.22, 0.23)))
				for i in maxi(r.size.x, r.size.y):   # lumpy rock face
					var f := i + 0.5
					var p := Vector3(r.position.x + (f if r.size.x > 1 else 0.5), 0, r.position.y + (f if r.size.y > 1 else 0.5))
					var sc := rng.randf_range(0.9, 1.5)
					lumps.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, rng.randf_range(1.2, 2.4), sc)), p + Vector3(0, rng.randf_range(0.5, 3.5), 0)), Color(0.3, 0.27, 0.27).darkened(rng.randf() * 0.3)])
			"F":   # wooden logs with sharp tops
				for y in range(r.position.y, r.end.y):
					for x in range(r.position.x, r.end.x):
						for k in 2:
							var lp := Vector3(x + 0.25 + k * 0.5, 0, y + 0.5)
							var lh := rng.randf_range(2.2, 2.6)
							wood.append([Transform3D(Basis().scaled(Vector3(0.45, lh, 0.45)), lp + Vector3(0, lh / 2, 0)), Color(0.42, 0.28, 0.15).darkened(rng.randf() * 0.2)])
							cones.append([Transform3D(Basis().scaled(Vector3(0.45, 0.5, 0.45)), lp + Vector3(0, lh + 0.25, 0)), Color(0.48, 0.33, 0.18)])
			"R":   # pile of big boulders
				for i in r.get_area():
					var bp := Vector3(r.position.x + rng.randf_range(0.4, r.size.x - 0.4), 0, r.position.y + rng.randf_range(0.4, r.size.y - 0.4))
					var sc := rng.randf_range(1.1, 1.7)
					lumps.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(1.0, 1.8), sc)), bp + Vector3(0, sc * 0.6, 0)), Color(0.33, 0.3, 0.3).darkened(rng.randf() * 0.3)])
				rock.append(_rect_item(r, 1.6, Color(0.28, 0.26, 0.26), 0.0, 0.15))
			"S":
				var sh := rng.randf_range(2.2, 3.4)
				cones.append([Transform3D(Basis().scaled(Vector3(0.9, sh, 0.9)), mid + Vector3(0, sh / 2, 0)), Color(0.4, 0.36, 0.33)])
				cones.append([Transform3D(Basis().scaled(Vector3(0.5, sh * 0.6, 0.5)), mid + Vector3(0.35, sh * 0.3, 0.3)), Color(0.36, 0.33, 0.3)])
			"L":   # lava pool: glowing surface sunk a little, dark rim
				rock.append(_rect_item(r, 0.12, Color(0.15, 0.12, 0.12), 0.0, -0.15))
				lava.append(_rect_item(r, 0.04, Color(1.0, 0.42, 0.06), 0.1, 0.2))
				lava.append(_rect_item(r, 0.02, Color(1.0, 0.75, 0.25), 0.14, 1.2))
				lights.append([mid + Vector3(0, 1.2, 0), Color(1.0, 0.45, 0.15), 7.0])
			"C":
				var cc: Color = crystal_cols[rng.randi() % crystal_cols.size()]
				rock.append(_rect_item(r, 0.4, Color(0.2, 0.2, 0.24), 0.0, 0.1))
				for i in 3 + r.get_area() * 2:
					var cp := Vector3(r.position.x + rng.randf_range(0.3, r.size.x - 0.3), 0, r.position.y + rng.randf_range(0.3, r.size.y - 0.3))
					var ch_h := rng.randf_range(0.8, 2.6)
					var tilt := Basis(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.0, 0.45))
					crystal.append([Transform3D(tilt.scaled(Vector3(0.3, ch_h, 0.3)), cp + Vector3(0, ch_h / 2, 0)), cc.lightened(rng.randf() * 0.2)])
				lights.append([mid + Vector3(0, 1.5, 0), crystal_cols[0] if r.get_area() > 2 else Color(0.6, 0.5, 1.0), 6.0])
			"M":   # big glowing mushrooms
				for i in 3:
					var mp := mid + Vector3(rng.randf_range(-0.3, 0.3), 0, rng.randf_range(-0.3, 0.3))
					var mh := rng.randf_range(0.6, 1.6)
					wood.append([Transform3D(Basis().scaled(Vector3(0.18, mh, 0.18)), mp + Vector3(0, mh / 2, 0)), Color(0.85, 0.82, 0.75)])
					var cs := rng.randf_range(0.45, 0.8)
					caps.append([Transform3D(Basis().scaled(Vector3(cs, cs * 0.45, cs)), mp + Vector3(0, mh, 0)), Color(0.2, 0.9, 0.8) if i != 1 else Color(0.9, 0.4, 0.9)])
	# rock ceiling + hanging stalactites
	rock.append([Transform3D(Basis().scaled(Vector3(cols + 2, 0.6, rows + 2)), Vector3(cols / 2.0, H + 0.3, rows / 2.0)), Color(0.18, 0.17, 0.18)])
	var hang := []
	for i in 260:
		var hp := Vector3(rng.randf_range(1, cols - 1), H, rng.randf_range(1, rows - 1))
		var hh := rng.randf_range(0.5, 1.8)
		hang.append([Transform3D(Basis().scaled(Vector3(rng.randf_range(0.3, 0.7), hh, rng.randf_range(0.3, 0.7))).rotated(Vector3.RIGHT, PI), hp - Vector3(0, hh / 2, 0)), Color(0.3, 0.28, 0.28).darkened(rng.randf() * 0.3)])
		if rng.randf() < 0.12:
			crystal.append([Transform3D(Basis().scaled(Vector3(0.2, 0.6, 0.2)).rotated(Vector3.RIGHT, PI), hp - Vector3(0, 0.3, 0)), crystal_cols[rng.randi() % 3]])
	# torches at both camps
	for tm in 2:
		var tx := 2.0 if tm == 0 else cols - 2.0
		for tz in [16.0, 21.5, rows - 16.0]:
			wood.append([Transform3D(Basis().scaled(Vector3(0.12, 1.6, 0.12)), Vector3(tx, 0.8, tz)), Color(0.35, 0.22, 0.1)])
			lava.append([Transform3D(Basis().scaled(Vector3(0.28, 0.4, 0.28)), Vector3(tx, 1.75, tz)), Color(1.0, 0.6, 0.15)])
		lights.append([Vector3(tx + 2.5, 2.4, rows / 2.0), Color(1.0, 0.7, 0.35), 11.0])
	_multi(_box(Vector3.ONE), rock, _vc_mat(0.95))
	_multi(_sphere(0.6, 0.6), lumps, _vc_mat(0.95))
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.5
	cone.height = 1.0
	cone.radial_segments = 7
	_multi(cone, cones, _vc_mat(0.9))
	_multi(cone, hang, _vc_mat(0.9))
	_multi(_cyl(0.5, 1.0), wood, _vc_mat(0.85))
	var gm := _mat(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var prism := CylinderMesh.new()
	prism.top_radius = 0.15
	prism.bottom_radius = 0.5
	prism.height = 1.0
	prism.radial_segments = 6
	_multi(prism, crystal, gm)
	_multi(_box(Vector3.ONE), lava, gm)
	_multi(_sphere(1.0, 1.0), caps, gm)
	# coloured lights from lava, crystals and torches (only the bigger ones, to stay fast)
	lights.sort_custom(func(a, b): return a[2] > b[2])
	for i in mini(lights.size(), 18):
		var l := OmniLight3D.new()
		l.position = lights[i][0]
		l.light_color = lights[i][1]
		l.light_energy = 1.6
		l.omni_range = lights[i][2]
		world.add_child(l)


# ---------- FENIR's BLOOD SCENT (person's design) ----------
# While a teammate (or you) has the scent: enemies close to him leave yellow footprints,
# and every 2 s they light up yellow, seen through walls, for the whole team.

var foot_nodes := []     # [MeshInstance3D, age]
var foot_clock := 0.0
var ping_clock := 0.0
var revealed := {}       # enemy unit -> time left lit up
var xray_nodes := {}     # enemy unit -> yellow see-through shape
var foot_mat: StandardMaterial3D = null
var xray_mat: StandardMaterial3D = null
var foot_side := {}
var foot_last := {}


func _refresh_scent() -> void:
	var dt := get_process_delta_time()
	var me = game._local_unit()
	var scenters := []
	if me:
		for u in game.units:
			if u.team == me.team and u.alive and not u.gone and u.scent_t > 0:
				scenters.append(u)
	var near := []
	if not scenters.is_empty():
		for e in game.units:
			if e.team == me.team or not e.alive or e.gone or e.sub_t > 0:
				continue
			for s in scenters:
				if s.global_position.distance_to(e.global_position) < s.SCENT_RANGE:
					near.append(e)
					break
	# footprints
	foot_clock += dt
	if foot_clock >= 0.3:
		foot_clock = 0.0
		for e in near:
			var last: Vector2 = foot_last.get(e, e.global_position + Vector2(99, 0))
			var moved: Vector2 = e.global_position - last
			if moved.length() < 10.0:
				continue   # standing still: no new footprint
			foot_last[e] = e.global_position
			var side: float = foot_side.get(e, 1.0)
			foot_side[e] = -side
			var fwd: Vector2 = moved.normalized()
			_add_foot(e.global_position + fwd.orthogonal() * 5.0 * side, fwd)
	for f in foot_nodes:
		f[1] += dt
		f[0].transparency = clampf(f[1] / 3.0, 0.0, 1.0)
	while not foot_nodes.is_empty() and foot_nodes[0][1] > 3.0:
		foot_nodes[0][0].queue_free()
		foot_nodes.pop_front()
	# ping every 2 s: enemies light up for a moment
	if near.is_empty():
		ping_clock = 0.0
	else:
		ping_clock -= dt
		if ping_clock <= 0:
			ping_clock = 2.0
			for e in near:
				revealed[e] = 1.2
	if me:   # VEX's ping disc: found enemies light up through walls for my team
		for e in game.units:
			if e.team != me.team and e.reveal_t > 0 and e.alive and not e.gone:
				revealed[e] = maxf(revealed.get(e, 0.0), minf(e.reveal_t, 0.25))
	var red_on := false   # GALLAHAD's iron eclipse: the marks are red
	if me:
		for z in game.zones:
			if z[1] == "eclipse" and z[2] == me.team:
				red_on = true
	if red_on and xray_red == null:
		xray_red = _mat(Color(1.0, 0.12, 0.1, 0.8))
		xray_red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		xray_red.no_depth_test = true
		xray_red.render_priority = 10
	for e in revealed.keys():
		revealed[e] -= dt
		var on: bool = revealed[e] > 0 and e.alive and not e.gone
		if not xray_nodes.has(e):
			xray_nodes[e] = _make_xray()
		var x: Node3D = xray_nodes[e]
		x.visible = on
		if on:
			for c in x.get_children():
				c.material_override = xray_red if red_on else xray_mat
		if on:
			x.position = _to3(e.global_position, e.jump_h())
			x.scale = Vector3.ONE * (0.75 if e.crouching else 1.0) * (1.25 if e.wolf_t > 0 else 1.0)
		if revealed[e] <= 0:
			revealed.erase(e)
			x.visible = false


func _add_foot(p: Vector2, fwd: Vector2) -> void:
	if foot_mat == null:
		foot_mat = _mat(Color(1.0, 0.85, 0.15))
		foot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		foot_mat.emission_enabled = true
		foot_mat.emission = Color(1.0, 0.8, 0.1)
	var m := MeshInstance3D.new()
	m.mesh = _box(Vector3(0.28, 0.01, 0.14))
	m.material_override = foot_mat
	m.position = _to3(p, 0.03)
	m.rotation.y = -fwd.angle()
	world.add_child(m)
	foot_nodes.append([m, 0.0])
	if foot_nodes.size() > 160:
		foot_nodes[0][0].queue_free()
		foot_nodes.pop_front()


var xray_red: StandardMaterial3D = null


func _make_xray() -> Node3D:
	if xray_mat == null:
		xray_mat = _mat(Color(1.0, 0.92, 0.2, 0.75))
		xray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		xray_mat.no_depth_test = true   # seen through walls
		xray_mat.render_priority = 10
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.24
	cm.height = 0.95
	body.mesh = cm
	body.position.y = 0.5
	body.material_override = xray_mat
	root.add_child(body)
	var head := MeshInstance3D.new()
	head.mesh = _sphere(0.14, 0.14)
	head.position.y = 1.08
	head.material_override = xray_mat
	root.add_child(head)
	world.add_child(root)
	return root


# ---------- JAPAN TOWN and FLOATING ISLAND CITY (person's ask) ----------

func _japan_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col: Color
			if (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:
				col = Color(0.55, 0.38, 0.22) if y % 4 != 0 else Color(0.4, 0.27, 0.15)   # wooden deck in the bases
			else:
				col = Color(0.52, 0.5, 0.48).darkened(rng.randf() * 0.12)   # stone paving
				if (x + (y / 6) * 3) % 12 == 0 or y % 6 == 0:
					col = col.darkened(0.25)
				if rng.randf() < 0.004:
					col = Color(1.0, 0.72, 0.8)   # cherry petals on the ground
			img.set_pixel(x, y, col)


# ---------- VILLAGE: grass, dirt roads, timber houses and a blacksmith's workshop ----------
func _village_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 52
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col: Color
			var road: bool = t.y in [1, 2, 8, 12, 13, 20, 21, 22, 23, 30, 31, 35, 41, 42] or t.x in [11, 12, 19, 24, 25, 31, 32, 39, 40, 47, 48, 54, 55, 60, 67, 68]
			if (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:
				col = Color(0.5, 0.35, 0.2) if y % 4 != 0 else Color(0.36, 0.24, 0.13)   # wooden floor in the camps
			elif t.x >= 33 and t.x <= cols - 34 and t.y >= 15 and t.y <= rows - 16:
				col = Color(0.42, 0.4, 0.38).darkened(rng.randf() * 0.15)   # cobbles in the workshop
				if x % 5 == 0 or y % 5 == 0:
					col = col.darkened(0.3)
				if rng.randf() < 0.01:
					col = Color(0.1, 0.09, 0.08)   # soot
			elif road:
				col = Color(0.55, 0.43, 0.3).darkened(rng.randf() * 0.12)   # dirt road
				if rng.randf() < 0.02:
					col = Color(0.45, 0.42, 0.38)   # pebbles
			else:
				col = Color(0.36, 0.55, 0.24).darkened(rng.randf() * 0.18)   # grass
				if rng.randf() < 0.006:
					col = [Color(1, 0.9, 0.3), Color(1, 1, 1), Color(0.85, 0.4, 0.8)][rng.randi() % 3]   # flowers
			img.set_pixel(x, y, col)


func _build_village() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var solid := []
	var roof := []
	var glow := []
	var leaves := []
	var round := []   # barrels, well, wheels, logs (cylinders)
	var plaster := [Color(0.93, 0.88, 0.76), Color(0.9, 0.84, 0.7), Color(0.95, 0.92, 0.84)]
	var roofs := [Color(0.55, 0.25, 0.16), Color(0.45, 0.3, 0.2), Color(0.62, 0.5, 0.3)]
	var beam := Color(0.3, 0.2, 0.12)
	var posts := []
	var forges := []
	for g in _deco_groups("WFHKYQCROXNPT"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		var mid := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
		match ch:
			"W":   # stone wall with a wooden walk on top
				solid.append(_rect_item(r, 2.2, Color(0.55, 0.53, 0.5)))
				solid.append(_rect_item(r, 0.25, Color(0.42, 0.4, 0.38), 2.2, -0.15))
				roof.append(_rect_item(r, 0.12, Color(0.4, 0.28, 0.16), 2.45, -0.1))
			"F":   # pointed log palisade around the camps
				for i in range(0, max(r.size.x, r.size.y)):
					var cell := r.position + (Vector2i(i, 0) if r.size.x >= r.size.y else Vector2i(0, i))
					var lp := Vector3(cell.x + 0.5, 0, cell.y + 0.5)
					round.append([Transform3D(Basis().scaled(Vector3(0.8, 2.4, 0.8)), lp + Vector3(0, 1.2, 0)), Color(0.45, 0.3, 0.17)])
					roof.append([Transform3D(Basis(Vector3.UP, 0.78) * Basis.from_scale(Vector3(0.45, 0.4, 0.45)), lp + Vector3(0, 2.55, 0)), Color(0.38, 0.25, 0.14)])
				solid.append(_rect_item(r, 0.16, Color(0.35, 0.22, 0.12), 1.6, 0.55))
			"H":   # timber-frame house: plaster walls, dark beams, pitched roof, warm windows
				var h := 2.8 if rng.randf() < 0.55 else 4.4
				var c: Color = plaster[rng.randi() % plaster.size()]
				solid.append(_rect_item(r, h, c))
				solid.append(_rect_item(r, 0.6, Color(0.5, 0.48, 0.45), 0.0, -0.06))   # stone footing
				for cx in [r.position.x, r.end.x]:
					for cz in [r.position.y, r.end.y]:
						solid.append([Transform3D(Basis().scaled(Vector3(0.22, h, 0.22)), Vector3(cx, h / 2.0, cz)), beam])
				solid.append(_rect_item(r, 0.2, beam, h - 0.2, -0.05))
				if h > 3.0:
					solid.append(_rect_item(r, 0.18, beam, 2.2, -0.05))
				# diagonal braces on the long sides
				for zf in [r.position.y - 0.03, r.end.y + 0.03]:
					for i in range(0, r.size.x, 2):
						solid.append([Transform3D(Basis(Vector3.FORWARD, 0.8) * Basis.from_scale(Vector3(0.14, 1.5, 0.05)), Vector3(r.position.x + i + 0.7, 1.4, zf)), beam])
				var floors := [1.3] if h < 3.0 else [1.3, 3.2]
				for wy in floors:
					for i in r.size.x:
						if i % 2 == 0:
							for zf in [r.position.y - 0.03, r.end.y + 0.03]:
								glow.append([Transform3D(Basis().scaled(Vector3(0.5, 0.55, 0.04)), Vector3(r.position.x + i + 0.5, wy + 0.3, zf)), Color(1.0, 0.8, 0.45)])
				# pitched roof: steps getting narrower, with overhang
				var along_x: bool = r.size.x >= r.size.y
				var span: float = float(r.size.y if along_x else r.size.x) + 0.8
				var length: float = float(r.size.x if along_x else r.size.y) + 0.8
				var rc: Color = roofs[rng.randi() % roofs.size()]
				for k in 6:
					var w := span * (1.0 - k / 6.0)
					var sz := Vector3(length, 0.32, w) if along_x else Vector3(w, 0.32, length)
					roof.append([Transform3D(Basis().scaled(sz), mid + Vector3(0, h + 0.16 + k * 0.3, 0)), rc.darkened(k * 0.03)])
				if rng.randf() < 0.6:   # chimney
					solid.append([Transform3D(Basis().scaled(Vector3(0.5, 2.2, 0.5)), mid + Vector3(r.size.x * 0.25, h + 1.1, 0)), Color(0.5, 0.35, 0.28)])
				# door
				solid.append([Transform3D(Basis().scaled(Vector3(0.8, 1.7, 0.06)), Vector3(mid.x, 0.85, r.end.y + 0.04)), Color(0.35, 0.22, 0.12)])
			"K":   # leafy tree
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				round.append([Transform3D(Basis().scaled(Vector3(0.5, 2.6, 0.5)), p + Vector3(0, 1.3, 0)), Color(0.38, 0.26, 0.17)])
				for k in 6:
					var off := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(2.6, 4.0), rng.randf_range(-1.0, 1.0))
					var sz := rng.randf_range(1.4, 2.1)
					leaves.append([Transform3D(Basis().scaled(Vector3(sz, sz * 0.85, sz)), p + off), Color(0.25, 0.5, 0.2).lerp(Color(0.45, 0.65, 0.25), rng.randf())])
			"Y":   # haystack
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				leaves.append([Transform3D(Basis().scaled(Vector3(1.3, 1.5, 1.3)), p + Vector3(0, 0.6, 0)), Color(0.88, 0.75, 0.38)])
				leaves.append([Transform3D(Basis().scaled(Vector3(0.9, 1.0, 0.9)), p + Vector3(0, 1.2, 0)), Color(0.92, 0.8, 0.42)])
			"Q":   # stone well with a little roof
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				round.append([Transform3D(Basis().scaled(Vector3(1.0, 0.9, 1.0)), p + Vector3(0, 0.45, 0)), Color(0.55, 0.55, 0.52)])
				round.append([Transform3D(Basis().scaled(Vector3(0.75, 0.05, 0.75)), p + Vector3(0, 0.88, 0)), Color(0.2, 0.35, 0.5)])
				for s in [-1, 1]:
					solid.append([Transform3D(Basis().scaled(Vector3(0.1, 1.9, 0.1)), p + Vector3(s * 0.45, 1.3, 0)), beam])
				roof.append([Transform3D(Basis().scaled(Vector3(1.3, 0.12, 1.1)), p + Vector3(0, 2.3, 0)), Color(0.55, 0.25, 0.16)])
				round.append([Transform3D(Basis().scaled(Vector3(0.22, 0.25, 0.22)), p + Vector3(0, 1.4, 0)), Color(0.45, 0.32, 0.2)])
			"C":   # wooden hand cart
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				solid.append([Transform3D(Basis().scaled(Vector3(1.0, 0.35, 0.8)), p + Vector3(0, 0.6, 0)), Color(0.5, 0.34, 0.2)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.05, 0.05, 1.6)), p + Vector3(0.2, 0.5, -1.0)), Color(0.45, 0.3, 0.18)])
				for s in [-1, 1]:
					round.append([Transform3D(Basis(Vector3.FORWARD, PI / 2) * Basis.from_scale(Vector3(0.75, 0.08, 0.75)), p + Vector3(s * 0.55, 0.38, 0)), Color(0.32, 0.22, 0.13)])
				leaves.append([Transform3D(Basis().scaled(Vector3(0.8, 0.4, 0.6)), p + Vector3(0, 0.85, 0)), Color(0.85, 0.5, 0.2)])   # pumpkins
			"R":   # barrels
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				for o in [Vector3(-0.22, 0, -0.2), Vector3(0.24, 0, 0.1), Vector3(-0.1, 0, 0.3)]:
					round.append([Transform3D(Basis().scaled(Vector3(0.5, 0.85, 0.5)), p + o + Vector3(0, 0.42, 0)), Color(0.5, 0.33, 0.18)])
					round.append([Transform3D(Basis().scaled(Vector3(0.52, 0.05, 0.52)), p + o + Vector3(0, 0.65, 0)), Color(0.25, 0.25, 0.27)])
			"T":   # torch on a post
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				solid.append([Transform3D(Basis().scaled(Vector3(0.15, 1.9, 0.15)), p + Vector3(0, 0.95, 0)), beam])
				glow.append([Transform3D(Basis().scaled(Vector3(0.25, 0.35, 0.25)), p + Vector3(0, 2.05, 0)), Color(1.0, 0.6, 0.2)])
			"O":   # blacksmith's forge: stone hearth, glowing coals, tall chimney
				forges.append(r)
				solid.append(_rect_item(r, 1.0, Color(0.42, 0.38, 0.35)))
				solid.append(_rect_item(r, 0.15, Color(0.3, 0.28, 0.27), 1.0, -0.1))
				glow.append(_rect_item(r, 0.08, Color(1.0, 0.45, 0.1), 1.05, 0.35))
			"X":   # quenching trough with water
				solid.append(_rect_item(r, 0.7, Color(0.42, 0.28, 0.16), 0.0, 0.15))
				glow.append(_rect_item(r, 0.04, Color(0.25, 0.45, 0.6), 0.68, 0.3))
			"N":   # anvil on a tree stump
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				round.append([Transform3D(Basis().scaled(Vector3(0.7, 0.55, 0.7)), p + Vector3(0, 0.27, 0)), Color(0.45, 0.32, 0.2)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.35, 0.22, 0.3)), p + Vector3(0, 0.66, 0)), Color(0.16, 0.16, 0.18)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.75, 0.16, 0.32)), p + Vector3(0, 0.85, 0)), Color(0.2, 0.2, 0.22)])
				solid.append([Transform3D(Basis(Vector3.UP, 0.4) * Basis.from_scale(Vector3(0.08, 0.08, 0.45)), p + Vector3(0.1, 0.97, 0)), Color(0.4, 0.28, 0.18)])   # hammer
			"P":
				posts.append(r.position)
	# the workshop: one big open shed over the forges, on 4 thick posts
	if posts.size() >= 2:
		var lo := Vector2(posts[0])
		var hi := Vector2(posts[0])
		for p in posts:
			lo = lo.min(Vector2(p))
			hi = hi.max(Vector2(p))
		var a := Vector3(lo.x + 0.5, 0, lo.y + 0.5)
		var b := Vector3(hi.x + 0.5, 0, hi.y + 0.5)
		for p in posts:
			solid.append([Transform3D(Basis().scaled(Vector3(0.6, 4.0, 0.6)), Vector3(p.x + 0.5, 2.0, p.y + 0.5)), beam])
		var c := (a + b) / 2.0
		var sw := b.x - a.x + 1.6
		var sd := b.z - a.z + 1.6
		solid.append([Transform3D(Basis().scaled(Vector3(sw, 0.3, 0.3)), Vector3(c.x, 4.0, a.z)), beam])
		solid.append([Transform3D(Basis().scaled(Vector3(sw, 0.3, 0.3)), Vector3(c.x, 4.0, b.z)), beam])
		solid.append([Transform3D(Basis().scaled(Vector3(0.3, 0.3, sd)), Vector3(a.x, 4.0, c.z)), beam])
		solid.append([Transform3D(Basis().scaled(Vector3(0.3, 0.3, sd)), Vector3(b.x, 4.0, c.z)), beam])
		for k in 5:   # roof planks rising to the middle
			var w := sw * (1.0 - k / 5.0)
			roof.append([Transform3D(Basis().scaled(Vector3(w, 0.3, sd)), Vector3(c.x, 4.3 + k * 0.32, c.z)), Color(0.38, 0.27, 0.18).darkened(k * 0.04)])
		# sign over the street side
		solid.append([Transform3D(Basis().scaled(Vector3(2.4, 0.7, 0.08)), Vector3(c.x, 3.3, a.z - 0.1)), Color(0.42, 0.28, 0.15)])
		glow.append([Transform3D(Basis().scaled(Vector3(1.2, 0.3, 0.02)), Vector3(c.x, 3.3, a.z - 0.15)), Color(0.95, 0.75, 0.35)])
		# weapon racks along the open sides: swords, axes, a grindstone
		for z in [a.z + 1.2, b.z - 1.2]:
			for s in [-1, 1]:
				var rx: float = c.x + s * (sw / 2.0 - 1.3)
				solid.append([Transform3D(Basis().scaled(Vector3(1.6, 0.1, 0.12)), Vector3(rx, 1.2, z)), beam])
				solid.append([Transform3D(Basis().scaled(Vector3(1.6, 0.1, 0.12)), Vector3(rx, 0.3, z)), beam])
				for k in 4:
					solid.append([Transform3D(Basis().scaled(Vector3(0.06, 1.3, 0.03)), Vector3(rx - 0.6 + k * 0.4, 0.95, z)), Color(0.78, 0.8, 0.84)])
					solid.append([Transform3D(Basis().scaled(Vector3(0.22, 0.05, 0.06)), Vector3(rx - 0.6 + k * 0.4, 0.5, z)), Color(0.45, 0.35, 0.15)])
		round.append([Transform3D(Basis(Vector3.FORWARD, PI / 2) * Basis.from_scale(Vector3(0.9, 0.18, 0.9)), Vector3(c.x, 0.55, a.z + 2.2)), Color(0.6, 0.58, 0.55)])   # grindstone
	# each forge: a tall stone chimney with smoke, a bellows and a warm fire light
	for r in forges:
		var fm := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
		solid.append([Transform3D(Basis().scaled(Vector3(1.4, 7.5, 1.2)), fm + Vector3(0, 4.7, 0)), Color(0.45, 0.4, 0.37)])
		solid.append([Transform3D(Basis().scaled(Vector3(1.6, 0.3, 1.4)), fm + Vector3(0, 8.4, 0)), Color(0.35, 0.32, 0.3)])
		solid.append([Transform3D(Basis().scaled(Vector3(1.0, 0.45, 0.7)), fm + Vector3(r.size.x / 2.0 + 0.1, 0.7, 0)), Color(0.4, 0.25, 0.15)])   # bellows
		glow.append([Transform3D(Basis().scaled(Vector3(0.9, 0.6, 0.05)), fm + Vector3(0, 1.4, r.size.y / 2.0 + 0.02)), Color(1.0, 0.55, 0.15)])   # fire mouth
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.55, 0.2)
		lamp.light_energy = 2.2
		lamp.omni_range = 7.0
		lamp.position = fm + Vector3(0, 1.6, 0)
		world.add_child(lamp)
		var smoke := CPUParticles3D.new()
		smoke.amount = 14
		smoke.lifetime = 4.0
		smoke.position = fm + Vector3(0, 8.7, 0)
		smoke.direction = Vector3(0.3, 1, 0)
		smoke.spread = 15.0
		smoke.initial_velocity_min = 0.6
		smoke.initial_velocity_max = 1.0
		smoke.gravity = Vector3(0.2, 0.2, 0)
		smoke.scale_amount_min = 0.8
		smoke.scale_amount_max = 1.8
		var sm := _sphere(0.5, 0.5)
		var smm := _mat(Color(0.35, 0.35, 0.37, 0.45))
		smm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		smm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.material = smm
		smoke.mesh = sm
		world.add_child(smoke)
		var sparks := CPUParticles3D.new()
		sparks.amount = 10
		sparks.lifetime = 0.8
		sparks.position = fm + Vector3(0, 1.15, 0)
		sparks.direction = Vector3.UP
		sparks.spread = 40.0
		sparks.initial_velocity_min = 1.0
		sparks.initial_velocity_max = 2.5
		var spm := _box(Vector3(0.05, 0.05, 0.05))
		spm.material = _glow(Color(1.0, 0.6, 0.15))
		sparks.mesh = spm
		world.add_child(sparks)
	# green hills far around the village
	for i in 7:
		var hill := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 30.0
		hm.height = 24.0
		hill.mesh = hm
		hill.material_override = _mat(Color(0.35, 0.5, 0.3).lerp(Color(0.45, 0.58, 0.4), i / 7.0))
		var ang := i * TAU / 7.0
		hill.position = Vector3(cols / 2.0 + cos(ang) * 95.0, -3.0, rows / 2.0 + sin(ang) * 70.0)
		world.add_child(hill)
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.8))
	_multi(_box(Vector3.ONE), roof, _vc_mat(0.7))
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.5
	cyl.bottom_radius = 0.5
	cyl.height = 1.0
	cyl.radial_segments = 10
	_multi(cyl, round, _vc_mat(0.75))
	_multi(_sphere(0.5, 0.5), leaves, _vc_mat(0.9))
	var gm := _glow(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.emission_enabled = false
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)


func _build_japan() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var solid := []
	var roof := []
	var glow := []
	var red := []
	var blossom := []
	var house_cols := [Color(0.93, 0.9, 0.82), Color(0.9, 0.85, 0.75), Color(0.86, 0.8, 0.7)]
	var torii := {}
	for g in _deco_groups("WFHPTKLV"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"W":
				solid.append(_rect_item(r, 2.4, Color(0.92, 0.9, 0.84)))
				solid.append(_rect_item(r, 0.4, Color(0.35, 0.25, 0.18)))
				roof.append(_rect_item(r, 0.25, Color(0.2, 0.22, 0.26), 2.4, -0.3))
			"F":
				for i in range(0, max(r.size.x, r.size.y)):
					var cell := r.position + (Vector2i(i, 0) if r.size.x >= r.size.y else Vector2i(0, i))
					solid.append(_rect_item(Rect2i(cell, Vector2i.ONE), 2.0, Color(0.42, 0.28, 0.16), 0.0, 0.55))
				solid.append(_rect_item(r, 0.18, Color(0.45, 0.3, 0.17), 0.6, 0.6))
				solid.append(_rect_item(r, 0.18, Color(0.45, 0.3, 0.17), 1.5, 0.6))
				roof.append(_rect_item(r, 0.2, Color(0.2, 0.22, 0.26), 2.0, 0.3))
			"H":
				var h := 3.0 if rng.randf() < 0.5 else 4.8
				var c: Color = house_cols[rng.randi() % house_cols.size()]
				solid.append(_rect_item(r, h, c))
				# dark wooden frame: corner posts and a band under the roof
				for cx in [r.position.x, r.end.x]:
					for cz in [r.position.y, r.end.y]:
						solid.append([Transform3D(Basis().scaled(Vector3(0.22, h, 0.22)), Vector3(cx, h / 2.0, cz)), Color(0.3, 0.2, 0.12)])
				solid.append(_rect_item(r, 0.22, Color(0.3, 0.2, 0.12), h - 0.25, -0.04))
				solid.append(_rect_item(r, 0.5, Color(0.3, 0.2, 0.12), 0.0, -0.04))
				# shoji windows that glow warm, one per tile on every side
				var floors := [1.15] if h < 4.0 else [1.15, 3.35]
				for wy in floors:
					for i in r.size.x:
						for zf in [r.position.y - 0.02, r.end.y + 0.02]:
							glow.append([Transform3D(Basis().scaled(Vector3(0.6, 0.7, 0.04)), Vector3(r.position.x + i + 0.5, wy + 0.35, zf)), Color(1.0, 0.72, 0.38)])
					for i in r.size.y:
						for xf in [r.position.x - 0.02, r.end.x + 0.02]:
							glow.append([Transform3D(Basis().scaled(Vector3(0.04, 0.7, 0.6)), Vector3(xf, wy + 0.35, r.position.y + i + 0.5)), Color(1.0, 0.72, 0.38)])
				if h > 4.0:
					roof.append(_rect_item(r, 0.15, Color(0.22, 0.24, 0.3), 2.6, -0.6))   # skirt roof between floors
				# wide tiled roof in three steps, a little curved up at the edge
				roof.append(_rect_item(r, 0.16, Color(0.2, 0.22, 0.28), h, -0.6))
				roof.append(_rect_item(r, 0.3, Color(0.24, 0.26, 0.32), h + 0.14, -0.2))
				roof.append(_rect_item(r, 0.35, Color(0.22, 0.24, 0.3), h + 0.42, 0.5))
				roof.append(_rect_item(r, 0.35, Color(0.24, 0.26, 0.32), h + 0.75, 1.2))
				roof.append(_rect_item(r, 0.15, Color(0.14, 0.15, 0.18), h + 1.08, 1.7))
				# a red lantern by the door
				if rng.randf() < 0.6:
					glow.append([Transform3D(Basis().scaled(Vector3(0.35, 0.5, 0.35)), Vector3(r.position.x + 0.3, 2.3, r.end.y + 0.25)), Color(1.0, 0.25, 0.15)])
			"P":
				var mid := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
				var w := float(r.size.x)
				var y0 := 0.0
				for tier in 5:
					var bw := w * (0.82 - tier * 0.1)
					var th := 2.0 if tier == 0 else 1.5
					solid.append([Transform3D(Basis().scaled(Vector3(bw, th, bw)), mid + Vector3(0, y0 + th / 2.0, 0)), Color(0.62, 0.16, 0.12)])
					glow.append([Transform3D(Basis().scaled(Vector3(bw + 0.03, 0.4, bw + 0.03)), mid + Vector3(0, y0 + th * 0.55, 0)), Color(1.0, 0.8, 0.5)])
					y0 += th
					var rw := bw + 1.6 - tier * 0.1
					roof.append([Transform3D(Basis().scaled(Vector3(rw, 0.22, rw)), mid + Vector3(0, y0 + 0.1, 0)), Color(0.18, 0.2, 0.24)])
					roof.append([Transform3D(Basis().scaled(Vector3(rw - 0.8, 0.3, rw - 0.8)), mid + Vector3(0, y0 + 0.35, 0)), Color(0.22, 0.24, 0.28)])
					y0 += 0.5
				solid.append([Transform3D(Basis().scaled(Vector3(0.15, 2.4, 0.15)), mid + Vector3(0, y0 + 1.2, 0)), Color(0.75, 0.6, 0.2)])
				for k in 5:
					solid.append([Transform3D(Basis().scaled(Vector3(0.4, 0.08, 0.4)), mid + Vector3(0, y0 + 0.4 + k * 0.38, 0)), Color(0.8, 0.65, 0.22)])
			"T":
				torii[r.position] = true
				red.append([Transform3D(Basis().scaled(Vector3(0.32, 3.3, 0.32)), Vector3(r.position.x + 0.5, 1.65, r.position.y + 0.5)), Color(0.85, 0.15, 0.1)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.42, 0.35, 0.42)), Vector3(r.position.x + 0.5, 0.17, r.position.y + 0.5)), Color(0.1, 0.1, 0.1)])
			"K":
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				solid.append([Transform3D(Basis().scaled(Vector3(0.3, 2.2, 0.3)), p + Vector3(0, 1.1, 0)), Color(0.33, 0.22, 0.16)])
				for k in 7:
					var off := Vector3(rng.randf_range(-1.1, 1.1), rng.randf_range(2.2, 3.4), rng.randf_range(-1.1, 1.1))
					var sz := rng.randf_range(1.0, 1.6)
					blossom.append([Transform3D(Basis().scaled(Vector3(sz, sz * 0.8, sz)), p + off), Color(1.0, 0.72, 0.82).lerp(Color(1, 0.9, 0.95), rng.randf() * 0.6)])
			"L":
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				solid.append([Transform3D(Basis().scaled(Vector3(0.7, 0.25, 0.7)), p + Vector3(0, 0.12, 0)), Color(0.55, 0.55, 0.52)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.25, 0.9, 0.25)), p + Vector3(0, 0.7, 0)), Color(0.58, 0.58, 0.55)])
				glow.append([Transform3D(Basis().scaled(Vector3(0.45, 0.4, 0.45)), p + Vector3(0, 1.35, 0)), Color(1.0, 0.85, 0.5)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.85, 0.18, 0.85)), p + Vector3(0, 1.65, 0)), Color(0.5, 0.5, 0.48)])
			"V":
				solid.append(_rect_item(r, 1.9, Color(0.85, 0.15, 0.15), 0.0, 0.15))
				glow.append(_rect_item(r, 0.9, Color(0.8, 0.95, 1.0), 0.8, 0.12))
	# torii gates: two legs 2 tiles apart, joined by a black top beam and a red bar
	for pos in torii.keys():
		if torii.has(pos + Vector2i(2, 0)):
			var mid := Vector3(pos.x + 1.5, 0, pos.y + 0.5)
			red.append([Transform3D(Basis().scaled(Vector3(3.0, 0.22, 0.25)), mid + Vector3(0, 2.75, 0)), Color(0.85, 0.15, 0.1)])
			roof.append([Transform3D(Basis().scaled(Vector3(3.8, 0.3, 0.42)), mid + Vector3(0, 3.35, 0)), Color(0.1, 0.1, 0.1)])
			red.append([Transform3D(Basis().scaled(Vector3(3.4, 0.2, 0.35)), mid + Vector3(0, 3.12, 0)), Color(0.85, 0.15, 0.1)])
	# strings of paper lanterns over the open streets
	for z in [7.5, 20.0, float(rows) - 20.0, float(rows) - 7.5]:
		for x in range(12, cols - 12, 2):
			if game.grid[int(z)][x] == "#":
				continue
			glow.append([Transform3D(Basis().scaled(Vector3(0.3, 0.42, 0.3)), Vector3(x + 0.5, 3.4 - absf(sin(x * 0.4)) * 0.2, z)), Color(1.0, 0.3, 0.18) if x % 4 == 0 else Color(1.0, 0.85, 0.55)])
	# a snowy mountain far behind the town
	var mtn := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 6.0
	cone.bottom_radius = 70.0
	cone.height = 42.0
	cone.radial_segments = 16
	mtn.mesh = cone
	mtn.material_override = _mat(Color(0.45, 0.42, 0.6))
	mtn.position = Vector3(cols / 2.0, 14.0, -95.0)
	world.add_child(mtn)
	var cap := MeshInstance3D.new()
	var cc := CylinderMesh.new()
	cc.top_radius = 6.2
	cc.bottom_radius = 17.0
	cc.height = 10.0
	cc.radial_segments = 16
	cap.mesh = cc
	cap.material_override = _mat(Color(0.97, 0.95, 1.0))
	cap.position = Vector3(cols / 2.0, 30.0, -95.0)
	world.add_child(cap)
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.8))
	_multi(_box(Vector3.ONE), roof, _vc_mat(0.5))
	_multi(_box(Vector3.ONE), red, _vc_mat(0.4))
	_multi(_sphere(0.5, 0.5), blossom, _vc_mat(0.9))
	var gm := _glow(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.emission_enabled = false
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)


func _sky_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			if _deco(t.x, t.y) == "O":
				img.set_pixel(x, y, Color(0, 0, 0, 0))   # open sky: no floor
				continue
			var col := Color(0.86, 0.87, 0.9) if (x / 16 + y / 16) % 2 == 0 else Color(0.8, 0.82, 0.86)
			if x % 16 == 0 or y % 16 == 0:
				col = Color(0.65, 0.68, 0.74)
			var bridge := (t.x >= 12 and t.x <= 15) or (t.x >= 29 and t.x <= 32) or (t.x >= cols - 16 and t.x <= cols - 13) or (t.x >= cols - 33 and t.x <= cols - 30)
			if bridge:
				col = Color(0.45, 0.5, 0.58) if y % 4 != 0 else Color(0.35, 0.4, 0.48)   # metal bridge
				if y % 8 == 3 and x % 3 == 0:
					col = Color(0.3, 0.9, 1.0)
			elif (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:
				col = Color(0.75, 0.82, 0.92) if (x / 8 + y / 8) % 2 == 0 else Color(0.7, 0.77, 0.88)
			elif _deco(t.x, t.y) == "." and rng.randf() < 0.0 :
				pass
			img.set_pixel(x, y, Color(col, 1.0))


func _build_sky() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 29
	var solid := []
	var glass := []
	var glow := []
	var rock := []
	var green := []
	var water := []
	for g in _deco_groups("OBGFK"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"O":
				# the island's edge: rock cliffs under the floor and a glass railing around the hole
				var edges := [
					[Vector3(r.size.x, 1, 0.3), Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y)],
					[Vector3(r.size.x, 1, 0.3), Vector3(r.position.x + r.size.x / 2.0, 0, r.end.y)],
					[Vector3(0.3, 1, r.size.y), Vector3(r.position.x, 0, r.position.y + r.size.y / 2.0)],
					[Vector3(0.3, 1, r.size.y), Vector3(r.end.x, 0, r.position.y + r.size.y / 2.0)],
				]
				for e in edges:
					var sz: Vector3 = e[0]
					var at: Vector3 = e[1]
					if at.x <= 0.01 or at.z <= 0.01 or at.x >= cols - 0.01 or at.z >= rows - 0.01:
						continue   # outer edge of the map: no railing on the far side
					rock.append([Transform3D(Basis().scaled(Vector3(sz.x, 3.5, sz.z)), at + Vector3(0, -1.76, 0)), Color(0.5, 0.42, 0.34)])
					glass.append([Transform3D(Basis().scaled(Vector3(maxf(sz.x, 0.06), 0.65, maxf(sz.z, 0.06))), at + Vector3(0, 0.33, 0)), Color(0.7, 0.9, 1.0, 0.3)])
					glow.append([Transform3D(Basis().scaled(Vector3(maxf(sz.x, 0.08), 0.05, maxf(sz.z, 0.08))), at + Vector3(0, 0.67, 0)), Color(0.3, 0.9, 1.0)])
			"B":
				var h := rng.randf_range(7.0, 14.0)
				solid.append(_rect_item(r, 0.6, Color(0.9, 0.92, 0.95)))
				glass.append(_rect_item(r, h, Color(0.35, 0.6, 0.9, 0.85), 0.6, 0.15))
				for k in range(1, int(h / 1.6)):
					solid.append(_rect_item(r, 0.12, Color(0.92, 0.94, 0.97), 0.6 + k * 1.6, 0.05))
				glow.append(_rect_item(r, 0.25, Color(0.4, 0.95, 1.0), h + 0.6, 0.0))
				solid.append(_rect_item(r, 0.6, Color(0.9, 0.92, 0.95), h + 0.85, 0.4))
				if rng.randf() < 0.5:
					solid.append([Transform3D(Basis().scaled(Vector3(0.08, 2.0, 0.08)), Vector3(r.position.x + r.size.x / 2.0, h + 2.4, r.position.y + r.size.y / 2.0)), Color(0.8, 0.82, 0.86)])
			"G":
				solid.append(_rect_item(r, 2.2, Color(0.88, 0.9, 0.94)))
				glow.append(_rect_item(r, 0.12, Color(0.3, 0.9, 1.0), 1.6, -0.03))
				solid.append(_rect_item(r, 0.15, Color(0.6, 0.65, 0.72), 2.2, -0.1))
			"F":
				solid.append(_rect_item(r, 0.7, Color(0.85, 0.86, 0.9), 0.0, 0.1))
				water.append(_rect_item(r, 0.1, Color(0.3, 0.7, 1.0, 0.8), 0.62, 0.4))
				var mid := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
				solid.append([Transform3D(Basis().scaled(Vector3(0.5, 1.6, 0.5)), mid + Vector3(0, 0.8, 0)), Color(0.85, 0.86, 0.9)])
				water.append([Transform3D(Basis().scaled(Vector3(0.25, 1.4, 0.25)), mid + Vector3(0, 2.2, 0)), Color(0.6, 0.85, 1.0, 0.6)])
			"K":
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				solid.append([Transform3D(Basis().scaled(Vector3(0.9, 0.5, 0.9)), p + Vector3(0, 0.25, 0)), Color(0.9, 0.9, 0.93)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.2, 1.6, 0.2)), p + Vector3(0, 1.1, 0)), Color(0.4, 0.28, 0.2)])
				for k in 4:
					green.append([Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.9, 1.3)), p + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(1.9, 2.6), rng.randf_range(-0.5, 0.5))), Color(0.35, 0.7, 0.35).lerp(Color(0.5, 0.85, 0.4), rng.randf())])
	# cliffs under the whole map's outer edge
	for side in 2:
		rock.append([Transform3D(Basis().scaled(Vector3(cols, 6.0, 1.0)), Vector3(cols / 2.0, -3.2, 0.5 if side == 0 else rows - 0.5)), Color(0.45, 0.38, 0.3)])
		rock.append([Transform3D(Basis().scaled(Vector3(1.0, 6.0, rows)), Vector3(0.5 if side == 0 else cols - 0.5, -3.2, rows / 2.0)), Color(0.45, 0.38, 0.3)])
	# far away floating islands with towers, and clouds below
	for i in 14:
		var ang := TAU * i / 14.0 + rng.randf_range(-0.2, 0.2)
		var dist := rng.randf_range(60.0, 110.0)
		var c := Vector3(cols / 2.0 + cos(ang) * dist, rng.randf_range(-6.0, 14.0), rows / 2.0 + sin(ang) * dist * 0.8)
		var s := rng.randf_range(5.0, 12.0)
		green.append([Transform3D(Basis().scaled(Vector3(s * 2.0, 1.2, s * 2.0)), c), Color(0.4, 0.72, 0.38)])
		rock.append([Transform3D(Basis().scaled(Vector3(s * 1.7, s * 0.9, s * 1.7)), c + Vector3(0, -s * 0.5, 0)), Color(0.5, 0.42, 0.33)])
		for k in 3:
			var h := rng.randf_range(4.0, s * 2.0)
			glass.append([Transform3D(Basis().scaled(Vector3(s * 0.3, h, s * 0.3)), c + Vector3(rng.randf_range(-s, s) * 0.5, h / 2.0, rng.randf_range(-s, s) * 0.5)), Color(0.4, 0.65, 0.95, 0.9)])
	var clouds := []
	for i in 60:
		var c := Vector3(rng.randf_range(-80, cols + 80), rng.randf_range(-22.0, -12.0), rng.randf_range(-80, rows + 80))
		var s := rng.randf_range(8.0, 20.0)
		clouds.append([Transform3D(Basis().scaled(Vector3(s * 1.6, s * 0.4, s)), c), Color(1, 1, 1)])
	var sea := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(600, 600)
	sea.mesh = pm
	sea.material_override = _mat(Color(0.82, 0.9, 1.0))
	sea.position = Vector3(cols / 2.0, -26.0, rows / 2.0)
	world.add_child(sea)
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.4))
	_multi(_box(Vector3.ONE), rock, _vc_mat(0.95))
	_multi(_sphere(0.5, 0.5), green, _vc_mat(0.9))
	var cm := _vc_mat(1.0)
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_sphere(0.5, 0.5), clouds, cm)
	var glm := _mat(Color(1, 1, 1, 0.5))
	glm.vertex_color_use_as_albedo = true
	glm.metallic = 0.3
	glm.roughness = 0.1
	_multi(_box(Vector3.ONE), glass, glm)
	var wm := _mat(Color(1, 1, 1, 0.7))
	wm.vertex_color_use_as_albedo = true
	_multi(_box(Vector3.ONE), water, wm)
	var gm := _glow(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.emission_enabled = false
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)


# ---------- PARADISE (person's ask: "a paradise map") ----------
# White marble on the clouds. O open sky (clouds far below), G golden base wall, M marble temple,
# P marble pillar, A angel statue, F fountain, K golden tree, C low cloud bank, W lotus pool, H harp shrine.

func _paradise_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			if _deco(t.x, t.y) == "O":
				img.set_pixel(x, y, Color(0, 0, 0, 0))   # open sky: no floor
				continue
			# big white marble slabs with soft grey veins and gold lines between them
			var col := Color(0.88, 0.87, 0.85) if (x / 16 + y / 16) % 2 == 0 else Color(0.82, 0.81, 0.8)
			if rng.randf() < 0.04:
				col = col.darkened(0.06)
			if x % 16 == 0 or y % 16 == 0:
				col = Color(0.82, 0.76, 0.62)
			if (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:   # the bases: warm gold stone
				col = Color(0.96, 0.88, 0.68) if (x / 8 + y / 8) % 2 == 0 else Color(0.93, 0.84, 0.62)
			var lane := t.y in [1, 2, 21, 22, rows - 3, rows - 2]
			if lane and t.x > 0 and t.x < cols - 1 and (y % 8 == 0 or (x + y) % 12 == 0):
				col = Color(0.9, 0.72, 0.38)   # golden path along the lanes
			img.set_pixel(x, y, Color(col, 1.0))


func _build_paradise() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 83
	var marble := []
	var gold := []
	var glow := []
	var cloud := []
	var water := []
	var leaves := []
	var pinks := []
	var pillars := []
	var MARBLE := Color(0.96, 0.95, 0.92)
	var GOLD := Color(0.95, 0.76, 0.35)
	for g in _deco_groups("OGMPAFKCWH"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		var mid := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
		match ch:
			"O":   # the island's edge: soft clouds under the floor and a gold railing around the gap
				var edges := [
					[Vector3(r.size.x, 1, 0.3), Vector3(mid.x, 0, r.position.y)],
					[Vector3(r.size.x, 1, 0.3), Vector3(mid.x, 0, r.end.y)],
					[Vector3(0.3, 1, r.size.y), Vector3(r.position.x, 0, mid.z)],
					[Vector3(0.3, 1, r.size.y), Vector3(r.end.x, 0, mid.z)],
				]
				for e in edges:
					var sz: Vector3 = e[0]
					var at: Vector3 = e[1]
					if at.x <= 0.01 or at.z <= 0.01 or at.x >= cols - 0.01 or at.z >= rows - 0.01:
						continue
					marble.append([Transform3D(Basis().scaled(Vector3(sz.x, 0.6, sz.z)), at + Vector3(0, -0.3, 0)), MARBLE.darkened(0.05)])
					gold.append([Transform3D(Basis().scaled(Vector3(maxf(sz.x, 0.08), 0.08, maxf(sz.z, 0.08))), at + Vector3(0, 0.7, 0)), GOLD])
					var n := int(maxf(sz.x, sz.z))
					for k in n + 1:   # little gold posts
						var pp := at + (Vector3(-sz.x / 2.0 + k, 0, 0) if sz.x > sz.z else Vector3(0, 0, -sz.z / 2.0 + k))
						gold.append([Transform3D(Basis().scaled(Vector3(0.07, 0.7, 0.07)), pp + Vector3(0, 0.35, 0)), GOLD])
					for k in maxi(n / 2, 1):   # puffy clouds hugging the edge underneath
						var cp := at + (Vector3(rng.randf_range(-sz.x / 2.0, sz.x / 2.0), 0, 0) if sz.x > sz.z else Vector3(0, 0, rng.randf_range(-sz.z / 2.0, sz.z / 2.0)))
						var cs := rng.randf_range(1.6, 2.8)
						cloud.append([Transform3D(Basis().scaled(Vector3(cs * 1.4, cs * 0.7, cs)), cp + Vector3(0, -1.2, 0)), Color(1, 1, 1)])
			"G":   # golden base wall: white marble with a gold top and a glowing line
				marble.append(_rect_item(r, 2.2, MARBLE))
				gold.append(_rect_item(r, 0.18, GOLD, 2.2, -0.12))
				glow.append(_rect_item(r, 0.1, Color(1.0, 0.9, 0.55), 1.5, -0.03))
			"M":   # marble temple: steps, a ring of columns, roof and a gold-edged pediment
				marble.append(_rect_item(r, 0.25, MARBLE, 0.0, -0.4))
				marble.append(_rect_item(r, 0.25, MARBLE.darkened(0.03), 0.25, -0.1))
				marble.append(_rect_item(r, 2.9, MARBLE.darkened(0.08), 0.5, 1.0))   # inner hall (solid)
				var nx := r.size.x + 1
				var nz := r.size.y + 1
				for i in nx:
					for j in nz:
						if i != 0 and j != 0 and i != nx - 1 and j != nz - 1:
							continue
						var cp2 := Vector3(r.position.x + 0.15 + i * (r.size.x - 0.3) / float(nx - 1), 0, r.position.y + 0.15 + j * (r.size.y - 0.3) / float(nz - 1))
						pillars.append([Transform3D(Basis().scaled(Vector3(0.36, 2.9, 0.36)), cp2 + Vector3(0, 1.95, 0)), MARBLE])
						gold.append([Transform3D(Basis().scaled(Vector3(0.5, 0.14, 0.5)), cp2 + Vector3(0, 3.42, 0)), GOLD])
				marble.append(_rect_item(r, 0.4, MARBLE, 3.5, -0.3))
				gold.append(_rect_item(r, 0.1, GOLD, 3.9, -0.32))
				marble.append(_rect_item(r, 0.5, MARBLE, 4.0, 0.4))
				marble.append(_rect_item(r, 0.4, MARBLE, 4.5, 1.2))
				glow.append([Transform3D(Basis().scaled(Vector3(0.5, 0.5, 0.5)), mid + Vector3(0, 5.3, 0)), Color(1.0, 0.9, 0.5)])
			"P":   # a tall marble column with a gold top
				var pp2 := mid
				marble.append([Transform3D(Basis().scaled(Vector3(0.9, 0.35, 0.9)), pp2 + Vector3(0, 0.17, 0)), MARBLE])
				pillars.append([Transform3D(Basis().scaled(Vector3(0.55, 3.6, 0.55)), pp2 + Vector3(0, 2.15, 0)), MARBLE])
				gold.append([Transform3D(Basis().scaled(Vector3(0.8, 0.25, 0.8)), pp2 + Vector3(0, 4.05, 0)), GOLD])
				glow.append([Transform3D(Basis().scaled(Vector3(0.3, 0.3, 0.3)), pp2 + Vector3(0, 4.4, 0)), Color(1.0, 0.92, 0.6)])
			"A":   # angel statue: pedestal, robed body, head, wings, gold halo
				marble.append([Transform3D(Basis().scaled(Vector3(r.size.x - 0.2, 1.0, r.size.y - 0.2)), mid + Vector3(0, 0.5, 0)), MARBLE.darkened(0.04)])
				gold.append([Transform3D(Basis().scaled(Vector3(r.size.x - 0.1, 0.1, r.size.y - 0.1)), mid + Vector3(0, 1.02, 0)), GOLD])
				pillars.append([Transform3D(Basis().scaled(Vector3(0.9, 2.2, 0.9)), mid + Vector3(0, 2.1, 0)), MARBLE])
				cloud.append([Transform3D(Basis().scaled(Vector3(0.55, 0.6, 0.55)), mid + Vector3(0, 3.5, 0)), MARBLE])
				for sd in [-1, 1]:
					for k in 4:
						var wb := Basis(Vector3(0, 0, 1), sd * (0.5 + k * 0.28)) * Basis.from_scale(Vector3(0.28, 1.7 - k * 0.25, 0.08))
						marble.append([Transform3D(wb, mid + Vector3(sd * (0.55 + k * 0.18), 3.2 + k * 0.08, -0.3)), MARBLE])
				gold.append([Transform3D(Basis().scaled(Vector3(0.7, 0.05, 0.7)), mid + Vector3(0, 4.05, 0)), GOLD])
			"F":   # marble fountain with glowing water
				marble.append(_rect_item(r, 0.7, MARBLE, 0.0, 0.1))
				water.append(_rect_item(r, 0.1, Color(0.55, 0.85, 1.0, 0.8), 0.62, 0.4))
				marble.append([Transform3D(Basis().scaled(Vector3(0.5, 1.8, 0.5)), mid + Vector3(0, 0.9, 0)), MARBLE])
				gold.append([Transform3D(Basis().scaled(Vector3(1.1, 0.12, 1.1)), mid + Vector3(0, 1.85, 0)), GOLD])
				water.append([Transform3D(Basis().scaled(Vector3(0.25, 1.4, 0.25)), mid + Vector3(0, 2.5, 0)), Color(0.7, 0.9, 1.0, 0.6)])
			"K":   # tree of light: white trunk, golden glowing leaves
				var tp := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				marble.append([Transform3D(Basis().scaled(Vector3(0.9, 0.4, 0.9)), tp + Vector3(0, 0.2, 0)), MARBLE])
				pillars.append([Transform3D(Basis().scaled(Vector3(0.22, 2.0, 0.22)), tp + Vector3(0, 1.3, 0)), Color(0.98, 0.96, 0.9)])
				for k in 5:
					leaves.append([Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.9, 1.4)), tp + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(2.2, 3.1), rng.randf_range(-0.6, 0.6))), Color(1.0, 0.85, 0.35).lerp(Color(1.0, 0.95, 0.7), rng.randf())])
			"C":   # a low bank of cloud you can't walk through
				for i in r.size.x:
					for j in r.size.y:
						var c2 := Vector3(r.position.x + i + 0.5, 0, r.position.y + j + 0.5)
						for k in 2:
							var cs2 := rng.randf_range(1.1, 1.5)
							cloud.append([Transform3D(Basis().scaled(Vector3(cs2, cs2 * 0.75, cs2)), c2 + Vector3(rng.randf_range(-0.2, 0.2), 0.5 + k * 0.35, rng.randf_range(-0.2, 0.2))), Color(1, 1, 1)])
			"W":   # lotus pool: marble rim, clear water, pink lotus flowers
				marble.append(_rect_item(r, 0.45, MARBLE))
				water.append(_rect_item(r, 0.06, Color(0.45, 0.8, 0.95, 0.85), 0.4, 0.3))
				for k in 6:
					var lp := Vector3(r.position.x + rng.randf_range(0.6, r.size.x - 0.6), 0.48, r.position.y + rng.randf_range(0.6, r.size.y - 0.6))
					leaves.append([Transform3D(Basis().scaled(Vector3(0.6, 0.05, 0.6)), lp), Color(0.45, 0.8, 0.4)])
					pinks.append([Transform3D(Basis().scaled(Vector3(0.3, 0.22, 0.3)), lp + Vector3(0, 0.1, 0)), Color(1.0, 0.6, 0.78)])
			"H":   # harp shrine: a round pedestal and a big golden harp
				marble.append([Transform3D(Basis().scaled(Vector3(r.size.x - 0.1, 0.6, r.size.y - 0.1)), mid + Vector3(0, 0.3, 0)), MARBLE])
				for k in 7:   # the harp's curved frame
					var a := -1.2 + k * 0.4
					gold.append([Transform3D(Basis(Vector3(0, 0, 1), a) * Basis.from_scale(Vector3(0.12, 0.5, 0.12)), mid + Vector3(sin(a) * 0.8, 1.4 + cos(a) * 1.0, 0)), GOLD])
				gold.append([Transform3D(Basis().scaled(Vector3(0.16, 2.1, 0.16)), mid + Vector3(-0.8, 1.6, 0)), GOLD])
				for k in 6:   # glowing strings
					glow.append([Transform3D(Basis().scaled(Vector3(0.025, 1.4 - absf(k - 2.5) * 0.15, 0.025)), mid + Vector3(-0.55 + k * 0.22, 1.5, 0)), Color(1.0, 0.95, 0.7)])
	# the whole island floats: clouds around its outer edge, far below a sea of clouds
	for i in 90:
		var side := i % 4
		var along := rng.randf()
		var at := Vector3(along * cols, 0, -1.0) if side == 0 else (Vector3(along * cols, 0, rows + 1.0) if side == 1 else (Vector3(-1.0, 0, along * rows) if side == 2 else Vector3(cols + 1.0, 0, along * rows)))
		var cs3 := rng.randf_range(2.5, 5.0)
		cloud.append([Transform3D(Basis().scaled(Vector3(cs3 * 1.5, cs3 * 0.6, cs3)), at + Vector3(0, rng.randf_range(-2.5, -0.5), 0)), Color(1, 1, 1)])
	for i in 80:
		var c := Vector3(rng.randf_range(-90, cols + 90), rng.randf_range(-20.0, -9.0), rng.randf_range(-90, rows + 90))
		var s := rng.randf_range(9.0, 22.0)
		cloud.append([Transform3D(Basis().scaled(Vector3(s * 1.6, s * 0.45, s)), c), Color(1.0, 0.98, 0.94)])
	# far away floating temples and beams of light from the sky
	for i in 10:
		var ang := TAU * i / 10.0 + rng.randf_range(-0.2, 0.2)
		var dist := rng.randf_range(65.0, 115.0)
		var c := Vector3(cols / 2.0 + cos(ang) * dist, rng.randf_range(-2.0, 18.0), rows / 2.0 + sin(ang) * dist * 0.8)
		var s := rng.randf_range(5.0, 10.0)
		cloud.append([Transform3D(Basis().scaled(Vector3(s * 2.4, s * 0.6, s * 2.0)), c + Vector3(0, -0.6, 0)), Color(1, 1, 1)])
		marble.append([Transform3D(Basis().scaled(Vector3(s * 1.2, 0.5, s * 0.9)), c), MARBLE])
		for k in 6:
			pillars.append([Transform3D(Basis().scaled(Vector3(0.5, s * 0.5, 0.5)), c + Vector3(-s * 0.5 + k * s * 0.2, s * 0.25 + 0.25, s * 0.35)), MARBLE])
		marble.append([Transform3D(Basis().scaled(Vector3(s * 1.25, 0.5, s * 0.95)), c + Vector3(0, s * 0.5 + 0.5, 0)), MARBLE])
		gold.append([Transform3D(Basis().scaled(Vector3(s * 0.4, s * 0.4, s * 0.4)), c + Vector3(0, s * 0.5 + 1.2, 0)), GOLD])
	var beams := []
	for i in 7:
		var bp := Vector3(rng.randf_range(10, cols - 10), 30.0, rng.randf_range(4, rows - 4))
		beams.append([Transform3D(Basis().scaled(Vector3(2.5, 60.0, 2.5)), bp), Color(1.0, 0.95, 0.75, 0.12)])
	# a giant golden gate far behind each base
	for sd in [-1, 1]:
		var gc := Vector3(cols / 2.0 + sd * (cols / 2.0 + 30.0), 0, rows / 2.0)
		for k in [-1, 1]:
			pillars.append([Transform3D(Basis().scaled(Vector3(3.0, 26.0, 3.0)), gc + Vector3(0, 9.0, k * 9.0)), MARBLE])
			gold.append([Transform3D(Basis().scaled(Vector3(4.0, 1.2, 4.0)), gc + Vector3(0, 22.6, k * 9.0)), GOLD])
		for k in 9:   # the arch
			var a2 := PI * k / 8.0
			gold.append([Transform3D(Basis(Vector3(1, 0, 0), a2 - PI / 2.0) * Basis.from_scale(Vector3(1.6, 1.6, 3.8)), gc + Vector3(0, 23.0 + sin(a2) * 8.0, -cos(a2) * 9.0)), GOLD])
		beams.append([Transform3D(Basis().scaled(Vector3(1.0, 26.0, 18.0)), gc + Vector3(0, 9.0, 0)), Color(1.0, 0.92, 0.6, 0.18)])
		cloud.append([Transform3D(Basis().scaled(Vector3(22.0, 6.0, 30.0)), gc + Vector3(0, -3.0, 0)), Color(1, 1, 1)])
	_multi(_box(Vector3.ONE), marble, _vc_mat(0.35))
	_multi(_cyl(0.5, 1.0), pillars, _vc_mat(0.35))
	var gm2 := _vc_mat(0.35)
	gm2.metallic = 0.25
	_multi(_box(Vector3.ONE), gold, gm2)
	var cm := _vc_mat(1.0)
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_sphere(0.5, 0.5), cloud, cm)
	var lm := _vc_mat(0.6)
	lm.emission_enabled = true
	lm.emission = Color(0.6, 0.45, 0.1)
	_multi(_sphere(0.5, 0.5), leaves, lm)
	_multi(_sphere(0.5, 0.5), pinks, _vc_mat(0.6))
	var wm := _mat(Color(1, 1, 1, 0.75))
	wm.vertex_color_use_as_albedo = true
	_multi(_box(Vector3.ONE), water, wm)
	var gm := _glow(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.emission_enabled = false
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)
	var bm := _mat(Color(1, 1, 1, 0.12))
	bm.vertex_color_use_as_albedo = true
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	_multi(_cyl(0.5, 1.0), beams, bm)
	var sea := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(700, 700)
	sea.mesh = pm
	var sm := _mat(Color(1.0, 0.97, 0.9))
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sea.material_override = sm
	sea.position = Vector3(cols / 2.0, -24.0, rows / 2.0)
	world.add_child(sea)


# ---------- GRAND BRIDGE (person's ask: "a map on the bridge") ----------
# A big suspension bridge over the sea. R railing, E land at the ends, F concrete barriers (bases),
# B toll booths, P tower legs, K trucks, C cars, U the broken bus, J jersey barriers.

func _bridge_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	var mid := rows * 4   # pixel row between the two middle lanes
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col := Color(0.2, 0.2, 0.22).lightened(rng.randf() * 0.06)   # asphalt
			if (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:
				col = Color(0.52, 0.52, 0.5).darkened(rng.randf() * 0.1)   # concrete base
				if x % 32 == 0 or y % 32 == 0:
					col = col.darkened(0.2)
			elif t.x == 0 or t.x == cols - 1:
				col = Color(0.35, 0.45, 0.25)
			elif absi(y - mid) == 2 and t.x > 11 and t.x < cols - 12:
				col = Color(0.95, 0.75, 0.1)   # double yellow line in the middle
			elif (y == 11 * 8 or y == (rows - 11) * 8 or y == 32 * 8) and (x / 12) % 2 == 0 and t.x > 11 and t.x < cols - 12:
				col = Color(0.9, 0.9, 0.88)   # dashed lane lines
			elif (y == 12 or y == rows * 8 - 12) and t.x > 0 and t.x < cols - 1:
				col = Color(0.9, 0.9, 0.88)   # edge lines
			elif (t.x == 12 or t.x == cols - 13) and (y / 6) % 2 == 0 and (t.y < 14 or t.y > rows - 15):
				col = Color(0.9, 0.9, 0.88)   # toll plaza stop line
			img.set_pixel(x, y, col)


func _seg(a: Vector3, b: Vector3, w: float, c: Color) -> Array:
	var d := b - a
	var x := d.normalized()
	var z := x.cross(Vector3.UP).normalized()
	if z.length() < 0.5:
		z = Vector3.FORWARD
	var y := z.cross(x)
	return [Transform3D(Basis(x * d.length(), y * w, z * w), (a + b) / 2.0), c]


func _build_bridge() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	var solid := []
	var cars := []
	var glass := []
	var glow := []
	var steel := []
	var red := Color(0.72, 0.18, 0.12)
	var car_cols := [Color(0.85, 0.1, 0.1), Color(0.1, 0.3, 0.75), Color(0.92, 0.92, 0.92), Color(0.15, 0.15, 0.16), Color(0.95, 0.75, 0.1), Color(0.3, 0.55, 0.3), Color(0.6, 0.6, 0.65)]
	var legs := []
	for g in _deco_groups("REFBPKCUJ"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"R":   # railing: concrete lip, posts and a steel rail
				solid.append(_rect_item(r, 0.5, Color(0.6, 0.6, 0.58)))
				for x in range(r.position.x, r.end.x, 2):
					steel.append([Transform3D(Basis().scaled(Vector3(0.1, 1.1, 0.1)), Vector3(x + 0.5, 0.55, r.position.y + 0.5)), Color(0.75, 0.76, 0.78)])
				steel.append(_rect_item(r, 0.08, Color(0.8, 0.8, 0.82), 1.1, 0.8))
			"E":   # land at the end of the bridge: a rocky grass bank
				solid.append(_rect_item(r, 2.2, Color(0.35, 0.42, 0.25)))
			"F":   # concrete barrier with red and white stripes
				solid.append(_rect_item(r, 1.2, Color(0.75, 0.75, 0.72), 0.0, 0.1))
				solid.append(_rect_item(r, 0.15, red, 0.9, 0.05))
			"B":   # toll booth: walls, windows, roof and a light
				solid.append(_rect_item(r, 2.4, Color(0.85, 0.85, 0.82), 0.0, 0.3))
				glass.append(_rect_item(r, 1.0, Color(0.5, 0.75, 0.9), 1.0, 0.22))
				solid.append(_rect_item(r, 0.25, Color(0.2, 0.45, 0.7), 2.4, -0.4))
				glow.append(_rect_item(r, 0.1, Color(0.4, 1.0, 0.4), 2.65, 1.4))
			"P":   # tower leg (goes high up)
				steel.append(_rect_item(r, 40.0, red, 0.0, 0.2))
				legs.append(Vector2(r.position.x + r.size.x / 2.0, r.position.y + r.size.y / 2.0))
			"K":   # truck: cab + big cargo box
				var along := r.size.x >= r.size.y
				var c: Color = car_cols[rng.randi() % car_cols.size()]
				var cab := Rect2i(r.position, Vector2i(1, r.size.y)) if along else Rect2i(r.position, Vector2i(r.size.x, 1))
				var box := Rect2i(r.position + (Vector2i(1, 0) if along else Vector2i(0, 1)), r.size - (Vector2i(1, 0) if along else Vector2i(0, 1)))
				cars.append(_rect_item(cab, 2.0, c, 0.3, 0.2))
				glass.append(_rect_item(cab, 0.6, Color(0.3, 0.45, 0.55), 1.4, 0.15))
				cars.append(_rect_item(box, 2.8, Color(0.9, 0.9, 0.88) if rng.randf() < 0.5 else Color(0.8, 0.45, 0.15), 0.4, 0.1))
				cars.append(_rect_item(r, 0.35, Color(0.08, 0.08, 0.08), 0.0, 0.3))   # wheels
			"C":   # car: body, cabin with windows, wheels
				var c: Color = car_cols[rng.randi() % car_cols.size()]
				cars.append(_rect_item(r, 0.65, c, 0.25, 0.15))
				cars.append(_rect_item(r, 0.5, c.darkened(0.1), 0.9, 0.7))
				glass.append(_rect_item(r, 0.42, Color(0.25, 0.35, 0.45), 0.92, 0.6))
				cars.append(_rect_item(r, 0.3, Color(0.06, 0.06, 0.06), 0.0, 0.35))
				glow.append([Transform3D(Basis().scaled(Vector3(0.05, 0.12, 0.2)), Vector3(r.position.x + 0.03, 0.65, r.position.y + 0.25)), Color(1, 0.95, 0.7)])
				glow.append([Transform3D(Basis().scaled(Vector3(0.05, 0.12, 0.2)), Vector3(r.position.x + 0.03, 0.65, r.position.y + 0.75)), Color(1, 0.95, 0.7)])
			"U":   # the broken bus: long yellow body, a row of windows, a flat tyre
				cars.append(_rect_item(r, 2.6, Color(0.95, 0.7, 0.1), 0.35, 0.1))
				glass.append(_rect_item(r, 0.7, Color(0.25, 0.35, 0.45), 1.6, 0.06))
				cars.append(_rect_item(r, 0.12, Color(0.9, 0.9, 0.9), 2.95, 0.2))
				cars.append(_rect_item(r, 0.4, Color(0.06, 0.06, 0.06), 0.0, 0.3))
			"J":   # jersey barrier
				solid.append(_rect_item(r, 0.9, Color(0.68, 0.68, 0.65), 0.0, 0.2))
				solid.append(_rect_item(r, 0.25, Color(0.72, 0.72, 0.7), 0.0, -0.05))
	# towers: an outer leg past each railing, beams across the top and the middle
	var tower_x := {}
	for l in legs:
		tower_x[l.x] = true
	var tops := []
	for tx in tower_x.keys():
		for z in [-2.0, rows + 2.0]:
			steel.append([Transform3D(Basis().scaled(Vector3(2.4, 70.0, 2.4)), Vector3(tx, 5.0, z)), red])   # outer leg, down into the sea
		for hy in [18.0, 39.0]:
			steel.append([Transform3D(Basis().scaled(Vector3(2.0, 2.2, rows + 6.0)), Vector3(tx, hy, rows / 2.0)), red])
		steel.append([Transform3D(Basis().scaled(Vector3(3.0, 1.2, 3.0)), Vector3(tx, 40.6, -2.0)), red.darkened(0.2)])
		steel.append([Transform3D(Basis().scaled(Vector3(3.0, 1.2, 3.0)), Vector3(tx, 40.6, rows + 2.0)), red.darkened(0.2)])
		glow.append([Transform3D(Basis().scaled(Vector3(0.5, 0.5, 0.5)), Vector3(tx, 41.5, -2.0)), Color(1, 0.2, 0.2)])
		glow.append([Transform3D(Basis().scaled(Vector3(0.5, 0.5, 0.5)), Vector3(tx, 41.5, rows + 2.0)), Color(1, 0.2, 0.2)])
		tops.append(tx)
	tops.sort()
	# main cables: from the land, over both tower tops, sagging in between; hangers down to the deck edge
	var cable := Color(0.85, 0.3, 0.2)
	for z in [-2.0, rows + 2.0]:
		var pts := []
		var xs := [-12.0]
		xs.append_array(tops)
		xs.append(cols + 12.0)
		for i in xs.size() - 1:
			var a: float = xs[i]
			var b: float = xs[i + 1]
			var ha := 3.0 if i == 0 else 40.0
			var hb := 3.0 if i == xs.size() - 2 else 40.0
			var low := maxf(ha, hb) * 0.55 if (i == 0 or i == xs.size() - 2) else 4.0
			for k in 16:
				var f := k / 16.0
				var lin := lerpf(ha, hb, f)
				var sag := 4.0 * f * (1.0 - f) * (lerpf(ha, hb, 0.5) - low)
				pts.append(Vector3(lerpf(a, b, f), lin - sag, z))
		pts.append(Vector3(xs[-1], 3.0, z))
		for i in pts.size() - 1:
			steel.append(_seg(pts[i], pts[i + 1], 0.45, cable))
			if i % 2 == 0 and pts[i].y > 2.5 and pts[i].x > -1 and pts[i].x < cols + 1:
				steel.append([Transform3D(Basis().scaled(Vector3(0.06, pts[i].y - 0.5, 0.06)), Vector3(pts[i].x, (pts[i].y + 0.5) / 2.0, z)), Color(0.75, 0.75, 0.78)])
		# deck edge girder under the road
		steel.append([Transform3D(Basis().scaled(Vector3(cols, 3.0, 1.2)), Vector3(cols / 2.0, -1.5, -0.6 if z < 0 else rows + 0.6)), red.darkened(0.15)])
	solid.append([Transform3D(Basis().scaled(Vector3(cols, 1.0, rows + 4.0)), Vector3(cols / 2.0, -0.55, rows / 2.0)), Color(0.4, 0.4, 0.42)])   # deck slab
	# street lamps on the railings
	for x in range(6, cols - 5, 10):
		for side in [0, 1]:
			var z := 0.5 if side == 0 else rows - 0.5
			var inward := 0.6 if side == 0 else -0.6
			steel.append([Transform3D(Basis().scaled(Vector3(0.14, 5.0, 0.14)), Vector3(x, 2.5, z)), Color(0.55, 0.57, 0.6)])
			steel.append([Transform3D(Basis().scaled(Vector3(0.12, 0.12, 1.2)), Vector3(x, 5.0, z + inward / 2.0)), Color(0.55, 0.57, 0.6)])
			glow.append([Transform3D(Basis().scaled(Vector3(0.35, 0.12, 0.5)), Vector3(x, 4.9, z + inward)), Color(1.0, 0.92, 0.7)])
	# far away: hills at both ends and a city skyline on one bank
	var outside := []
	for side in [0, 1]:
		var x0 := -20.0 if side == 0 else cols + 20.0
		outside.append([Transform3D(Basis().scaled(Vector3(40.0, 8.0, rows + 120.0)), Vector3(x0, 1.0, rows / 2.0)), Color(0.32, 0.45, 0.26)])
		outside.append([Transform3D(Basis().scaled(Vector3(30.0, 10.0, 40.0)), Vector3(x0 + (-14.0 if side == 0 else 14.0), 4.0, rows / 2.0 + 45.0)), Color(0.3, 0.42, 0.25)])
	for i in 18:
		var h := rng.randf_range(15.0, 55.0)
		outside.append([Transform3D(Basis().scaled(Vector3(rng.randf_range(6, 10), h, rng.randf_range(6, 10))), Vector3(cols + 25.0 + rng.randf_range(0, 30), h / 2.0, rows / 2.0 - 60.0 + i * 7.0)), Color(0.55, 0.6, 0.68).darkened(rng.randf() * 0.3)])
	var sea_boats := []
	for i in 5:
		var bx := rng.randf_range(0, cols)
		var bz := (-40.0 if i % 2 == 0 else rows + 40.0) + rng.randf_range(-15, 15)
		sea_boats.append([Transform3D(Basis().scaled(Vector3(6.0, 1.5, 2.2)), Vector3(bx, -27.5, bz)), Color(0.9, 0.9, 0.9)])
		sea_boats.append([Transform3D(Basis().scaled(Vector3(2.5, 1.5, 1.6)), Vector3(bx - 0.8, -26.0, bz)), Color(0.2, 0.35, 0.6)])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.85))
	_multi(_box(Vector3.ONE), cars, _vc_mat(0.35))
	_multi(_box(Vector3.ONE), steel, _vc_mat(0.45))
	_multi(_box(Vector3.ONE), outside, _vc_mat(0.9))
	_multi(_box(Vector3.ONE), sea_boats, _vc_mat(0.5))
	var gl := _vc_mat(0.1)
	gl.metallic = 0.6
	_multi(_box(Vector3.ONE), glass, gl)
	var gm := _mat(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)
	# the sea far below
	var water := MeshInstance3D.new()
	var wp := PlaneMesh.new()
	wp.size = Vector2(cols + 400, rows + 400)
	water.mesh = wp
	var wm := _mat(Color(0.1, 0.32, 0.45))
	wm.metallic = 0.4
	wm.roughness = 0.12
	water.material_override = wm
	water.position = Vector3(cols / 2.0, -28.0, rows / 2.0)
	world.add_child(water)


# ---------- CABLE CAR ISLANDS (person's ask): blue island, red island, cable cars over the sea ----------
# ~ sea (a hole in the floor, water below), W cliff edge, F wooden fence (bases), S station walls,
# H houses, T palm trees, K rocks, L lighthouse.

func _cable_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var ch := _deco(t.x, t.y)
			var col := Color(0.42, 0.62, 0.3).darkened(rng.randf() * 0.15)   # grass
			if ch == "~":
				col = Color(0, 0, 0, 0)   # sea: a hole, the water is below
			elif (t.x <= 10 or t.x >= cols - 11) and t.y >= 14 and t.y <= rows - 15:
				col = Color(0.55, 0.5, 0.42).darkened(rng.randf() * 0.1)   # base: stone tiles
				if x % 16 == 0 or y % 16 == 0:
					col = col.darkened(0.2)
			elif (t.x >= 18 and t.x <= 23 or t.x >= cols - 24 and t.x <= cols - 19) and ((t.y >= 7 and t.y <= 10) or (t.y >= rows - 11 and t.y <= rows - 8)):
				col = Color(0.6, 0.6, 0.62).darkened(rng.randf() * 0.08)   # station platform
				if (t.x == 22 or t.x == cols - 23) and x % 8 == 0:
					col = Color(0.95, 0.8, 0.1)   # yellow line: stand here for the cabin
			else:
				var near_sea := false
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if _deco(t.x + d.x, t.y + d.y) == "~":
						near_sea = true
				if near_sea:
					col = Color(0.88, 0.8, 0.58).darkened(rng.randf() * 0.08)   # sand at the coast
			img.set_pixel(x, y, col)


func _build_cable() -> void:
	var cols: int = game.mcols
	var rows: int = game.mrows
	var rng := RandomNumberGenerator.new()
	rng.seed = 73
	var solid := []
	var leaves := []
	var glow := []
	var steel := []
	for g in _deco_groups("WFSHTKL"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"W":   # cliff edge: rough rocks
				solid.append(_rect_item(r, 1.4, Color(0.45, 0.42, 0.38), 0.0, 0.05))
			"F":   # wooden fence
				solid.append(_rect_item(r, 1.1, Color(0.5, 0.33, 0.18), 0.0, 0.5))
				for x in range(r.position.x, r.end.x):
					for y in range(r.position.y, r.end.y):
						solid.append([Transform3D(Basis().scaled(Vector3(0.18, 1.4, 0.18)), Vector3(x + 0.5, 0.7, y + 0.5)), Color(0.42, 0.27, 0.14)])
			"S":   # station side wall
				solid.append(_rect_item(r, 3.2, Color(0.88, 0.88, 0.85), 0.0, 0.2))
				solid.append(_rect_item(r, 0.25, Color(0.8, 0.15, 0.12), 2.4, 0.1))
			"H":   # beach house: walls, a darker roof, a door, windows
				var c: Color = [Color(0.95, 0.9, 0.75), Color(0.6, 0.8, 0.9), Color(0.95, 0.75, 0.6)][rng.randi() % 3]
				solid.append(_rect_item(r, 2.8, c, 0.0, 0.1))
				solid.append(_rect_item(r, 0.5, Color(0.55, 0.25, 0.15), 2.8, -0.3))
				solid.append(_rect_item(r, 0.4, Color(0.5, 0.22, 0.13), 3.3, 0.8))
				glow.append(_rect_item(r, 0.5, Color(1.0, 0.9, 0.6), 1.3, 0.06))
			"T":   # palm tree: trunk and leaves
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				solid.append([Transform3D(Basis().scaled(Vector3(0.3, 4.0, 0.3)), p + Vector3(0, 2.0, 0)), Color(0.55, 0.4, 0.25)])
				for k in 5:
					var a := k * TAU / 5.0
					var dir := Vector3(cos(a), 0, sin(a))
					leaves.append([Transform3D(Basis(Vector3.UP, -a).rotated(dir.cross(Vector3.UP).normalized(), 0.35) * Basis().scaled(Vector3(1.8, 0.1, 0.5)), p + Vector3(0, 4.0, 0) + dir * 0.8), Color(0.25, 0.6, 0.2)])
			"K":   # rocks
				solid.append(_rect_item(r, 1.2, Color(0.5, 0.5, 0.48), 0.0, 0.1))
				solid.append(_rect_item(r, 0.7, Color(0.45, 0.45, 0.43), 1.2, 0.6))
			"L":   # lighthouse: white and red tower with a light on top
				var p := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
				for k in 5:
					solid.append([Transform3D(Basis().scaled(Vector3(1.6 - k * 0.12, 1.6, 1.6 - k * 0.12)), p + Vector3(0, 0.8 + k * 1.6, 0)), Color(0.95, 0.95, 0.95) if k % 2 == 0 else Color(0.85, 0.15, 0.12)])
				glow.append([Transform3D(Basis().scaled(Vector3(0.9, 0.9, 0.9)), p + Vector3(0, 8.6, 0)), Color(1.0, 0.95, 0.6)])
				solid.append([Transform3D(Basis().scaled(Vector3(1.4, 0.3, 1.4)), p + Vector3(0, 9.2, 0)), Color(0.85, 0.15, 0.12)])
	# cliffs under the coast (the sea is lower than the islands)
	for y in rows:
		for x in cols:
			if _deco(x, y) == "~":
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if _deco(x + d.x, y + d.y) == "~":
					solid.append([Transform3D(Basis().scaled(Vector3(1.0, 3.0, 1.0)), Vector3(x + 0.5, -1.52, y + 0.5)), Color(0.5, 0.45, 0.38)])
					break
	# station roofs, big wheels, cables and towers in the sea
	for line in 2:
		var z: float = game.car_rows()[line]
		for side in [0, 1]:
			var x0 := 18.0 if side == 0 else cols - 24.0
			solid.append([Transform3D(Basis().scaled(Vector3(6.4, 0.35, 6.4)), Vector3(x0 + 3.0, 3.35, z)), Color(0.8, 0.15, 0.12)])
			glow.append([Transform3D(Basis().scaled(Vector3(2.4, 0.5, 0.1)), Vector3(x0 + 3.0, 2.8, z - 3.0 + (0.0 if line == 0 else 6.0))), Color(1.0, 0.95, 0.7)])
			var wx := 23.0 if side == 0 else cols - 23.0
			steel.append([Transform3D(Basis().scaled(Vector3(1.6, 0.2, 1.6)), Vector3(wx, 4.55, z)), Color(0.3, 0.3, 0.33)])   # bull wheel
		for zz in [z - 0.3, z + 0.3]:   # two steel cables over the sea
			steel.append([Transform3D(Basis().scaled(Vector3(cols - 46.0, 0.06, 0.06)), Vector3(cols / 2.0, 4.6, zz)), Color(0.2, 0.2, 0.22)])
		for tx in [cols / 2.0 - 9.0, cols / 2.0 + 9.0]:
			steel.append([Transform3D(Basis().scaled(Vector3(0.7, 9.5, 0.7)), Vector3(tx, 0.3, z - 1.2)), Color(0.75, 0.75, 0.78)])
			steel.append([Transform3D(Basis().scaled(Vector3(0.7, 9.5, 0.7)), Vector3(tx, 0.3, z + 1.2)), Color(0.75, 0.75, 0.78)])
			steel.append([Transform3D(Basis().scaled(Vector3(0.6, 0.4, 3.2)), Vector3(tx, 5.0, z)), Color(0.75, 0.75, 0.78)])
			solid.append([Transform3D(Basis().scaled(Vector3(2.4, 1.0, 4.0)), Vector3(tx, -2.4, z)), Color(0.5, 0.5, 0.5)])
	# boats and small rocks in the sea
	for i in 6:
		var bx := rng.randf_range(28.0, cols - 28.0)
		var bz := rng.randf_range(14.0, rows - 14.0)
		solid.append([Transform3D(Basis().scaled(Vector3(3.0, 0.8, 1.2)), Vector3(bx, -2.2, bz)), Color(0.95, 0.95, 0.95)])
		solid.append([Transform3D(Basis().scaled(Vector3(0.08, 2.5, 0.08)), Vector3(bx, -0.6, bz)), Color(0.6, 0.45, 0.3)])
		leaves.append([Transform3D(Basis().scaled(Vector3(1.2, 1.8, 0.05)), Vector3(bx + 0.6, -0.4, bz)), Color(0.95, 0.95, 0.9)])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.85))
	_multi(_box(Vector3.ONE), leaves, _vc_mat(0.8))
	_multi(_box(Vector3.ONE), steel, _vc_mat(0.4))
	var gm := _mat(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)
	# the cabins (moved every frame)
	for line in 2:
		var cab := Node3D.new()
		var red := _mat(Color(0.85, 0.15, 0.12))
		var white := _mat(Color(0.95, 0.95, 0.92))
		var glass := _mat(Color(0.6, 0.85, 1.0, 0.22))
		var parts := [
			[Vector3(2.8, 0.14, 2.8), Vector3(0, 0.07, 0), red],
			[Vector3(3.0, 0.25, 3.0), Vector3(0, 2.6, 0), red],
			[Vector3(2.8, 0.22, 0.06), Vector3(0, 0.25, -1.37), white],
			[Vector3(2.8, 0.22, 0.06), Vector3(0, 0.25, 1.37), white],
			[Vector3(0.06, 0.22, 2.8), Vector3(-1.37, 0.25, 0), white],
			[Vector3(0.06, 0.22, 2.8), Vector3(1.37, 0.25, 0), white],
			[Vector3(0.12, 0.25, 0.12), Vector3(0, 2.85, 0), white],
			[Vector3(0.14, 1.9, 0.14), Vector3(0, 3.65, 0), _mat(Color(0.3, 0.3, 0.33))],
			[Vector3(0.9, 0.3, 0.4), Vector3(0, 4.62, 0), _mat(Color(0.3, 0.3, 0.33))],
		]
		for sx in [-1, 1]:
			for sz in [-1, 1]:
				parts.append([Vector3(0.12, 2.5, 0.12), Vector3(sx * 1.35, 1.3, sz * 1.35), white])
		parts.append([Vector3(2.8, 2.1, 0.04), Vector3(0, 1.45, -1.38), glass])
		parts.append([Vector3(2.8, 2.1, 0.04), Vector3(0, 1.45, 1.38), glass])
		parts.append([Vector3(0.04, 2.1, 2.8), Vector3(-1.38, 1.45, 0), glass])
		parts.append([Vector3(0.04, 2.1, 2.8), Vector3(1.38, 1.45, 0), glass])
		for pt in parts:
			var mi := MeshInstance3D.new()
			mi.mesh = _box(pt[0])
			mi.position = pt[1]
			mi.material_override = pt[2]
			cab.add_child(mi)
		world.add_child(cab)
		car_nodes.append(cab)
	# the sea
	var water := MeshInstance3D.new()
	var wp := PlaneMesh.new()
	wp.size = Vector2(cols + 400, rows + 400)
	water.mesh = wp
	var wm := _mat(Color(0.1, 0.45, 0.6))
	wm.metallic = 0.35
	wm.roughness = 0.1
	water.material_override = wm
	water.position = Vector3(cols / 2.0, -2.6, rows / 2.0)
	world.add_child(water)


# ---------- SWORDSMAN TOURNAMENT MAP: 9 rooms, each corner room in the style of a random map ----------
# W stone walls between rooms, X gardens (unused rooms), O cover blocks (look depends on the room).
const G_STYLE := {
	"Japan Town": [Color(0.55, 0.42, 0.3), Color(0.92, 0.88, 0.78), Color(0.35, 0.25, 0.3), Color(1.0, 0.7, 0.8)],
	"Jungle": [Color(0.3, 0.45, 0.22), Color(0.4, 0.42, 0.35), Color(0.2, 0.45, 0.18), Color(0.3, 0.6, 0.25)],
	"Industrial Port": [Color(0.5, 0.5, 0.48), Color(0.75, 0.2, 0.15), Color(0.15, 0.4, 0.7), Color(0.95, 0.75, 0.1)],
	"Crystal Cave": [Color(0.22, 0.2, 0.22), Color(0.32, 0.3, 0.33), Color(0.25, 0.23, 0.26), Color(0.4, 0.85, 1.0)],
	"Lunar New Year": [Color(0.4, 0.16, 0.11), Color(0.75, 0.12, 0.1), Color(0.95, 0.75, 0.25), Color(1.0, 0.3, 0.2)],
	"Village": [Color(0.5, 0.4, 0.28), Color(0.85, 0.75, 0.4), Color(0.45, 0.3, 0.18), Color(0.95, 0.85, 0.5)],
	"Roman Arena": [Color(0.78, 0.7, 0.52), Color(0.85, 0.8, 0.7), Color(0.7, 0.62, 0.5), Color(0.95, 0.85, 0.4)],
}


func _g_room_at(x: int, y: int) -> int:
	for i in 9:
		if game.g_room(i).has_point(Vector2i(x, y)):
			return i
	return -1


func _gaunt_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 81
	var room_of := {}
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			if not room_of.has(t):
				room_of[t] = _g_room_at(t.x, t.y)
			var ri: int = room_of[t]
			var col := Color(0.45, 0.44, 0.42)
			if ri >= 0 and game.g_themes[ri] != "":
				col = G_STYLE[game.g_themes[ri]][0]
				if game.g_themes[ri] == "Roman Arena" and (x % 32 == 0 or y % 32 == 0):
					col = col.darkened(0.12)
				elif game.g_themes[ri] == "Japan Town" and x % 8 == 0:
					col = col.darkened(0.2)   # wooden planks
				elif game.g_themes[ri] == "Industrial Port" and (x % 64 == 0 or y % 64 == 0):
					col = col.darkened(0.25)
			elif ri >= 0:
				col = Color(0.35, 0.55, 0.28)   # garden grass
			img.set_pixel(x, y, col.darkened(rng.randf() * 0.1))


func _build_gauntlet() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 83
	var solid := []
	var glow := []
	var leaves := []
	for g in _deco_groups("WXO"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		match ch:
			"W":   # stone walls between the rooms, a gold line on top
				solid.append(_rect_item(r, 3.6, Color(0.6, 0.58, 0.54)))
				solid.append(_rect_item(r, 0.15, Color(0.85, 0.7, 0.3), 3.6, -0.05))
			"X":   # garden (no fight here): grass, hedges and trees
				solid.append(_rect_item(r, 0.5, Color(0.3, 0.5, 0.25)))
				for k in 10:
					var p := Vector3(r.position.x + rng.randf_range(2, r.size.x - 2), 0.5, r.position.y + rng.randf_range(2, r.size.y - 2))
					solid.append([Transform3D(Basis().scaled(Vector3(0.4, 3.0, 0.4)), p + Vector3(0, 1.5, 0)), Color(0.45, 0.3, 0.2)])
					leaves.append([Transform3D(Basis().scaled(Vector3(2.4, 2.0, 2.4)), p + Vector3(0, 3.6, 0)), Color(0.25, 0.5, 0.2)])
			"O":   # cover, in the style of the room
				var th: String = game.g_themes[_g_room_at(r.position.x, r.position.y)]
				var st: Array = G_STYLE.get(th, G_STYLE["Roman Arena"])
				match th:
					"Japan Town":   # small house with a dark roof, cherry tree on top corner
						solid.append(_rect_item(r, 2.2, st[1], 0.0, 0.1))
						solid.append(_rect_item(r, 0.35, st[2], 2.2, -0.3))
						leaves.append([Transform3D(Basis().scaled(Vector3(1.4, 1.0, 1.4)), Vector3(r.position.x + 0.5, 3.0, r.position.y + 0.5)), st[3]])
					"Jungle":   # mossy rock with a bush
						solid.append(_rect_item(r, 1.5, st[1], 0.0, 0.05))
						leaves.append(_rect_item(r, 0.9, st[3], 1.5, 0.2))
					"Industrial Port":   # shipping container
						var c: Color = [st[1], st[2], st[3]][rng.randi() % 3]
						solid.append(_rect_item(r, 2.5, c, 0.0, 0.08))
						solid.append(_rect_item(r, 0.1, c.darkened(0.35), 2.5, 0.0))
					"Crystal Cave":   # rock with a glowing crystal
						solid.append(_rect_item(r, 1.8, st[1], 0.0, 0.05))
						glow.append([Transform3D(Basis().scaled(Vector3(0.35, 1.4, 0.35)), Vector3(r.position.x + r.size.x / 2.0, 2.4, r.position.y + r.size.y / 2.0)), st[3]])
					"Lunar New Year":   # red stall with gold trim and a lantern
						solid.append(_rect_item(r, 1.1, st[1], 0.0, 0.1))
						solid.append(_rect_item(r, 0.15, st[2], 1.1, 0.05))
						glow.append([Transform3D(Basis().scaled(Vector3(0.4, 0.5, 0.4)), Vector3(r.position.x + r.size.x / 2.0, 2.2, r.position.y + r.size.y / 2.0)), st[3]])
					"Village":   # hay bales / wooden shed
						solid.append(_rect_item(r, 1.3, st[1], 0.0, 0.1))
						solid.append(_rect_item(r, 0.25, st[2], 1.3, 0.3))
					_:   # Roman Arena: stone pillar blocks
						solid.append(_rect_item(r, 2.8, st[1], 0.0, 0.15))
						solid.append(_rect_item(r, 0.3, st[2], 2.8, -0.05))
	# a big banner over each fight room with its style colour
	for i in 9:
		var th: String = game.g_themes[i]
		if th == "":
			continue
		var r: Rect2i = game.g_room(i)
		var c: Color = G_STYLE[th][3]
		glow.append([Transform3D(Basis().scaled(Vector3(r.size.x - 2.0, 0.12, 0.3)), Vector3(r.position.x + r.size.x / 2.0, 3.5, r.position.y + 0.3)), c])
		glow.append([Transform3D(Basis().scaled(Vector3(r.size.x - 2.0, 0.12, 0.3)), Vector3(r.position.x + r.size.x / 2.0, 3.5, r.end.y - 0.3)), c])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.8))
	_multi(_box(Vector3.ONE), leaves, _vc_mat(0.85))
	var gm := _mat(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_multi(_box(Vector3.ONE), glow, gm)



## THANATOS's soul orbs: glowing red balls that float up, then fly into him.
var soul_pool := []


func _refresh_souls() -> void:
	var ss: Array = game.souls
	while soul_pool.size() < ss.size():
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.16
		sm.height = 0.32
		mi.mesh = sm
		mi.material_override = _glow(Color(1.0, 0.15, 0.1))
		var halo := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 0.3
		hm.height = 0.6
		halo.mesh = hm
		var hmat := StandardMaterial3D.new()
		hmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		hmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hmat.albedo_color = Color(1.0, 0.2, 0.1, 0.3)
		halo.material_override = hmat
		mi.add_child(halo)
		world.add_child(mi)
		soul_pool.append(mi)
	for i in soul_pool.size():
		var mi: MeshInstance3D = soul_pool[i]
		mi.visible = i < ss.size()
		if mi.visible:
			var s: Array = ss[i]
			var up: float = minf(float(s[2]) / 0.4, 1.0) * 0.6
			mi.position = _to3(s[0], 0.7 + up + 0.08 * sin(Time.get_ticks_msec() / 120.0 + i))



## The muzzle flash at the front of the gun in your hands.
func _vm_flash(on: bool) -> void:
	if vm_flash == null or not is_instance_valid(vm_flash) or vm_flash.get_parent() != vm_model:
		vm_flash = MeshInstance3D.new()
		var qm := SphereMesh.new()
		qm.radius = 0.045
		qm.height = 0.09
		qm.radial_segments = 6
		qm.rings = 3
		vm_flash.mesh = qm
		vm_flash.material_override = _glow(Color(1.0, 0.85, 0.4))
		var lo := 0.0
		for m in vm_model.get_children():
			if m is MeshInstance3D and m.mesh:
				lo = minf(lo, (m.transform * m.mesh.get_aabb()).position.z)
		vm_flash.position = Vector3(0, 0.05, lo - 0.04)
		vm_model.add_child(vm_flash)
	vm_flash.visible = on
	if on:
		vm_flash.scale = Vector3(1.0, 1.0, 1.6) * randf_range(0.8, 1.4)
		vm_flash.rotation.z = randf() * TAU


## A magazine for the reload animation (falls out, a new one goes in).
func _vm_mag() -> Node3D:
	if vm_magn == null or not is_instance_valid(vm_magn) or vm_magn.get_parent() != vm_model:
		vm_magn = MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.028, 0.09, 0.045)
		vm_magn.mesh = bm
		vm_magn.material_override = _mat(Color(0.16, 0.17, 0.19))
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for m in vm_model.get_children():
			if m is MeshInstance3D and m.mesh:
				var ab: AABB = m.transform * m.mesh.get_aabb()
				lo = lo.min(ab.position)
				hi = hi.max(ab.end)
		vm_mag_home = Vector3(0, lo.y + (hi.y - lo.y) * 0.3, lo.z + (hi.z - lo.z) * 0.62)
		vm_magn.position = vm_mag_home
		vm_model.add_child(vm_magn)
	return vm_magn



## First-person hands: gloves on the gun (right hand on the grip, left hand under the front)
## or one hand on the knife handle, with sleeves going back toward the camera.
## They are children of the gun model, so they move with every animation.
func _ease_in(x: float) -> float:
	return x * x * x


func _ease_out(x: float) -> float:
	return 1.0 - pow(1.0 - x, 3.0)


func _vm_hands(g: Node3D, gid: String, scy := false, kat := false) -> void:
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for m in g.get_children():
		if m is MeshInstance3D and m.mesh:
			var ab: AABB = m.transform * m.mesh.get_aabb()
			lo = lo.min(ab.position)
			hi = hi.max(ab.end)
	var L: float = hi.z - lo.z
	var H: float = hi.y - lo.y
	var glove := _mat(Color(0.13, 0.13, 0.15))
	var sleeve := _mat(Color(0.2, 0.24, 0.3))
	var cuff := _mat(Color(0.75, 0.55, 0.4))
	vm_hk = 0.8 / SCY_SCALE if scy else 1.0
	if scy:   # both hands on the shaft, arms back to the camera (turned into the scythe's own space)
		var inv: Basis = Basis.from_euler(SCY_ROT).inverse()
		_vm_hand(g, Vector3(0, 0, 0.04), inv * Vector3(0.08, -0.32, 0.36) / SCY_SCALE, glove, sleeve, cuff, 0.0)
		_vm_hand(g, Vector3(0, 0.006, -0.3), inv * Vector3(-0.24, -0.3, 0.42) / SCY_SCALE, glove, sleeve, cuff, 1.0)
		return
	if kat:   # BONEFORGE KATANA (person): both hands on the grip, right in front, left behind it
		var inv2: Basis = Basis.from_euler(KAT_ROT).inverse()
		_vm_hand(g, Vector3(0, 0, 0.01), inv2 * Vector3(0.1, -0.3, 0.36) / 0.8, glove, sleeve, cuff, 0.0)
		_vm_hand(g, Vector3(0, 0, 0.09), inv2 * Vector3(-0.14, -0.3, 0.4) / 0.8, glove, sleeve, cuff, 1.0)
		return
	if gid == "knife" or gid == "sword":
		var hp := Vector3(0, lo.y + H * 0.45, hi.z - minf(L * 0.12, 0.05))
		_vm_hand(g, hp, Vector3(0.05, -0.32, 0.38), glove, sleeve, cuff, 0.0)
		return
	var grip := Vector3(0.0, lo.y + H * 0.28, lo.z + L * 0.74)
	var front := Vector3(-0.005, lo.y + H * 0.42, lo.z + L * (0.4 if L > 0.45 else 0.55))
	_vm_hand(g, grip, Vector3(0.06, -0.3, 0.4), glove, sleeve, cuff, 0.0)
	if L > 0.3:   # long guns: the left hand holds the front
		_vm_hand(g, front, Vector3(-0.22, -0.3, 0.42), glove, sleeve, cuff, 1.0)
	else:   # pistols: the left hand cups under the right one
		_vm_hand(g, grip + Vector3(-0.03, -0.02, -0.015), Vector3(-0.2, -0.3, 0.38), glove, sleeve, cuff, 1.0)


func _vm_hand(g: Node3D, p: Vector3, arm: Vector3, glove: Material, sleeve: Material, cuff: Material, left: float) -> void:
	# the fist around the gun
	var fist := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.042, 0.046, 0.05) * vm_hk
	fist.mesh = bm
	fist.material_override = glove
	fist.position = p
	g.add_child(fist)
	var thumb := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(0.016, 0.016, 0.04) * vm_hk
	thumb.mesh = tm
	thumb.material_override = glove
	thumb.position = p + Vector3(0.022 * (1.0 - 2.0 * left), 0.022, -0.018) * vm_hk
	g.add_child(thumb)
	# wrist + sleeve going back to the camera
	var w: Vector3 = p + arm * 0.18
	_vm_limb(g, p + arm * 0.06, w, 0.022 * vm_hk, cuff)
	_vm_limb(g, w, p + arm, 0.034 * vm_hk, sleeve)


func _vm_limb(g: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r * 1.15
	cm.height = a.distance_to(b)
	cm.radial_segments = 8
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = m
	var d: Vector3 = (b - a).normalized()
	var up := Vector3.UP
	var x: Vector3 = up.cross(d)
	if x.length() < 0.01:
		x = Vector3.RIGHT
	x = x.normalized()
	var z: Vector3 = x.cross(d).normalized()
	mi.transform = Transform3D(Basis(x, d, z), (a + b) * 0.5)
	g.add_child(mi)


# ---------- STORM FLAG 3D: the flag, planting / pulling animations, the lightning and its ring ----------
var sf_root: Node3D = null
var sf_cloth: MeshInstance3D
var sf_tip: OmniLight3D
var sf_bolt: Node3D
var sf_bolt_light: OmniLight3D
var sf_ringm: MeshInstance3D
var sf_ring2: MeshInstance3D
var sf_rig: Node3D = null     # first person: my hands on the pole
var sf_rig_pole: Node3D
var sf_dust: CPUParticles3D
var sf_dust_done := false
var sf_bolt_pts := []


func _sf_flag_parts(parent: Node3D, h: float) -> MeshInstance3D:
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.78, 0.8, 0.85)
	steel.metallic = 0.85
	steel.roughness = 0.25
	var pole := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 0.028
	pc.bottom_radius = 0.034
	pc.height = h
	pc.radial_segments = 10
	pole.mesh = pc
	pole.position.y = h / 2.0
	pole.material_override = steel
	parent.add_child(pole)
	var spike := MeshInstance3D.new()   # the pointed foot that goes into the ground
	var sc := CylinderMesh.new()
	sc.top_radius = 0.034
	sc.bottom_radius = 0.0
	sc.height = 0.18
	spike.mesh = sc
	spike.position.y = -0.09
	spike.material_override = steel
	parent.add_child(spike)
	var tip := MeshInstance3D.new()   # glowing storm orb on top
	var sm := SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.14
	tip.mesh = sm
	tip.position.y = h + 0.05
	tip.material_override = _glow(Color(0.55, 0.85, 1.0))
	parent.add_child(tip)
	var cloth := MeshInstance3D.new()
	var cb := BoxMesh.new()
	cb.size = Vector3(0.75, 0.46, 0.025)
	cloth.mesh = cb
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(1.0, 0.78, 0.22)
	cm.emission_enabled = true
	cm.emission = Color(1.0, 0.7, 0.15)
	cm.emission_energy_multiplier = 0.6
	cloth.material_override = cm
	parent.add_child(cloth)
	# a white lightning mark on the cloth
	for k in 3:
		var z := MeshInstance3D.new()
		var zb := BoxMesh.new()
		zb.size = Vector3(0.05, 0.2, 0.03)
		z.mesh = zb
		z.material_override = _glow(Color(0.9, 0.97, 1.0))
		z.position = Vector3(-0.08 + k * 0.08, 0.1 - k * 0.1, 0.0)
		z.rotation.z = 0.5 if k != 1 else -0.5
		cloth.add_child(z)
	return cloth


func _sf_build() -> void:
	sf_root = Node3D.new()
	world.add_child(sf_root)
	sf_cloth = _sf_flag_parts(sf_root, 2.6)
	sf_tip = OmniLight3D.new()
	sf_tip.light_color = Color(0.55, 0.8, 1.0)
	sf_tip.omni_range = 7.0
	sf_tip.light_energy = 0.0
	sf_tip.position.y = 2.7
	sf_root.add_child(sf_tip)
	# the lightning bolt: jagged glowing pieces from the sky to the flag
	sf_bolt = Node3D.new()
	world.add_child(sf_bolt)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.92, 0.97, 1.0)
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var p := Vector3(0, 45, 0)
	for i in 10:
		var q := Vector3(randf_range(-1.6, 1.6), 45.0 * (1.0 - (i + 1) / 10.0), randf_range(-1.6, 1.6)) if i < 9 else Vector3(0, 2.6, 0)
		var seg := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.16
		cm.bottom_radius = 0.16
		cm.height = p.distance_to(q)
		cm.radial_segments = 6
		cm.rings = 1
		seg.mesh = cm
		seg.material_override = bm
		sf_bolt.add_child(seg)
		seg.position = (p + q) / 2.0
		var up := (q - p).normalized()
		seg.basis = _basis_y(up)
		p = q
	sf_bolt_light = OmniLight3D.new()
	sf_bolt_light.light_color = Color(0.7, 0.85, 1.0)
	sf_bolt_light.omni_range = 40.0
	sf_bolt_light.light_energy = 0.0
	sf_bolt_light.position.y = 6.0
	sf_bolt.add_child(sf_bolt_light)
	sf_bolt.visible = false
	# the electric ring that spreads out
	var rm := StandardMaterial3D.new()   # bright electric blue, no shading (it glows in the dark storm)
	rm.albedo_color = Color(0.55, 0.9, 1.0)
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sf_ringm = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.86
	tm.outer_radius = 1.0
	tm.rings = 64
	tm.ring_segments = 6
	sf_ringm.mesh = tm
	sf_ringm.material_override = rm
	world.add_child(sf_ringm)
	sf_ringm.visible = false
	sf_ring2 = MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 1.0
	dm.bottom_radius = 1.0
	dm.height = 0.02
	dm.radial_segments = 48
	sf_ring2.mesh = dm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.45, 0.8, 1.0, 0.3)
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	sf_ring2.material_override = fm
	world.add_child(sf_ring2)
	sf_ring2.visible = false


func _basis_y(up: Vector3) -> Basis:
	var x := up.cross(Vector3.FORWARD)
	if x.length() < 0.01:
		x = Vector3.RIGHT
	x = x.normalized()
	var z := x.cross(up).normalized()
	return Basis(x, up, z)


## First person: two gloved hands holding a flag pole in front of the camera.
func _sf_build_rig() -> void:
	sf_rig = Node3D.new()
	sf_rig.scale = Vector3.ONE * 0.55
	cam.add_child(sf_rig)
	sf_rig_pole = Node3D.new()
	sf_rig.add_child(sf_rig_pole)
	var cl := _sf_flag_parts(sf_rig_pole, 1.5)
	cl.position = Vector3(0.39, 1.25, 0)
	cl.scale = Vector3(0.7, 0.7, 0.7)
	var glove := _mat(Color(0.13, 0.13, 0.15))
	var sleeve := _mat(Color(0.2, 0.24, 0.3))
	var cuff := _mat(Color(0.35, 0.33, 0.3))
	vm_hk = 1.2
	# right hand high on the pole, left hand lower; arms go back and down to the camera
	_vm_hand(sf_rig_pole, Vector3(0.0, 0.78, 0.0), Vector3(0.34, -0.5, 0.7), glove, sleeve, cuff, 0.0)
	_vm_hand(sf_rig_pole, Vector3(0.0, 0.5, 0.0), Vector3(-0.36, -0.36, 0.7), glove, sleeve, cuff, 1.0)
	vm_hk = 1.0
	sf_dust = CPUParticles3D.new()   # dirt when the pole goes into the ground
	sf_dust.emitting = false
	sf_dust.one_shot = true
	sf_dust.amount = 40
	sf_dust.lifetime = 0.7
	sf_dust.explosiveness = 0.9
	sf_dust.direction = Vector3.UP
	sf_dust.spread = 70.0
	sf_dust.initial_velocity_min = 0.6
	sf_dust.initial_velocity_max = 1.6
	sf_dust.gravity = Vector3(0, -3.0, 0)
	var pm := SphereMesh.new()
	pm.radius = 0.02
	pm.height = 0.04
	sf_dust.mesh = pm
	sf_dust.material_override = _mat(Color(0.55, 0.45, 0.32))
	sf_rig.add_child(sf_dust)


## Visible blue walls (person: "not a fan of invisible walls"): the buy-time spawn barrier
## around each base, and the line defenders can't pass during the round.
var sf_walls := []        # [ring team 0, ring team 1, defender wall]


func _sf_wall_mat(a: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.3, 0.65, 1.0, a)
	return m


func _sf_walls_tick() -> void:
	if sf_walls.is_empty():
		var h := 3.2
		for k in 2:   # round wall around each spawn
			var ring := Node3D.new()
			var cyl := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			var r: float = game.SF_BARRIER / TILE
			cm.top_radius = r
			cm.bottom_radius = r
			cm.height = h
			cm.cap_top = false
			cm.cap_bottom = false
			cm.radial_segments = 48
			cyl.mesh = cm
			cyl.position.y = h / 2.0
			cyl.material_override = _sf_wall_mat(0.22)
			cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ring.add_child(cyl)
			for y in [0.05, h]:   # bright edges
				var e := MeshInstance3D.new()
				var tm := TorusMesh.new()
				tm.inner_radius = r - 0.04
				tm.outer_radius = r + 0.04
				tm.rings = 48
				e.mesh = tm
				e.position.y = y
				e.material_override = _sf_wall_mat(0.8)
				ring.add_child(e)
			world.add_child(ring)
			sf_walls.append(ring)
		var wall := Node3D.new()   # defenders' line: a long glowing sheet across the map
		var len: float = game.mrows
		var pl := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.05, h, len)
		pl.mesh = bm
		pl.position = Vector3(0, h / 2.0, len / 2.0)
		pl.material_override = _sf_wall_mat(0.2)
		pl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wall.add_child(pl)
		for y in [0.05, h]:
			var e := MeshInstance3D.new()
			var eb := BoxMesh.new()
			eb.size = Vector3(0.08, 0.08, len)
			e.mesh = eb
			e.position = Vector3(0, y, len / 2.0)
			e.material_override = _sf_wall_mat(0.8)
			wall.add_child(e)
		world.add_child(wall)
		sf_walls.append(wall)
	var buy: bool = game.sf_phase == "buy"
	for k in 2:
		sf_walls[k].visible = buy and k == game.sf_atk   # defenders are free during buy time
		sf_walls[k].position = _to3(game.base_pos[k])
	var live: bool = buy   # the defenders' barrier in front of the sites: only in buy time (person), gone when the round starts
	sf_walls[2].visible = live
	if live:
		sf_walls[2].position = Vector3(game.sf_defender_line() / TILE, 0, 0)
	var pulse := 0.18 + 0.06 * sin(t * 3.0)
	for w in sf_walls:
		var m: StandardMaterial3D = w.get_child(0).material_override
		m.albedo_color.a = pulse


## Guns lying on the ground (dropped with V or when someone goes down).
var sf_gnodes := {}   # "id@x,y" -> Node3D


func _sf_ground_tick() -> void:
	var want := {}
	for gg in game.sf_ground:
		var key := "%s@%d,%d" % [gg[1], int(gg[0].x), int(gg[0].y)]
		want[key] = gg
		if not sf_gnodes.has(key):
			var n := Node3D.new()
			var m = GunModel.make(gg[1], "default")
			m.rotation = Vector3(0, float(hash(key) % 628) / 100.0, PI / 2)   # lying on its side
			m.position.y = 0.06
			m.scale = Vector3.ONE * 1.3
			n.add_child(m)
			var glow := OmniLight3D.new()
			glow.light_color = Color(1.0, 0.85, 0.4)
			glow.omni_range = 1.6
			glow.light_energy = 0.6
			glow.position.y = 0.4
			n.add_child(glow)
			n.position = _to3(gg[0])
			world.add_child(n)
			sf_gnodes[key] = n
	for key in sf_gnodes.keys():
		if not want.has(key):
			sf_gnodes[key].queue_free()
			sf_gnodes.erase(key)


func _sf_refresh(dt: float) -> void:
	if not game.plant:
		return
	_sf_walls_tick()
	_sf_ground_tick()
	if sf_root == null:
		_sf_build()
	var me = game._local_unit()
	var eye_u = game.spectate_target()
	if eye_u == null:
		eye_u = me
	var st: String = game.sf_state
	var c = game.sf_carrier_unit()
	sf_root.visible = st != "none" and not (st == "carried" and (c == null or c == eye_u or not c.alive))
	if st == "planted" and eye_u == me and me != null and me.alive and me.plant_t > 0:
		sf_root.visible = false   # I'm pulling it: my hands hold it (first person)
	sf_root.rotation = Vector3.ZERO
	sf_root.scale = Vector3.ONE
	sf_tip.light_energy = 0.0
	var wave := sin(t * 5.0) * 0.12
	if st == "carried" and c:
		var back: Vector2 = c.global_position - c.aim_dir * 9.0
		if c.plant_t > 0:   # planting: the pole goes down into the ground in front of them
			var k: float = clampf(c.plant_t / game.SF_PLANT_TIME, 0.0, 1.0)
			var e := _ease_in(k)
			sf_root.position = _to3(c.global_position + c.aim_dir * 20.0, 0.9 * (1.0 - e))
			sf_root.scale = Vector3.ONE * 0.6
			sf_cloth.position = Vector3(0.4, 0.55, 0)
		else:   # carried on the back, leaning
			sf_root.position = _to3(back, 0.55)
			sf_root.rotation = Vector3(0, -c.aim_dir.angle(), 0.35)
			sf_root.scale = Vector3.ONE * 0.55
			sf_cloth.position = Vector3(0.4, 2.2, 0)
	elif st == "dropped":   # lying on the ground, glowing
		sf_root.position = _to3(game.sf_pos, 0.06)
		sf_root.rotation = Vector3(0, 0.6, 1.5)
		sf_cloth.position = Vector3(0.4, 2.2, 0)
		sf_tip.light_energy = 0.8 + sin(t * 4.0) * 0.4
	elif st == "planted":
		var pull: float = clampf(game.sf_pull / game.SF_PULL_TIME, 0.0, 1.0)
		var puller := false
		for u in game.units:
			if u.alive and u.team != game.sf_atk and u.plant_t > 0:
				puller = true
		var shake := Vector3(randf_range(-0.03, 0.03), 0, randf_range(-0.03, 0.03)) if puller else Vector3.ZERO
		sf_root.position = _to3(game.sf_pos, pull * 0.9) + shake   # pulled out: it comes up from the ground
		sf_root.rotation = Vector3(shake.z * 2.0, 0, shake.x * 2.0)
		var rise: float = game.sf_rise()
		sf_cloth.position = Vector3(0.4, lerpf(0.35, 2.3, rise), 0)
		var storm: float = game.sf_storm()
		sf_tip.light_energy = 0.6 + storm * (2.0 + sin(t * 30.0) * 1.5)
		wave *= 1.0 + storm * 3.0
	sf_cloth.rotation = Vector3(0, wave, 0)
	# lightning and the ring
	var r: float = game.sf_ring_radius()
	sf_ringm.visible = r >= 0 and game.sf_ring < game.SF_RING_TIME + 0.6
	sf_ring2.visible = sf_ringm.visible
	sf_bolt.visible = game.sf_ring >= 0 and game.sf_ring < 0.7 and fmod(game.sf_ring * 18.0, 1.0) < 0.75   # flickers
	if r >= 0:
		var rm: float = maxf(r / TILE, 0.3)
		var c3 := _to3(game.sf_pos, 0.15)
		sf_ringm.position = c3
		sf_ringm.scale = Vector3(rm, 4.0 + sin(t * 40.0) * 1.5, rm)   # a crackling electric wall
		sf_ringm.rotation.y = t * 3.0
		sf_ring2.position = _to3(game.sf_pos, 0.04)
		sf_ring2.scale = Vector3(rm, 1, rm)
		sf_bolt.position = _to3(game.sf_pos)
		sf_bolt_light.light_energy = 14.0 if sf_bolt.visible else 0.0
	_sf_rig_tick(me, dt)


func _sf_rig_tick(me, dt: float) -> void:
	var hold: bool = me != null and me.alive and me.plant_t <= 0 and Unit.flag_hand and game.spectate_target() == null
	var on: bool = me != null and me.alive and (me.plant_t > 0 or hold) and game.spectate_target() == null
	if not on:
		if sf_rig:
			sf_rig.visible = false
		sf_dust_done = false
		return
	if sf_rig == null:
		_sf_build_rig()
	sf_rig.visible = true
	if hold:   # C: holding the flag up in front of me, swaying as I walk
		var bob: float = sin(t * 6.0) * 0.015 * clampf(me.velocity.length() / 200.0, 0.0, 1.0)
		sf_rig.position = Vector3(0.12, -0.42 + bob, -0.55)
		sf_rig.rotation = Vector3(0.05, 0.0, -0.12 + sin(t * 2.0) * 0.02)
		sf_rig_pole.rotation = Vector3(0, sin(t * 1.5) * 0.08, 0)
		return
	var planting: bool = me.team == game.sf_atk
	if planting:   # push the pole down into the ground: lift, then a strong push, a thud and dirt
		var k: float = clampf(me.plant_t / game.SF_PLANT_TIME, 0.0, 1.0)
		var lift: float = _ease_out(clampf(k / 0.2, 0.0, 1.0))
		var push: float = _ease_in(clampf((k - 0.2) / 0.8, 0.0, 1.0))
		var y := -0.3 + lift * 0.06 - push * 0.42
		var jolt := sin(t * 40.0) * 0.006 * push
		sf_rig.position = Vector3(0.06 + jolt, y, -0.5)
		sf_rig.rotation = Vector3(-0.12 + push * 0.1, 0.0, 0.05)
		sf_rig_pole.rotation = Vector3(0, sin(t * 3.0) * 0.05, 0)
		if k > 0.93 and not sf_dust_done:
			sf_dust_done = true
			sf_dust.position = Vector3(0, -0.05, 0)
			sf_dust.restart()
			sf_dust.emitting = true
	else:   # pull it up out of the ground: tugging, shaking, coming up bit by bit
		var k2: float = clampf(me.plant_t / game.SF_PULL_TIME, 0.0, 1.0)
		var tug: float = absf(sin(t * 7.0)) * 0.035
		var y2 := -0.78 + k2 * 0.42 + tug
		sf_rig.position = Vector3(0.06 + randf_range(-0.004, 0.004), y2, -0.5)
		sf_rig.rotation = Vector3(-0.15 + sin(t * 7.0) * 0.06, 0.0, sin(t * 5.0) * 0.08)
		sf_rig_pole.rotation = Vector3(0, 0, 0)


# ---------- SUMMIT PEAK (person, 2026-12-30): our own snowy mountain map ----------
## Floor: packed snow, stone paving on the sites / prayer hall, the chasm (~) is a dark drop.
func _summit_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col: Color
			if _deco(t.x, t.y) == "~":
				var edge := 0.0   # lighter mist near the rim
				for d in [Vector2i(0, 1), Vector2i(0, -1)]:
					if _deco(t.x + d.x, t.y + d.y) != "~":
						edge = 0.25
				col = Color(0.1, 0.13, 0.22).lerp(Color(0.75, 0.8, 0.9), edge + rng.randf() * 0.08)
			elif (t.x >= 53 and t.x <= 67 and (t.y <= 14 or t.y >= 29)) or (t.x >= 27 and t.x <= 42 and t.y >= 16 and t.y <= 27):
				col = Color(0.62, 0.62, 0.66) if (t.x + t.y) % 2 == 0 else Color(0.56, 0.56, 0.6)
				if x % 8 == 0 or y % 8 == 0:
					col = col.darkened(0.25)
				if rng.randf() < 0.04:
					col = Color(0.93, 0.95, 1.0)   # snow dust on the stones
			else:
				col = Color(0.9, 0.93, 0.98).darkened(rng.randf() * 0.06)
				if rng.randf() < 0.008:
					col = Color(0.55, 0.58, 0.62)   # a pebble
			img.set_pixel(x, y, col)


## SUMMIT PEAK: R grey mountain rock with snow on top (whitewashed monastery walls with a red band
## around the prayer hall), W the outer cliff, H red monastery pillars, X supply crates, S snow banks,
## P snowy pines, ~ the chasm with a rope bridge. Prayer flags over the open areas, snow falling.
func _build_summit() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var solid := []
	var snow := []
	var wood := []
	var flags := []
	var dark := []
	var cols: int = game.mcols
	var rows: int = game.mrows
	var white := Color(0.95, 0.97, 1.0)
	for g in _deco_groups("WRHXSP"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		var cx := r.position.x + r.size.x / 2.0
		var cy := r.position.y + r.size.y / 2.0
		match ch:
			"W":
				solid.append(_rect_item(r, 9.0, Color(0.42, 0.44, 0.5)))
				snow.append(_rect_item(r, 0.5, white, 9.0, -0.2))
			"R":
				var monastery := cx >= 24 and cx <= 57 and cy >= 11 and cy <= 33
				if monastery:
					var h := 5.0 + float(rng.randi_range(0, 2)) * 0.8
					solid.append(_rect_item(r, h, Color(0.93, 0.91, 0.86)))
					solid.append(_rect_item(r, 0.8, Color(0.55, 0.16, 0.12), h - 0.8, -0.1))   # red band
					solid.append(_rect_item(r, 0.25, Color(0.3, 0.22, 0.18), h, -0.2))        # flat roof edge
					solid.append(_rect_item(r, 0.6, Color(0.6, 0.58, 0.55), 0.0, -0.06))     # stone base
					if r.size.x >= 3:
						for wx in range(r.position.x + 1, r.end.x - 1, 3):
							dark.append([Transform3D(Basis().scaled(Vector3(0.8, 1.1, r.size.y + 0.06)), Vector3(wx + 0.5, 2.6, cy)), Color(0.15, 0.1, 0.08)])
				else:
					var h := 5.5 + rng.randf() * 3.5
					var c := Color(0.48, 0.5, 0.56).darkened(rng.randf() * 0.15)
					solid.append(_rect_item(r, h, c))
					snow.append(_rect_item(r, 0.45, white, h, -0.15))
					if r.size.x >= 2 and r.size.y >= 2:   # a rough lump on top
						var lump := Rect2i(r.position + Vector2i(r.size.x / 4, r.size.y / 4), Vector2i(maxi(1, r.size.x / 2), maxi(1, r.size.y / 2)))
						solid.append(_rect_item(lump, 1.4, c.lightened(0.05), h, 0.0))
						snow.append(_rect_item(lump, 0.35, white, h + 1.4, -0.1))
			"H":
				solid.append(_rect_item(r, 4.6, Color(0.6, 0.15, 0.12), 0.0, 0.3))
				solid.append(_rect_item(r, 0.5, Color(0.85, 0.65, 0.25), 4.6, -0.2))   # gold cap
				solid.append(_rect_item(r, 0.4, Color(0.55, 0.53, 0.5), 0.0, -0.15))
			"X":
				for yy in range(r.position.y, r.end.y):
					for xx in range(r.position.x, r.end.x):
						var cw := Color(0.5, 0.36, 0.22).darkened(rng.randf() * 0.15)
						wood.append([Transform3D(Basis().scaled(Vector3(0.94, 1.1, 0.94)), Vector3(xx + 0.5, 0.55, yy + 0.5)), cw])
						snow.append([Transform3D(Basis().scaled(Vector3(0.9, 0.1, 0.9)), Vector3(xx + 0.5, 1.15, yy + 0.5)), white])
						if rng.randf() < 0.4:
							wood.append([Transform3D(Basis(Vector3.UP, rng.randf() * 0.5).scaled(Vector3(0.7, 0.7, 0.7)), Vector3(xx + 0.5, 1.5, yy + 0.5)), cw.lightened(0.1)])
			"S":
				snow.append(_rect_item(r, 1.2, Color(0.9, 0.94, 1.0), 0.0, 0.05))
				snow.append(_rect_item(r, 0.4, white, 1.2, 0.3))
			"P":
				var p := Vector3(r.position.x + 0.5, 0, r.position.y + 0.5)
				wood.append([Transform3D(Basis().scaled(Vector3(0.3, 1.6, 0.3)), p + Vector3(0, 0.8, 0)), Color(0.38, 0.26, 0.16)])
				for k in 4:
					var w := 1.9 - k * 0.4
					flags.append([Transform3D(Basis().scaled(Vector3(w, 1.3, w)), p + Vector3(0, 1.6 + k * 1.0, 0)), Color(0.14, 0.36, 0.24).darkened(rng.randf() * 0.1)])
					snow.append([Transform3D(Basis().scaled(Vector3(w * 0.7, 0.18, w * 0.7)), p + Vector3(0, 1.9 + k * 1.0, 0)), white])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.9))
	_multi(_box(Vector3.ONE), snow, _vc_mat(0.75))
	_multi(_box(Vector3.ONE), wood, _vc_mat(0.85))
	_multi(_box(Vector3.ONE), dark, _vc_mat(0.9))
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.5
	cone.height = 1.0
	cone.radial_segments = 8
	_multi(cone, flags, _vc_mat(0.85))
	# rope bridge: planks, posts and ropes over the chasm
	var bridge := []
	var bx0 := -1
	var bx1 := -1
	var by0 := 999
	var by1 := -1
	for y in rows:
		for x in cols:
			if _deco(x, y) == "." and _deco(x, y - 1) == "~" or _deco(x, y) == "." and _deco(x, y + 1) == "~" or (_deco(x, y) == "." and _deco(x, y - 2) == "~" and _deco(x, y + 2) == "~"):
				if bx0 < 0 or x < bx0: bx0 = x
				bx1 = maxi(bx1, x)
				by0 = mini(by0, y)
				by1 = maxi(by1, y)
	if bx0 >= 0:
		for x in range(bx0, bx1 + 1):
			if _deco(x, by0 - 1) != "~":
				continue
			for k in 2:
				bridge.append([Transform3D(Basis().scaled(Vector3(0.44, 0.12, by1 - by0 + 1.4)), Vector3(x + 0.25 + k * 0.5, 0.06, (by0 + by1 + 1) / 2.0)), Color(0.5, 0.36, 0.22).darkened(rng.randf() * 0.2)])
			if (x - bx0) % 3 == 0:
				for side in [by0 - 0.05, by1 + 1.05]:
					bridge.append([Transform3D(Basis().scaled(Vector3(0.16, 1.3, 0.16)), Vector3(x + 0.5, 0.65, side)), Color(0.36, 0.25, 0.15)])
		for side in [by0 - 0.05, by1 + 1.05]:
			for hgt in [1.2, 0.7]:
				bridge.append([Transform3D(Basis().scaled(Vector3(bx1 - bx0 + 1.0, 0.05, 0.05)), Vector3((bx0 + bx1 + 1) / 2.0, hgt, side)), Color(0.72, 0.62, 0.42)])
	_multi(_box(Vector3.ONE), bridge, _vc_mat(0.9))
	# prayer flags strung over the open areas (5 colours)
	var fcol := [Color(0.2, 0.4, 0.9), Color(0.95, 0.95, 0.95), Color(0.85, 0.15, 0.15), Color(0.15, 0.65, 0.3), Color(0.95, 0.8, 0.15)]
	var lines := [[Vector2(53, 3), Vector2(67, 14)], [Vector2(53, 40), Vector2(67, 29)], [Vector2(9, 13), Vector2(17, 30)],
			[Vector2(57, 18), Vector2(68, 25)], [Vector2(27, 16), Vector2(42, 27)], [Vector2(27, 27), Vector2(42, 16)], [Vector2(45, 3), Vector2(50, 9)]]
	var pf := []
	for ln in lines:
		var a: Vector2 = ln[0]
		var b: Vector2 = ln[1]
		var n := int(a.distance_to(b) / 0.8)
		for i in n:
			var t := (i + 0.5) / float(n)
			var q := a.lerp(b, t)
			var hh := 5.2 - sin(t * PI) * 1.2   # the string sags
			var ang := atan2(b.y - a.y, b.x - a.x)
			pf.append([Transform3D(Basis(Vector3.UP, -ang).scaled(Vector3(0.5, 0.42, 0.04)), Vector3(q.x, hh - 0.22, q.y)), fcol[i % 5]])
	_multi(_box(Vector3.ONE), pf, _vc_mat(0.8))
	# far snowy peaks all around
	var peaks := []
	var caps := []
	for i in 34:
		var ang := i * TAU / 34.0 + rng.randf() * 0.12
		var dist := 75.0 + rng.randf() * 35.0
		var pos := Vector3(cols / 2.0 + cos(ang) * dist, -6.0, rows / 2.0 + sin(ang) * dist * 0.8)
		var hgt := 30.0 + rng.randf() * 30.0
		var wid := 30.0 + rng.randf() * 22.0
		peaks.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(wid, hgt, wid)), pos + Vector3(0, hgt / 2.0, 0)), Color(0.45, 0.5, 0.6).darkened(rng.randf() * 0.15)])
		caps.append([Transform3D(Basis().scaled(Vector3(wid * 0.36, hgt * 0.36, wid * 0.36)), pos + Vector3(0, hgt * 0.82 + 0.3, 0)), white])
	var pk := CylinderMesh.new()
	pk.top_radius = 0.0
	pk.bottom_radius = 0.5
	pk.height = 1.0
	pk.radial_segments = 7
	_multi(pk, peaks, _vc_mat(1.0))
	_multi(pk, caps, _vc_mat(0.8))
	# falling snow over the whole map
	var sn := CPUParticles3D.new()
	sn.amount = 900
	sn.lifetime = 7.0
	sn.preprocess = 7.0
	sn.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	sn.emission_box_extents = Vector3(cols / 2.0, 0.5, rows / 2.0)
	sn.position = Vector3(cols / 2.0, 12.0, rows / 2.0)
	sn.direction = Vector3(0.2, -1, 0.1)
	sn.spread = 10.0
	sn.gravity = Vector3.ZERO
	sn.initial_velocity_min = 1.4
	sn.initial_velocity_max = 2.2
	var flake := QuadMesh.new()
	flake.size = Vector2(0.07, 0.07)
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fm.albedo_color = Color(1, 1, 1)
	flake.material = fm
	sn.mesh = flake
	world.add_child(sn)


# ---------- MOLTEN FORGE (person, 2026-12-30): our own volcano forge map ----------
func _forge_floor(img: Image, cols: int, rows: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col: Color
			if _deco(t.x, t.y) == "~":
				var v := 0.5 + 0.5 * sin(x * 0.35 + y * 0.21) * cos(y * 0.3 - x * 0.12)
				col = Color(1.0, 0.35, 0.05).lerp(Color(1.0, 0.85, 0.3), v * 0.6 + rng.randf() * 0.1)
			elif (t.x >= 45 and t.x <= 60 and (t.y <= 12 or t.y >= 30)) or (t.x >= 42 and t.x <= 59 and t.y >= 19 and t.y <= 23):
				col = Color(0.3, 0.3, 0.33) if (t.x / 2 + t.y / 2) % 2 == 0 else Color(0.26, 0.26, 0.29)   # iron plates
				if x % 16 == 0 or y % 16 == 0:
					col = Color(0.15, 0.15, 0.17)
				elif (x % 16 == 2 or x % 16 == 13) and (y % 16 == 2 or y % 16 == 13):
					col = Color(0.5, 0.48, 0.45)   # rivets
			else:
				col = Color(0.24, 0.21, 0.2).darkened(rng.randf() * 0.15)   # ash
				if rng.randf() < 0.006:
					col = Color(0.9, 0.35, 0.1)   # a glowing ember
			img.set_pixel(x, y, col)


## MOLTEN FORGE: R black volcanic rock (brick forge buildings with glowing windows near the sites), W the
## outer crater wall, H furnaces with a glowing mouth + chimney, X iron crates, A anvils / ore carts,
## ~ lava (glows, lights, embers). Volcano cones far away, smoke from the chimneys.
func _build_forge() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var solid := []
	var glow := []
	var metal := []
	var cols: int = game.mcols
	var rows: int = game.mrows
	var chimneys := []
	var cracks := []
	for g in _deco_groups("WRHXA"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		var cx := r.position.x + r.size.x / 2.0
		var cy := r.position.y + r.size.y / 2.0
		match ch:
			"W":
				solid.append(_rect_item(r, 10.0, Color(0.12, 0.1, 0.1)))
			"R":
				var building := cx >= 36 and cx <= 66 and cy >= 3 and cy <= 41
				if building:
					var h := 5.5 + float(rng.randi_range(0, 2)) * 1.0
					var c := Color(0.42, 0.2, 0.15).darkened(rng.randf() * 0.15)
					solid.append(_rect_item(r, h, c))
					solid.append(_rect_item(r, 0.5, Color(0.18, 0.16, 0.16), h, -0.2))   # iron roof edge
					solid.append(_rect_item(r, 0.7, Color(0.2, 0.18, 0.18), 0.0, -0.08))
					if r.size.x >= 3:
						for wx in range(r.position.x + 1, r.end.x - 1, 3):
							glow.append([Transform3D(Basis().scaled(Vector3(0.7, 1.0, r.size.y + 0.06)), Vector3(wx + 0.5, 2.5, cy)), Color(1.0, 0.5, 0.15)])
					if r.size.x >= 2 and r.size.y >= 2 and rng.randf() < 0.5:
						chimneys.append(Vector3(r.position.x + 0.8, h, r.position.y + 0.8))
				else:
					var h := 6.0 + rng.randf() * 3.5
					var c := Color(0.2, 0.19, 0.2).lightened(rng.randf() * 0.08)
					solid.append(_rect_item(r, h, c))
					if r.size.x >= 2 and r.size.y >= 2:
						var lump := Rect2i(r.position + Vector2i(r.size.x / 4, r.size.y / 4), Vector2i(maxi(1, r.size.x / 2), maxi(1, r.size.y / 2)))
						solid.append(_rect_item(lump, 1.6, c.darkened(0.1), h, 0.0))
					if rng.randf() < 0.35:   # a glowing crack down the rock face
						var fx := float(r.position.x) + rng.randf() * r.size.x
						cracks.append([Transform3D(Basis().scaled(Vector3(0.08, h * 0.5, r.size.y + 0.03)), Vector3(fx, h * 0.3, cy)), Color(0.8, 0.18, 0.04)])
			"H":
				solid.append(_rect_item(r, 3.6, Color(0.35, 0.17, 0.13), 0.0, 0.05))
				solid.append(_rect_item(r, 0.4, Color(0.15, 0.14, 0.14), 3.6, -0.15))
				glow.append([Transform3D(Basis().scaled(Vector3(r.size.x * 0.6, 1.0, r.size.y + 0.04)), Vector3(cx, 1.0, cy)), Color(1.0, 0.55, 0.1)])
				solid.append([Transform3D(Basis().scaled(Vector3(0.7, 3.0, 0.7)), Vector3(cx, 5.5, cy)), Color(0.25, 0.14, 0.12)])
				chimneys.append(Vector3(cx, 7.0, cy))
			"X":
				for yy in range(r.position.y, r.end.y):
					for xx in range(r.position.x, r.end.x):
						var mc := Color(0.38, 0.38, 0.42).darkened(rng.randf() * 0.2)
						metal.append([Transform3D(Basis().scaled(Vector3(0.94, 1.1, 0.94)), Vector3(xx + 0.5, 0.55, yy + 0.5)), mc])
						metal.append([Transform3D(Basis().scaled(Vector3(0.98, 0.12, 0.98)), Vector3(xx + 0.5, 0.95, yy + 0.5)), mc.darkened(0.35)])
						metal.append([Transform3D(Basis().scaled(Vector3(0.98, 0.12, 0.98)), Vector3(xx + 0.5, 0.2, yy + 0.5)), mc.darkened(0.35)])
			"A":
				for yy in range(r.position.y, r.end.y):
					for xx in range(r.position.x, r.end.x):
						var p := Vector3(xx + 0.5, 0, yy + 0.5)
						if (xx + yy) % 2 == 0:   # anvil
							metal.append([Transform3D(Basis().scaled(Vector3(0.5, 0.5, 0.5)), p + Vector3(0, 0.25, 0)), Color(0.2, 0.2, 0.22)])
							metal.append([Transform3D(Basis().scaled(Vector3(0.9, 0.3, 0.45)), p + Vector3(0, 0.65, 0)), Color(0.28, 0.28, 0.3)])
						else:   # ore cart with glowing ore
							metal.append([Transform3D(Basis().scaled(Vector3(0.9, 0.6, 0.7)), p + Vector3(0, 0.45, 0)), Color(0.32, 0.25, 0.2)])
							glow.append([Transform3D(Basis().scaled(Vector3(0.7, 0.15, 0.5)), p + Vector3(0, 0.8, 0)), Color(1.0, 0.45, 0.1)])
	# lava: a glowing surface + lights + rails on the bridge
	var lava := []
	var rails := []
	for g in _deco_groups("~"):
		var r: Rect2i = g[1]
		lava.append(_rect_item(r, 0.06, Color(1.0, 0.5, 0.1), 0.0, 0.0))
	for g in _deco_groups("~"):
		var r: Rect2i = g[1]
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.45, 0.15)
		l.light_energy = 2.2
		l.omni_range = maxf(r.size.x, r.size.y) * 0.8 + 4.0
		l.position = Vector3(r.position.x + r.size.x / 2.0, 1.2, r.position.y + r.size.y / 2.0)
		world.add_child(l)
	for y in rows:   # stone rails on the bridge edges
		for x in cols:
			if _deco(x, y) == "." and (_deco(x, y - 1) == "~" or _deco(x, y + 1) == "~"):
				var side := y - 0.45 if _deco(x, y - 1) == "~" else y + 0.45
				rails.append([Transform3D(Basis().scaled(Vector3(1.0, 0.8, 0.2)), Vector3(x + 0.5, 0.4, side + 0.5)), Color(0.3, 0.28, 0.27)])
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.95))
	_multi(_box(Vector3.ONE), metal, _vc_mat(0.5))
	_multi(_box(Vector3.ONE), rails, _vc_mat(0.9))
	var gm := _vc_mat(0.6)
	gm.emission_enabled = true
	gm.emission = Color(1.0, 0.45, 0.12)
	gm.emission_energy_multiplier = 1.6
	_multi(_box(Vector3.ONE), glow, gm)
	var cm := _vc_mat(0.8)
	cm.emission_enabled = true
	cm.emission = Color(0.7, 0.15, 0.03)
	cm.emission_energy_multiplier = 0.8
	_multi(_box(Vector3.ONE), cracks, cm)
	var lm := _vc_mat(0.4)
	lm.emission_enabled = true
	lm.emission = Color(1.0, 0.42, 0.08)
	lm.emission_energy_multiplier = 2.2
	_multi(_box(Vector3.ONE), lava, lm)
	# smoke from the chimneys
	for c in chimneys:
		var sm := CPUParticles3D.new()
		sm.amount = 14
		sm.lifetime = 4.0
		sm.preprocess = 4.0
		sm.position = c + Vector3(0, 0.4, 0)
		sm.direction = Vector3(0.2, 1, 0)
		sm.spread = 12.0
		sm.gravity = Vector3.ZERO
		sm.initial_velocity_min = 0.8
		sm.initial_velocity_max = 1.3
		sm.scale_amount_min = 0.8
		sm.scale_amount_max = 1.6
		var q := SphereMesh.new()
		q.radius = 0.5
		q.height = 1.0
		q.radial_segments = 6
		q.rings = 3
		var qm := StandardMaterial3D.new()
		qm.albedo_color = Color(0.2, 0.18, 0.18, 0.55)
		qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		q.material = qm
		sm.mesh = q
		world.add_child(sm)
	# embers rising from the lava
	var em := CPUParticles3D.new()
	em.amount = 400
	em.lifetime = 4.0
	em.preprocess = 4.0
	em.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	em.emission_box_extents = Vector3(cols / 2.0, 0.3, rows / 2.0)
	em.position = Vector3(cols / 2.0, 0.5, rows / 2.0)
	em.direction = Vector3(0, 1, 0)
	em.spread = 25.0
	em.gravity = Vector3.ZERO
	em.initial_velocity_min = 0.6
	em.initial_velocity_max = 1.4
	var fl := QuadMesh.new()
	fl.size = Vector2(0.06, 0.06)
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fm.albedo_color = Color(1.0, 0.6, 0.2)
	fl.material = fm
	em.mesh = fl
	world.add_child(em)
	# far volcanoes with glowing tops
	var cones := []
	var tops := []
	for i in 26:
		var ang := i * TAU / 26.0 + rng.randf() * 0.15
		var dist := 80.0 + rng.randf() * 35.0
		var pos := Vector3(cols / 2.0 + cos(ang) * dist, -6.0, rows / 2.0 + sin(ang) * dist * 0.8)
		var hgt := 28.0 + rng.randf() * 30.0
		var wid := 36.0 + rng.randf() * 24.0
		cones.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(wid, hgt, wid)), pos + Vector3(0, hgt / 2.0, 0)), Color(0.14, 0.11, 0.11).lightened(rng.randf() * 0.06)])
		if rng.randf() < 0.4:
			tops.append([Transform3D(Basis().scaled(Vector3(wid * 0.12, 1.0, wid * 0.12)), pos + Vector3(0, hgt * 0.95, 0)), Color(1.0, 0.45, 0.1)])
	var pk := CylinderMesh.new()
	pk.top_radius = 0.08
	pk.bottom_radius = 0.5
	pk.height = 1.0
	pk.radial_segments = 8
	_multi(pk, cones, _vc_mat(1.0))
	_multi(_box(Vector3.ONE), tops, gm)


# ---------- 5 more maps (person, 2026-12-30): one shared builder with a look per map ----------
## rock / rock_h / cap: the big blocks (cap = colour on top or null). bld / bld_h / trim / win: buildings (win = glowing
## window colour or null). neon: glowing strips on top. crate, cover: X and S. prop: tree / maple / lamp / cactus / pillar.
## haz: the ~ tiles (water / void / pond). ground / paved: floor. fx: rain / leaves / dust / none. far: city / clouds / mesas / none.
const THEMES := {
	"Neon Harbor": {"rock": Color(0.16, 0.16, 0.2), "rock_h": [6.0, 11.0], "cap": null, "bld": Color(0.22, 0.2, 0.28), "bld_h": 3.2,
		"trim": Color(0.1, 0.1, 0.14), "win": Color(0.3, 0.9, 1.0), "neon": [Color(1.0, 0.2, 0.7), Color(0.2, 0.9, 1.0), Color(0.7, 0.3, 1.0)],
		"crate": Color(0.7, 0.3, 0.2), "cover": Color(0.3, 0.32, 0.38), "prop": "lamp", "haz": Color(0.05, 0.12, 0.22), "haz_glow": 0.3,
		"ground": Color(0.16, 0.16, 0.2), "paved": Color(0.22, 0.22, 0.27), "fx": "rain", "far": "city"},
	"Sky Temple": {"rock": Color(0.88, 0.85, 0.78), "rock_h": [4.5, 6.5], "cap": Color(0.7, 0.25, 0.2), "bld": Color(0.75, 0.3, 0.25), "bld_h": 4.0,
		"trim": Color(0.95, 0.78, 0.35), "win": null, "neon": [], "crate": Color(0.55, 0.4, 0.25), "cover": Color(0.85, 0.82, 0.75),
		"prop": "tree", "leaf": Color(0.35, 0.6, 0.3), "haz": null, "haz_glow": 0.0,
		"ground": Color(0.82, 0.8, 0.74), "paved": Color(0.9, 0.86, 0.76), "fx": "none", "far": "clouds"},
	"Cyber Lab": {"rock": Color(0.88, 0.9, 0.93), "rock_h": [4.2, 4.2], "cap": Color(0.3, 0.32, 0.36), "bld": Color(0.75, 0.8, 0.86), "bld_h": 2.4,
		"trim": Color(0.2, 0.85, 0.9), "win": Color(0.2, 0.85, 0.9), "neon": [Color(0.2, 0.9, 1.0)], "crate": Color(0.5, 0.55, 0.62),
		"cover": Color(0.6, 0.65, 0.72), "prop": "pillar", "haz": null, "haz_glow": 0.0,
		"ground": Color(0.62, 0.66, 0.7), "paved": Color(0.72, 0.76, 0.8), "fx": "none", "far": "none", "roof": 4.2},
	"Autumn Shrine": {"rock": Color(0.45, 0.32, 0.22), "rock_h": [3.5, 5.0], "cap": Color(0.25, 0.22, 0.24), "bld": Color(0.72, 0.18, 0.12), "bld_h": 4.0,
		"trim": Color(0.2, 0.17, 0.17), "win": null, "neon": [], "crate": Color(0.5, 0.35, 0.2), "cover": Color(0.6, 0.58, 0.55),
		"prop": "maple", "leaf": Color(0.92, 0.38, 0.12), "haz": Color(0.2, 0.45, 0.5), "haz_glow": 0.0,
		"ground": Color(0.5, 0.45, 0.32), "paved": Color(0.66, 0.64, 0.6), "fx": "leaves", "far": "mountains"},
	"Red Canyon": {"rock": Color(0.7, 0.36, 0.22), "rock_h": [6.0, 10.0], "cap": Color(0.78, 0.48, 0.3), "bld": Color(0.55, 0.4, 0.28), "bld_h": 3.6,
		"trim": Color(0.3, 0.22, 0.16), "win": null, "neon": [], "crate": Color(0.5, 0.36, 0.22), "cover": Color(0.6, 0.45, 0.3),
		"prop": "cactus", "haz": null, "haz_glow": 0.0,
		"ground": Color(0.78, 0.55, 0.38), "paved": Color(0.62, 0.5, 0.4), "fx": "dust", "far": "mesas"},
}


func _theme_paved(t: Vector2i) -> bool:
	for k in 2:
		var sp: Vector2 = game.site_pos(k) / TILE
		if absf(t.x - sp.x) <= 7 and absf(t.y - sp.y) <= 6:
			return true
	return false


func _theme_floor(img: Image, cols: int, rows: int, th: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(game.map_name)
	var void_map: bool = th["haz"] == null
	for y in rows * 8:
		for x in cols * 8:
			var t := Vector2i(x / 8, y / 8)
			var col: Color
			if _deco(t.x, t.y) == "~":
				if void_map:
					col = Color(0.75, 0.85, 1.0).lerp(Color(1, 1, 1), rng.randf() * 0.2)   # clouds far below
				else:
					var v := 0.5 + 0.5 * sin(x * 0.4 + y * 0.25)
					col = (th["haz"] as Color).lightened(v * 0.15)
			elif game.map_name == "Red Canyon" and t.y >= 20 and t.y <= 23 and t.x >= 17:   # railway
				col = Color(0.4, 0.32, 0.26)
				if x % 8 < 2:
					col = Color(0.35, 0.22, 0.14)   # sleepers
				if y % 16 == 3 or y % 16 == 12:
					col = Color(0.55, 0.55, 0.58)   # rails
			elif _theme_paved(t):
				col = th["paved"] if (t.x + t.y) % 2 == 0 else (th["paved"] as Color).darkened(0.06)
				if x % 8 == 0 or y % 8 == 0:
					col = (th["paved"] as Color).darkened(0.2)
			else:
				col = (th["ground"] as Color).darkened(rng.randf() * 0.08)
				if game.map_name == "Autumn Shrine" and rng.randf() < 0.05:
					col = [Color(0.9, 0.35, 0.1), Color(0.95, 0.6, 0.15), Color(0.75, 0.2, 0.1)][rng.randi() % 3]   # fallen leaves
				elif game.map_name == "Cyber Lab" and (x % 32 == 0 or y % 32 == 0):
					col = Color(0.45, 0.5, 0.55)
			img.set_pixel(x, y, col)


func _build_theme(th: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(game.map_name) & 0xffff
	var solid := []
	var glow := []
	var leaves := []
	var cols: int = game.mcols
	var rows: int = game.mrows
	var neon: Array = th["neon"]
	for g in _deco_groups("WRHXSP"):
		var ch: String = g[0]
		var r: Rect2i = g[1]
		var cx := r.position.x + r.size.x / 2.0
		var cy := r.position.y + r.size.y / 2.0
		match ch:
			"W":
				var hw: float = th["rock_h"][1] + 1.0
				solid.append(_rect_item(r, hw, (th["rock"] as Color).darkened(0.2)))
			"R":
				var h: float = lerpf(th["rock_h"][0], th["rock_h"][1], rng.randf())
				var c: Color = (th["rock"] as Color).darkened(rng.randf() * 0.12)
				solid.append(_rect_item(r, h, c))
				if th["cap"] != null:
					solid.append(_rect_item(r, 0.35, th["cap"], h, -0.25))
				if th["win"] != null and r.size.x >= 3:
					for wx in range(r.position.x + 1, r.end.x - 1, 3):
						for fl in int(h / 2.4):
							if rng.randf() < 0.6:
								glow.append([Transform3D(Basis().scaled(Vector3(0.9, 0.8, r.size.y + 0.05)), Vector3(wx + 0.5, 1.4 + fl * 2.4, cy)), th["win"]])
				if neon.size() > 0 and rng.randf() < 0.5:
					glow.append(_rect_item(r, 0.15, neon[rng.randi() % neon.size()], h - 0.6, -0.05))
				if game.map_name == "Neon Harbor" and r.size.x >= 3 and rng.randf() < 0.4:   # a neon sign
					glow.append([Transform3D(Basis().scaled(Vector3(minf(r.size.x - 1, 3.0), 0.9, r.size.y + 0.25)), Vector3(cx, h * 0.6, cy)), neon[rng.randi() % neon.size()]])
			"H":
				var hh: float = th["bld_h"]
				solid.append(_rect_item(r, hh, th["bld"], 0.0, 0.1))
				solid.append(_rect_item(r, 0.4, th["trim"], hh, -0.3))
				if game.map_name == "Sky Temple" or game.map_name == "Autumn Shrine":   # a sloped temple roof
					solid.append([Transform3D(Basis().scaled(Vector3(r.size.x + 0.8, 0.5, r.size.y + 0.8)), Vector3(cx, hh + 0.65, cy)), th["trim"]])
					solid.append([Transform3D(Basis().scaled(Vector3(r.size.x * 0.6, 0.5, r.size.y * 0.6)), Vector3(cx, hh + 1.1, cy)), th["trim"]])
				elif th["win"] != null:
					glow.append(_rect_item(r, 0.2, th["win"], hh * 0.5, -0.05))
			"X":
				for yy in range(r.position.y, r.end.y):
					for xx in range(r.position.x, r.end.x):
						var cc: Color = (th["crate"] as Color).darkened(rng.randf() * 0.15)
						solid.append([Transform3D(Basis().scaled(Vector3(0.94, 1.1, 0.94)), Vector3(xx + 0.5, 0.55, yy + 0.5)), cc])
						solid.append([Transform3D(Basis().scaled(Vector3(0.98, 0.1, 0.98)), Vector3(xx + 0.5, 1.1, yy + 0.5)), cc.darkened(0.3)])
						if rng.randf() < 0.35:
							solid.append([Transform3D(Basis(Vector3.UP, rng.randf() * 0.5).scaled(Vector3(0.7, 0.7, 0.7)), Vector3(xx + 0.5, 1.5, yy + 0.5)), cc.lightened(0.08)])
			"S":
				solid.append(_rect_item(r, 1.1, th["cover"], 0.0, 0.08))
				solid.append(_rect_item(r, 0.12, (th["cover"] as Color).darkened(0.25), 1.1, 0.02))
			"P":
				for yy in range(r.position.y, r.end.y):
					for xx in range(r.position.x, r.end.x):
						_theme_prop(th, Vector3(xx + 0.5, 0, yy + 0.5), rng, solid, glow, leaves)
	if th.get("roof", 0.0) > 0.0:   # CYBER LAB: indoor, a ceiling with light panels over the halls
		var rf: float = th["roof"]
		for g in _deco_groups("."):
			var r: Rect2i = g[1]
			solid.append(_rect_item(r, 0.2, Color(0.82, 0.85, 0.9), rf, 0.0))
			if r.size.x >= 2 and r.size.y >= 2:
				glow.append(_rect_item(r, 0.05, Color(0.9, 0.97, 1.0), rf - 0.05, 0.8))
	_multi(_box(Vector3.ONE), solid, _vc_mat(0.85))
	_multi(_box(Vector3.ONE), glow, _glow_vc_mat())
	var sp := SphereMesh.new()
	sp.radial_segments = 8
	sp.rings = 4
	_multi(sp, leaves, _vc_mat(0.8))
	# the ~ tiles: water / ponds get a surface, void maps get clouds far below
	var haz := []
	for g in _deco_groups("~"):
		var r: Rect2i = g[1]
		if th["haz"] == null:
			for i in maxi(1, r.get_area() / 6):
				var p := Vector3(r.position.x + rng.randf() * r.size.x, -6.0 - rng.randf() * 4.0, r.position.y + rng.randf() * r.size.y)
				haz.append([Transform3D(Basis().scaled(Vector3(3.0, 1.2, 3.0) * (0.8 + rng.randf())), p), Color(1, 1, 1)])
		else:
			haz.append(_rect_item(r, 0.04, th["haz"], 0.0, 0.0))
	if th["haz"] == null:
		_multi(sp, haz, _vc_mat(1.0))
	else:
		var wm := _vc_mat(0.08)
		wm.metallic = 0.3
		_multi(_box(Vector3.ONE), haz, wm)
	_theme_far(th, rng, cols, rows)
	_theme_fx(th, cols, rows)


func _glow_vc_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED   # always bright (lit windows, neon)
	return m


func _theme_prop(th: Dictionary, p: Vector3, rng: RandomNumberGenerator, solid: Array, glow: Array, leaves: Array) -> void:
	match th["prop"]:
		"tree", "maple":
			solid.append([Transform3D(Basis().scaled(Vector3(0.3, 2.4, 0.3)), p + Vector3(0, 1.2, 0)), Color(0.35, 0.24, 0.16)])
			var lc: Color = th.get("leaf", Color(0.3, 0.6, 0.3))
			for k in 5:
				var o := Vector3(rng.randf_range(-0.7, 0.7), 2.6 + rng.randf() * 1.0, rng.randf_range(-0.7, 0.7))
				leaves.append([Transform3D(Basis().scaled(Vector3.ONE * (1.3 + rng.randf() * 0.6)), p + o), lc.darkened(rng.randf() * 0.15).lightened(rng.randf() * 0.1)])
		"lamp":
			solid.append([Transform3D(Basis().scaled(Vector3(0.15, 3.2, 0.15)), p + Vector3(0, 1.6, 0)), Color(0.15, 0.15, 0.18)])
			glow.append([Transform3D(Basis().scaled(Vector3(0.5, 0.25, 0.5)), p + Vector3(0, 3.3, 0)), (th["neon"] as Array)[rng.randi() % (th["neon"] as Array).size()]])
		"pillar":
			solid.append([Transform3D(Basis().scaled(Vector3(0.8, 4.2, 0.8)), p + Vector3(0, 2.1, 0)), Color(0.85, 0.88, 0.92)])
			glow.append([Transform3D(Basis().scaled(Vector3(0.84, 0.12, 0.84)), p + Vector3(0, 1.2, 0)), Color(0.2, 0.9, 1.0)])
		"cactus":
			solid.append([Transform3D(Basis().scaled(Vector3(0.35, 2.2, 0.35)), p + Vector3(0, 1.1, 0)), Color(0.3, 0.5, 0.25)])
			solid.append([Transform3D(Basis().scaled(Vector3(0.6, 0.22, 0.22)), p + Vector3(0.3, 1.2, 0)), Color(0.3, 0.5, 0.25)])
			solid.append([Transform3D(Basis().scaled(Vector3(0.2, 0.7, 0.2)), p + Vector3(0.55, 1.55, 0)), Color(0.3, 0.5, 0.25)])


func _theme_far(th: Dictionary, rng: RandomNumberGenerator, cols: int, rows: int) -> void:
	var items := []
	var glow := []
	match th["far"]:
		"city":
			for i in 70:
				var ang := i * TAU / 70.0
				var dist := 60.0 + rng.randf() * 40.0
				var h := 20.0 + rng.randf() * 45.0
				var w := 6.0 + rng.randf() * 8.0
				var pos := Vector3(cols / 2.0 + cos(ang) * dist, h / 2.0, rows / 2.0 + sin(ang) * dist * 0.8)
				items.append([Transform3D(Basis().scaled(Vector3(w, h, w)), pos), Color(0.1, 0.1, 0.16)])
				for k in 4:
					var nc: Color = (th["neon"] as Array)[rng.randi() % (th["neon"] as Array).size()]
					glow.append([Transform3D(Basis().scaled(Vector3(w + 0.1, 0.4, w + 0.1)), pos + Vector3(0, -h / 2.0 + rng.randf() * h, 0)), nc.darkened(0.3)])
		"clouds":
			for i in 90:
				var p := Vector3(cols / 2.0 + rng.randf_range(-110, 110), -10.0 - rng.randf() * 14.0, rows / 2.0 + rng.randf_range(-90, 90))
				items.append([Transform3D(Basis().scaled(Vector3(14, 4, 10) * (0.6 + rng.randf())), p), Color(1, 1, 1)])
			for i in 8:   # floating islands with temples
				var ang := i * TAU / 8.0 + rng.randf() * 0.3
				var p := Vector3(cols / 2.0 + cos(ang) * 85.0, 2.0 + rng.randf() * 10.0, rows / 2.0 + sin(ang) * 70.0)
				items.append([Transform3D(Basis().scaled(Vector3(10, 4, 10)), p), Color(0.88, 0.85, 0.78)])
				items.append([Transform3D(Basis().scaled(Vector3(4, 4, 4)), p + Vector3(0, 4, 0)), Color(0.75, 0.3, 0.25)])
		"mountains":
			for i in 30:
				var ang := i * TAU / 30.0
				var dist := 80.0 + rng.randf() * 30.0
				var h := 25.0 + rng.randf() * 25.0
				items.append([Transform3D(Basis().scaled(Vector3(40, h, 40)), Vector3(cols / 2.0 + cos(ang) * dist, h / 2.0 - 4.0, rows / 2.0 + sin(ang) * dist * 0.8)), Color(0.75, 0.4, 0.25).lerp(Color(0.4, 0.45, 0.35), rng.randf())])
		"mesas":
			for i in 30:
				var ang := i * TAU / 30.0
				var dist := 75.0 + rng.randf() * 40.0
				var h := 12.0 + rng.randf() * 18.0
				var w := 18.0 + rng.randf() * 20.0
				items.append([Transform3D(Basis().scaled(Vector3(w, h, w * 0.7)), Vector3(cols / 2.0 + cos(ang) * dist, h / 2.0 - 2.0, rows / 2.0 + sin(ang) * dist * 0.8)), Color(0.72, 0.38, 0.24).darkened(rng.randf() * 0.15)])
	if items.is_empty():
		return
	var mesh: Mesh = _box(Vector3.ONE)
	if th["far"] == "clouds":
		var sp := SphereMesh.new()
		sp.radial_segments = 10
		sp.rings = 5
		mesh = sp
	elif th["far"] == "mountains":
		var cn := CylinderMesh.new()
		cn.top_radius = 0.0
		cn.bottom_radius = 0.5
		cn.height = 1.0
		cn.radial_segments = 7
		mesh = cn
	_multi(mesh, items, _vc_mat(1.0))
	if not glow.is_empty():
		_multi(_box(Vector3.ONE), glow, _glow_vc_mat())


func _theme_fx(th: Dictionary, cols: int, rows: int) -> void:
	if th["fx"] == "none":
		return
	var pt := CPUParticles3D.new()
	pt.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	pt.emission_box_extents = Vector3(cols / 2.0, 0.5, rows / 2.0)
	pt.position = Vector3(cols / 2.0, 10.0, rows / 2.0)
	pt.gravity = Vector3.ZERO
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	match th["fx"]:
		"rain":
			pt.amount = 1500
			pt.lifetime = 1.2
			pt.direction = Vector3(0.05, -1, 0)
			pt.spread = 2.0
			pt.initial_velocity_min = 12.0
			pt.initial_velocity_max = 14.0
			q.size = Vector2(0.02, 0.5)
			m.albedo_color = Color(0.6, 0.7, 0.9, 0.6)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		"leaves":
			pt.amount = 300
			pt.lifetime = 8.0
			pt.direction = Vector3(0.3, -1, 0.2)
			pt.spread = 30.0
			pt.initial_velocity_min = 0.8
			pt.initial_velocity_max = 1.5
			q.size = Vector2(0.14, 0.1)
			m.albedo_color = Color(0.95, 0.45, 0.12)
		"dust":
			pt.amount = 250
			pt.lifetime = 6.0
			pt.position.y = 1.5
			pt.emission_box_extents.y = 1.5
			pt.direction = Vector3(1, 0, 0.1)
			pt.spread = 10.0
			pt.initial_velocity_min = 2.0
			pt.initial_velocity_max = 3.5
			q.size = Vector2(0.06, 0.06)
			m.albedo_color = Color(0.9, 0.7, 0.5, 0.7)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pt.preprocess = pt.lifetime
	q.material = m
	pt.mesh = q
	world.add_child(pt)


## NEKHBET's sand form: every part of her model goes see-through and sandy (and back).
func _set_sand_ghost(n: Node, on: bool) -> void:
	if n.get_meta("sand_ghost", false) == on:
		return
	n.set_meta("sand_ghost", on)
	_sand_ghost_walk(n, on)


var _sand_mat: StandardMaterial3D = null
func _sand_ghost_walk(n: Node, on: bool) -> void:
	if _sand_mat == null:
		_sand_mat = StandardMaterial3D.new()
		_sand_mat.albedo_color = Color(0.9, 0.72, 0.4, 0.45)
		_sand_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_sand_mat.emission_enabled = true
		_sand_mat.emission = Color(0.9, 0.65, 0.3)
		_sand_mat.emission_energy_multiplier = 0.4
		_sand_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for c in n.get_children():
		if c is GeometryInstance3D and not (c is Label3D):
			if on:
				c.set_meta("orig_mat", c.material_override)
				c.material_override = _sand_mat
			elif c.has_meta("orig_mat"):
				c.material_override = c.get_meta("orig_mat")
		_sand_ghost_walk(c, on)
