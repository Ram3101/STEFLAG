extends CanvasLayer
## First-person view: draws the same match in 3D, seen through your soldier's eyes.
## The game itself still runs on the 2D map; this only shows it in 3D.
## 1 map tile (32 px) = 1 meter.
const Abilities = preload("res://scripts/abilities.gd")
const KaiModel = preload("res://scripts/kai_model.gd")

const TILE := 32.0
const EYE := 0.85
const WALL_H := 1.5

var game
var vp: SubViewport
var cam: Camera3D
var world: Node3D
var unit_nodes := {}     # unit -> {root, body, label, hp_bar}
var flag_nodes := []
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
	# Lunar New Year night: dark sky, warm lantern light
	env.background_color = Color(0.06, 0.04, 0.14)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.75, 0.6)
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color(0.3, 0.1, 0.12)
	env.fog_density = 0.015
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.light_energy = 0.8
	sun.light_color = Color(1.0, 0.85, 0.7)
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

	team_mats = [_mat(game.TEAM_COLORS[0]), _mat(game.TEAM_COLORS[1])]
	bullet_mat = _mat(Color(1, 0.9, 0.4))
	bullet_mat.emission_enabled = true
	bullet_mat.emission = Color(1, 0.85, 0.3)
	bullet_mat.emission_energy_multiplier = 2.0
	_build_map()


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _to3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x / TILE, y, p.y / TILE)


func _build_map() -> void:
	var cols: int = game.COLS
	var rows: int = game.ROWS
	# floor with a soft grid
	var img := Image.create(cols * 8, rows * 8, false, Image.FORMAT_RGB8)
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
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = Vector3(1, WALL_H, 1)
	mm.mesh = bm
	mm.instance_count = walls.size()
	for i in walls.size():
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(walls[i].x + 0.5, WALL_H / 2, walls[i].y + 0.5)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _mat(Color(0.7, 0.1, 0.08))
	world.add_child(mmi)
	_build_festival(walls)
	# bases
	for tm in 2:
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
	for tm in 2:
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
			"kai": null, "prev": u.global_position, "speed": 0.0}
	unit_nodes[u] = d
	return d


func refresh() -> void:
	t += get_process_delta_time()
	var me = game._local_unit()
	# camera: your eyes, or a teammate's eyes while you wait to revive
	var watched = game.spectate_target()
	if watched:
		me = watched
	if me:
		var a: float = me.aim_dir.angle()
		var eye := _to3(me.global_position, EYE)
		cam.look_at_from_position(eye, eye + Vector3(cos(a), 0, sin(a)), Vector3.UP)
	for u in game.units:
		var d := _unit_node(u)
		var vis: bool = u.alive and not u.gone and u != me and u.modulate.a > 0.2
		d.root.visible = vis
		d.label.visible = vis
		if not vis:
			continue
		var ch: String = Abilities.char_of(u.ability, u.board_name)
		if d.char != ch:   # character color on the helmet
			d.char = ch
			d.helmet.material_override = _mat(Abilities.LIST[ch].color)
			_set_kai(d, u, ch == "dash")
		if d.kai:   # KAI: real model with walk / run / dash animation
			var dt := maxf(get_process_delta_time(), 0.001)
			var v: float = u.global_position.distance_to(d.prev) / dt / TILE
			d.speed = lerpf(d.speed, minf(v, 40.0), minf(1.0, dt * 12.0))
			d.kai.animate(dt, d.speed, u.dash_t > 0)
		d.prev = u.global_position
		d.root.position = _to3(u.global_position)
		d.root.rotation.y = -u.aim_dir.angle()
		d.label.position = _to3(u.global_position, 1.25 if d.kai and d.kai.visible else 1.55)
		d.label.text = "%s  %d" % [u.board_name, u.hp]
	for i in 2:
		var f = game.flags[i]
		flag_nodes[i].position = _to3(f.global_position, 0.6 if f.state == "carried" else 0.0)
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
	var list := []
	if game.together and not game.is_host:
		for b in game.net_bullets:
			list.append(b[0])
	else:
		for b in game.get_tree().get_nodes_in_group("bullets"):
			list.append(b.global_position)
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
			bullet_pool[i].position = _to3(list[i], 0.75)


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


## Swap the plain capsule for the KAI model (and back).
func _set_kai(d: Dictionary, u, on: bool) -> void:
	d.body.visible = not on
	d.gun.visible = not on
	d.helmet.visible = not on
	if on and d.kai == null:
		var k := KaiModel.new()
		k.scale = Vector3.ONE * 0.55
		k.rotation_degrees.y = 90   # the model faces +Z, the game faces +X
		d.root.add_child(k)
		d.kai = k
		var ring := MeshInstance3D.new()   # team colour under his feet
		var rm := CylinderMesh.new()
		rm.top_radius = 0.34
		rm.bottom_radius = 0.34
		rm.height = 0.02
		ring.mesh = rm
		ring.position.y = 0.012
		ring.material_override = team_mats[u.team]
		d.root.add_child(ring)
		d.ring = ring
	if d.kai:
		d.kai.visible = on
		d.ring.visible = on


## Lunar New Year decorations: gold roof trim on the walls, red lanterns, fireworks.
func _build_festival(walls: Array[Vector2i]) -> void:
	var cols: int = game.COLS
	var rows: int = game.ROWS
	var gold := _mat(Color(0.95, 0.72, 0.2))
	gold.metallic = 0.6
	gold.roughness = 0.35
	# gold trim on top of every wall
	var tm := MultiMesh.new()
	tm.transform_format = MultiMesh.TRANSFORM_3D
	var tb := BoxMesh.new()
	tb.size = Vector3(1.08, 0.12, 1.08)
	tm.mesh = tb
	tm.instance_count = walls.size()
	for i in walls.size():
		tm.set_instance_transform(i, Transform3D(Basis(), Vector3(walls[i].x + 0.5, WALL_H + 0.06, walls[i].y + 0.5)))
	var tmi := MultiMeshInstance3D.new()
	tmi.multimesh = tm
	tmi.material_override = gold
	world.add_child(tmi)
	# lanterns: along the outer walls, and on some inside walls
	var spots: Array[Vector3] = []
	for x in range(2, cols - 1, 4):
		spots.append(Vector3(x + 0.5, WALL_H + 0.75, 0.5))
		spots.append(Vector3(x + 0.5, WALL_H + 0.75, rows - 0.5))
	for y in range(3, rows - 2, 4):
		spots.append(Vector3(0.5, WALL_H + 0.75, y + 0.5))
		spots.append(Vector3(cols - 0.5, WALL_H + 0.75, y + 0.5))
	for w in walls:
		if w.x > 0 and w.x < cols - 1 and w.y > 0 and w.y < rows - 1 and (w.x * 7 + w.y * 3) % 5 == 0:
			spots.append(Vector3(w.x + 0.5, WALL_H + 0.7, w.y + 0.5))
	var lamp := _mat(Color(1.0, 0.15, 0.08))
	lamp.emission_enabled = true
	lamp.emission = Color(1.0, 0.25, 0.1)
	lamp.emission_energy_multiplier = 1.6
	var parts := [
		[_sphere(0.24, 0.32), lamp, Vector3.ZERO],
		[_cyl(0.13, 0.05), gold, Vector3(0, 0.3, 0)],
		[_cyl(0.13, 0.05), gold, Vector3(0, -0.3, 0)],
		[_cyl(0.015, 0.5), gold, Vector3(0, 0.58, 0)],
		[_cyl(0.03, 0.22), gold, Vector3(0, -0.43, 0)],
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
	# fireworks in the night sky, around the map
	var colors := [Color(1, 0.3, 0.2), Color(1, 0.85, 0.3), Color(0.4, 1, 0.5), Color(1, 0.5, 0.9), Color(0.5, 0.8, 1)]
	var places := [Vector3(-8, 9, 4), Vector3(-8, 11, 17), Vector3(cols + 8, 10, 6), Vector3(cols + 8, 9, 16),
		Vector3(10, 10, -8), Vector3(30, 11, -8), Vector3(12, 9, rows + 8), Vector3(28, 10, rows + 8)]
	for i in places.size():
		var fw := CPUParticles3D.new()
		fw.amount = 70
		fw.lifetime = 1.8
		fw.explosiveness = 1.0
		fw.preprocess = 0.3 * i
		fw.direction = Vector3.UP
		fw.spread = 180.0
		fw.initial_velocity_min = 3.0
		fw.initial_velocity_max = 4.0
		fw.gravity = Vector3(0, -1.5, 0)
		fw.damping_min = 1.0
		fw.damping_max = 1.5
		var dm := SphereMesh.new()
		dm.radius = 0.08
		dm.height = 0.16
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
