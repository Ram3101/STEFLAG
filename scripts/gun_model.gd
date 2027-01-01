extends Node3D
## 3D gun models, built in code (our own designs).
## Clean, chunky "painted" style: bevelled panels, two-tone colours,
## glowing accent lines. The barrel points along -Z; the grip is at the
## origin. Sizes are in metres.

var mats := {}
static var mesh_cache := {}


static func make(id: String, skin := "default", buddy := "") -> Node3D:
	var g = load("res://scripts/gun_model.gd").new()
	if id == "buddy":   # just the charm (shop picture)
		g._buddy(skin, Vector3.ZERO, 1.6)
		return g
	var sk: Dictionary = load("res://scripts/guns.gd").SKINS.get(skin, {})
	if sk.has("model"):   # a skin with its own shape (the DEATH scythe) instead of recolouring
		g._build(sk.model)
	else:
		g._build(id)
		g._skin(skin)
	if id != "knife" and id != "sword":   # every gun has a little loop on its LEFT side to hang a gun buddy (person's ask)
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for m in g.get_children():
			if m is MeshInstance3D:
				var a: AABB = m.transform * m.mesh.get_aabb()
				lo = lo.min(a.position)
				hi = hi.max(a.end)
		var spot := Vector3(lo.x - 0.004, lo.y + (hi.y - lo.y) * 0.62, lo.z + (hi.z - lo.z) * 0.45)
		g._loop(spot)
		if buddy != "":
			g._buddy(buddy, spot + Vector3(0, -0.012, 0), 1.0)
	return g


## Recolour the painted parts and the glowing lines for a skin.
## Black/grey parts, steel and gold metal keep their colour.
func _skin(skin: String) -> void:
	var sk: Dictionary = load("res://scripts/guns.gd").SKINS.get(skin, {})
	if not sk.has("body"):
		return
	var paint := _m(sk.body, sk.get("metal", 0.3), 0.35)
	var glow := _glow(sk.glow)
	for c in get_children():
		if not c is MeshInstance3D:
			continue
		var m = c.material_override
		if not m is StandardMaterial3D:
			continue
		if m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			c.material_override = glow
			continue
		var col: Color = m.albedo_color
		var sat: float = col.s
		if m.metallic < 0.8 and (sat > 0.25 or col.v > 0.6):
			c.material_override = paint
	if sk.has("deco"):
		call("_deco_" + str(sk.deco))


# ---------- DEATH bundle (person's "Thanatos collection: reaper weapon skins") ----------
## The buddy loop: a small metal ring on a little plate, on the side of every gun.
func _loop(p: Vector3) -> void:
	var steel := _m(Color(0.62, 0.64, 0.68), 0.85, 0.3)
	cb(Vector3(0.006, 0.018, 0.022), p + Vector3(0.003, 0.004, 0), steel, 0.3)
	var r := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.006
	tm.outer_radius = 0.011
	tm.rings = 10
	tm.ring_segments = 5
	r.mesh = tm
	r.material_override = steel
	r.position = p + Vector3(-0.004, -0.004, 0)
	r.rotation = Vector3(0, 0, PI / 2)
	add_child(r)


## A gun buddy charm hanging from point p (side of the gun): a short chain and the charm.
func _buddy(b: String, p: Vector3, sc: float) -> void:
	var steel := _m(Color(0.7, 0.72, 0.76), 0.8, 0.3)
	match b:
		"death_skull":
			cb(Vector3(0.012, 0.012, 0.012) * sc, p, _m(Color(0.1, 0.1, 0.11), 0.4, 0.5), 0.3)
			for k in 3:
				cb(Vector3(0.005, 0.014, 0.007) * sc, p + Vector3(0, -0.014 - k * 0.013, 0) * sc, steel, 0.3)
			_skull(p + Vector3(0, -0.07, 0) * sc, 0.019 * sc, Vector3(0, PI / 2, 0))
		"halo":   # EXFEL: a little gold halo with a cyan gem
			var gold := _gold()
			for k in 3:
				cb(Vector3(0.005, 0.014, 0.007) * sc, p + Vector3(0, -0.008 - k * 0.013, 0) * sc, steel, 0.3)
			_ring(p + Vector3(0, -0.075, 0) * sc, 0.026 * sc, 0.006 * sc, gold, Vector3(0, 0, PI / 2))
			cb(Vector3(0.008, 0.012, 0.008) * sc, p + Vector3(0, -0.048, 0) * sc, _glow(Color(0.4, 0.92, 1.0)), 0.4, Vector3(0, 0.78, 0))


func _bone() -> StandardMaterial3D:
	return _m(Color(0.74, 0.68, 0.56), 0.0, 0.7)


## A curved hook / scythe blade: starts at base, curves up (dir 1) or down (dir -1) and back.
func _hook(base: Vector3, radius: float, dir: float, m: Material, width := 0.03, sweep := 1.9) -> void:
	var n := 7
	for i in n:
		var a := sweep * (i + 0.5) / n
		var pos := base + Vector3(0, dir * radius * sin(a), radius * (1.0 - cos(a)))
		var seg := radius * sweep / n * 1.15
		var w: float = width * (1.0 - 0.8 * float(i) / n)
		cb(Vector3(0.007, seg, w), pos, m, 0.35, Vector3(dir * a, 0, 0))


func _skull(p: Vector3, r: float, rot := Vector3.ZERO) -> void:
	var bone := _bone()
	var hole := _m(Color(0.03, 0.02, 0.02), 0.0, 0.9)
	var red := _glow(Color(1.0, 0.12, 0.05))
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.1
	mi.mesh = sm
	mi.position = p
	mi.rotation = rot
	mi.material_override = bone
	add_child(mi)
	var fwd := Basis.from_euler(rot)
	cb(Vector3(r * 1.3, r * 0.7, r * 1.1), p + fwd * Vector3(0, -r * 0.85, r * 0.15), bone, 0.3, rot)   # jaw
	for s in [-1, 1]:
		cb(Vector3(r * 0.45, r * 0.45, r * 0.3), p + fwd * Vector3(s * r * 0.38, r * 0.05, r * 0.85), hole, 0.4, rot)
		cb(Vector3(r * 0.2, r * 0.2, r * 0.2), p + fwd * Vector3(s * r * 0.38, r * 0.05, r * 0.98), red, 0.4, rot)


## MORTAL REAP (THUNDER): worn dark steel, red cracks, wrapped grip, skull charm on a chain
func _deco_mortal_reap() -> void:
	var red := _glow(Color(1.0, 0.15, 0.06))
	var wrap := _m(Color(0.16, 0.15, 0.14), 0.0, 0.9)
	for s in [-1, 1]:
		box(Vector3(0.003, 0.004, 0.06), Vector3(s * 0.016, 0.08, -0.2), red, Vector3(0, 0, 0.0))
		box(Vector3(0.003, 0.004, 0.04), Vector3(s * 0.016, 0.07, -0.15), red, Vector3(0.5, 0, 0))
		box(Vector3(0.003, 0.004, 0.035), Vector3(s * 0.016, 0.082, -0.11), red, Vector3(-0.4, 0, 0))
		for k in 3:
			box(Vector3(0.003, 0.012, 0.01), Vector3(s * 0.016, 0.095, -0.24 + k * 0.016), _m(Color(0.05, 0.05, 0.05), 0.3, 0.6))   # vents
	var gb := Basis.from_euler(Vector3(-0.4, 0, 0))
	for k in 4:   # wrapped grip
		cb(Vector3(0.04, 0.012, 0.054), Vector3(0, -0.012, 0.055) + gb * Vector3(0, -0.04 + k * 0.026, 0), wrap, 0.4, Vector3(-0.4 + (k % 2) * 0.15, 0, 0))
	var bottom := Vector3(0, -0.012, 0.055) + gb * Vector3(0, -0.062, 0)
	box(Vector3(0.003, 0.04, 0.003), bottom + Vector3(0, -0.02, 0), _m(Color(0.6, 0.6, 0.62), 0.9, 0.3))   # chain
	_skull(bottom + Vector3(0, -0.05, 0), 0.014)
	var dsteel := _m(Color(0.3, 0.29, 0.28), 0.7, 0.35)
	for c in get_children():   # the gold cylinder turns dark steel with red glow
		var m = c.material_override
		if m is StandardMaterial3D and m.albedo_color.r > 0.8 and m.albedo_color.g > 0.55 and m.albedo_color.b < 0.3:
			c.material_override = dsteel
	for k in 3:
		box(Vector3(0.067, 0.006, 0.004), Vector3(0, 0.062 + (k - 1) * 0.02, 0.01), red)


## SOUL HARVESTER (LONGSHOT): bone ribs on the barrel, scythe hook at the muzzle, skulls, torn cloth
func _deco_soul_harvester() -> void:
	var bone := _bone()
	var red := _glow(Color(1.0, 0.12, 0.05))
	var cloth := _m(Color(0.1, 0.1, 0.09), 0.0, 0.95)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var steel := _m(Color(0.78, 0.79, 0.82), 0.6, 0.3)
	for k in 7:   # ribs around the barrel
		var z := -0.22 - k * 0.055
		tube(0.024, 0.014, Vector3(0, 0.07, z), bone)
		cb(Vector3(0.05, 0.008, 0.012), Vector3(0, 0.1, z), bone, 0.4, Vector3(-0.3, 0, 0))
	cb(Vector3(0.012, 0.012, 0.36), Vector3(0, 0.094, -0.4), bone, 0.4)   # spine on top
	_hook(Vector3(0, 0.085, -0.74), 0.07, 1.0, steel, 0.035)   # scythe hook rising at the muzzle
	_hook(Vector3(0, 0.055, -0.7), 0.04, -1.0, steel, 0.02)    # small hook below
	for s in [-1, 1]:
		_skull(Vector3(s * 0.034, 0.065, -0.12), 0.018, Vector3(0, s * PI / 2, 0))
	box(Vector3(0.06, 0.004, 0.12), Vector3(0, 0.04, -0.03), red)   # red seam on the body
	for k in 3:   # bone ribs on the stock, glowing red between
		cb(Vector3(0.05, 0.08, 0.012), Vector3(0, 0.045, 0.16 + k * 0.045), bone, 0.4)
		box(Vector3(0.048, 0.06, 0.02), Vector3(0, 0.045, 0.182 + k * 0.045), red)
	tube(0.026, 0.004, Vector3(0, 0.14, -0.25), red)   # red lens
	for k in 3:   # torn cloth hanging from the barrel
		var ln := 0.06 + k * 0.02
		cb(Vector3(0.004, ln, 0.025), Vector3(0.017, 0.06 - ln / 2.0, -0.6 + k * 0.028), cloth, 0.2, Vector3(0.12 * k, 0, 0.08))


## REAPER'S CLAW (TALON): bone rail with cut-outs, glowing red coil, claw hook under the barrel, bone stock
func _deco_reapers_claw() -> void:
	var bone := _bone()
	var red := _glow(Color(1.0, 0.12, 0.05))
	var hole := _m(Color(0.04, 0.04, 0.04), 0.3, 0.6)
	var steel := _m(Color(0.78, 0.79, 0.82), 0.6, 0.3)
	cb(Vector3(0.06, 0.03, 0.3), Vector3(0, 0.1, -0.2), bone, 0.35)   # bone handguard top
	for k in 5:
		cb(Vector3(0.062, 0.016, 0.03), Vector3(0, 0.1, -0.32 + k * 0.055), hole, 0.4)
	for k in 6:   # glowing red coil on the side
		tube(0.03, 0.008, Vector3(0, 0.055, -0.08 - k * 0.025), red)
	_hook(Vector3(0, 0.05, -0.5), 0.06, -1.0, steel, 0.03)   # claw hook under the barrel
	cb(Vector3(0.054, 0.1, 0.22), Vector3(0, 0.045, 0.18), bone, 0.35)   # bone stock
	for k in 3:
		cb(Vector3(0.056, 0.012, 0.15), Vector3(0, 0.02 + k * 0.03, 0.18), hole, 0.4)
	for s in [-1, 1]:
		_skull(Vector3(s * 0.03, 0.04, -0.02), 0.014, Vector3(0, s * PI / 2, 0))


# ---------- EXFEL bundle (person's "Heaven // Celestial Arbiter collection") ----------
func _gold() -> StandardMaterial3D:
	return _m(Color(1.0, 0.78, 0.3), 0.45, 0.35)


func _crystal() -> StandardMaterial3D:
	return _glow(Color(0.45, 0.9, 1.0))


## A ring (halo) at p; rot turns it (the default ring lies flat, axis up).
func _ring(p: Vector3, r: float, thick: float, m: Material, rot: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r - thick
	tm.outer_radius = r + thick
	tm.rings = 20
	tm.ring_segments = 6
	mi.mesh = tm
	mi.material_override = m
	mi.position = p
	mi.rotation = rot
	add_child(mi)


## A white feather wing on the side s (-1 left, 1 right) at p, feathers sweeping back (+Z) and up.
func _wing(p: Vector3, s: float, size: float, m: Material) -> void:
	for k in 5:
		var ln := size * (1.0 - k * 0.14)
		cb(Vector3(0.006, size * 0.16, ln), p + Vector3(s * 0.002, k * size * 0.13, ln * 0.45 + k * size * 0.05), m, 0.35, Vector3(-0.25 - k * 0.1, 0, 0))


## DIVINE LIGHT (SPARK): gold scrollwork on the white slide, wings on the back, crystal grip, gold frame and muzzle
func _deco_divine_light() -> void:
	var gold := _gold()
	var white := _m(Color(0.96, 0.95, 0.92), 0.1, 0.4)
	var cr := _crystal()
	for s in [-1, 1]:
		box(Vector3(0.003, 0.005, 0.15), Vector3(s * 0.0185, 0.09, -0.06), gold, Vector3(0.08, 0, 0))   # gold line
		box(Vector3(0.003, 0.012, 0.004), Vector3(s * 0.0185, 0.07, -0.12), gold, Vector3(0.6, 0, 0))  # scroll
		box(Vector3(0.003, 0.012, 0.004), Vector3(s * 0.0185, 0.068, 0.0), gold, Vector3(-0.6, 0, 0))
		cb(Vector3(0.004, 0.028, 0.026), Vector3(s * 0.016, -0.05, 0.025), cr, 0.4, Vector3(-0.28, 0, 0))   # crystal grip
		_wing(Vector3(s * 0.012, 0.1, -0.01), s, 0.07, white)
	cb(Vector3(0.036, 0.02, 0.13), Vector3(0, 0.03, -0.08), gold, 0.35)   # gold frame under the slide
	tube(0.013, 0.02, Vector3(0, 0.072, -0.175), gold)                     # gold muzzle
	cb(Vector3(0.014, 0.014, 0.014), Vector3(0, 0.104, -0.155), gold, 0.3) # gold sights
	cb(Vector3(0.026, 0.014, 0.016), Vector3(0, 0.104, 0.035), gold, 0.3)


## ARCHANGEL (STANDARD): gold rail and trim, wings on the sides, white and gold scope, crystal stock and grip
func _deco_archangel() -> void:
	var gold := _gold()
	var white := _m(Color(0.96, 0.95, 0.92), 0.1, 0.4)
	var cr := _crystal()
	cb(Vector3(0.03, 0.012, 0.36), Vector3(0, 0.112, -0.14), gold, 0.3)   # gold top rail
	for k in 9:
		box(Vector3(0.034, 0.006, 0.006), Vector3(0, 0.12, -0.3 + k * 0.038), _m(Color(0.75, 0.55, 0.18), 0.85, 0.35))
	for s in [-1, 1]:
		_wing(Vector3(s * 0.027, 0.08, -0.02), s, 0.08, white)
		box(Vector3(0.003, 0.006, 0.2), Vector3(s * 0.026, 0.045, -0.14), gold)   # gold trim
		cb(Vector3(0.004, 0.05, 0.05), Vector3(s * 0.024, 0.05, 0.22), cr, 0.4, Vector3(0, 0, 0.0))   # crystal in the stock
		cb(Vector3(0.004, 0.06, 0.066), Vector3(s * 0.024, 0.05, 0.22), gold, 0.3, Vector3(0.78, 0, 0))   # gold diamond frame
	tube(0.024, 0.13, Vector3(0, 0.155, -0.08), white)   # scope
	tube(0.027, 0.02, Vector3(0, 0.155, -0.15), gold)
	tube(0.027, 0.02, Vector3(0, 0.155, -0.01), gold)
	tube(0.02, 0.004, Vector3(0, 0.155, -0.162), cr)
	tube(0.016, 0.05, Vector3(0, 0.07, -0.53), gold)    # gold muzzle
	cb(Vector3(0.05, 0.1, 0.03), Vector3(0, 0.045, 0.29), gold, 0.4)   # gold butt plate


## SERAPH (RAZOR): gold muzzle and rail, small wings, gold stock, crystal mag line
func _deco_seraph() -> void:
	var gold := _gold()
	var white := _m(Color(0.96, 0.95, 0.92), 0.1, 0.4)
	var cr := _crystal()
	cb(Vector3(0.026, 0.01, 0.26), Vector3(0, 0.112, -0.08), gold, 0.3)
	for s in [-1, 1]:
		_wing(Vector3(s * 0.026, 0.085, -0.04), s, 0.065, white)
		box(Vector3(0.003, 0.006, 0.18), Vector3(s * 0.026, 0.035, -0.08), gold)
		box(Vector3(0.003, 0.09, 0.006), Vector3(s * 0.013, -0.05, -0.16), cr)   # crystal line on the mag
	tube(0.016, 0.06, Vector3(0, 0.07, -0.36), gold)
	cb(Vector3(0.012, 0.012, 0.2), Vector3(0.018, 0.06, 0.18), gold, 0.2)   # gold folding stock
	cb(Vector3(0.012, 0.012, 0.2), Vector3(-0.018, 0.06, 0.18), gold, 0.2)
	cb(Vector3(0.05, 0.08, 0.02), Vector3(0, 0.05, 0.28), gold, 0.4)
	cb(Vector3(0.03, 0.06, 0.03), Vector3(0, -0.02, -0.22), gold, 0.3)   # gold front grip


# ---------- HYDROX bundle (person's "Sun-Forged collection") ----------
func _sun() -> StandardMaterial3D:
	return _glow(Color(1.0, 0.62, 0.15))


func _lapis() -> StandardMaterial3D:
	return _m(Color(0.1, 0.3, 0.75), 0.4, 0.3)


## A row of little glowing glyph marks along Z on side s.
func _glyphs(x: float, y: float, z0: float, z1: float, m: Material, k := 5) -> void:
	for i in k:
		var z: float = lerpf(z0, z1, (i + 0.5) / k)
		box(Vector3(0.003, 0.012 if i % 2 == 0 else 0.007, 0.006), Vector3(x, y, z), m)
		box(Vector3(0.003, 0.003, 0.012), Vector3(x, y + (0.008 if i % 2 == 0 else -0.006), z), m)


## HORUS'S RECKONING (HAWK): dark body, gold falcon-head muzzle, gold and blue wing panels, orange scope lens, gold talon, brown stock
func _deco_horus_reckoning() -> void:
	var gold := _gold()
	var lap := _lapis()
	var sun := _sun()
	var wood := _m(Color(0.42, 0.26, 0.14), 0.0, 0.7)
	cb(Vector3(0.05, 0.05, 0.09), Vector3(0, 0.072, -0.71), gold, 0.45)              # falcon head
	cb(Vector3(0.03, 0.03, 0.05), Vector3(0, 0.06, -0.77), gold, 0.5, Vector3(0.5, 0, 0))   # beak
	for s in [-1, 1]:
		cb(Vector3(0.004, 0.012, 0.012), Vector3(s * 0.026, 0.085, -0.7), lap, 0.3)   # falcon eyes
		box(Vector3(0.003, 0.004, 0.01), Vector3(s * 0.027, 0.085, -0.69), sun)
		for k in 4:   # wing feathers along the body, gold and blue
			cb(Vector3(0.005, 0.014, 0.1 - k * 0.015), Vector3(s * 0.026, 0.078 - k * 0.013, -0.12 + k * 0.03), gold if k % 2 == 0 else lap, 0.3, Vector3(-0.25, 0, 0))
		_glyphs(s * 0.027, 0.045, -0.3, -0.18, sun, 4)
	tube(0.03, 0.045, Vector3(0, 0.135, -0.24), gold)
	tube(0.024, 0.005, Vector3(0, 0.135, -0.265), sun)   # glowing orange lens
	tube(0.029, 0.03, Vector3(0, 0.135, 0.07), gold)
	box(Vector3(0.006, 0.006, 0.26), Vector3(0, 0.162, -0.08), gold)   # gold line on the scope
	_hook(Vector3(0, -0.01, -0.16), 0.05, -1.0, gold, 0.018, 1.6)   # gold talon under the barrel
	cb(Vector3(0.022, 0.075, 0.26), Vector3(0, 0.03, 0.22), wood, 0.3, Vector3(0.08, 0, 0))   # brown stock
	cb(Vector3(0.046, 0.11, 0.022), Vector3(0, 0.03, 0.35), gold, 0.4)


## ECLIPSE OF RA (NOVA): cream body, gold trim, blue scarab with an orange sun, glowing orange side line, gold scope
func _deco_eclipse_of_ra() -> void:
	var gold := _gold()
	var lap := _lapis()
	var sun := _sun()
	for s in [-1, 1]:
		box(Vector3(0.003, 0.006, 0.3), Vector3(s * 0.026, 0.1, -0.06), gold)    # gold trim top
		box(Vector3(0.003, 0.006, 0.3), Vector3(s * 0.026, 0.04, -0.06), gold)   # gold trim bottom
		box(Vector3(0.003, 0.006, 0.26), Vector3(s * 0.027, 0.07, -0.08), sun)   # glowing side line
		cb(Vector3(0.006, 0.03, 0.036), Vector3(s * 0.027, 0.066, 0.05), lap, 0.5)   # blue scarab body
		cb(Vector3(0.004, 0.012, 0.012), Vector3(s * 0.031, 0.088, 0.05), sun, 0.5)   # orange sun on top
		for w in [-1, 1]:
			cb(Vector3(0.004, 0.008, 0.03), Vector3(s * 0.028, 0.072, 0.05 + w * 0.028), gold, 0.3, Vector3(w * 0.5, 0, 0))   # gold scarab wings
		_glyphs(s * 0.028, 0.07, -0.34, -0.22, sun, 4)
	tube(0.024, 0.17, Vector3(0, 0.135, -0.08), gold)   # gold scope
	tube(0.02, 0.005, Vector3(0, 0.135, -0.168), sun)
	tube(0.016, 0.04, Vector3(0, 0.07, -0.6), gold)    # gold muzzle
	cb(Vector3(0.052, 0.112, 0.022), Vector3(0, 0.035, 0.3), gold, 0.4)


## SOLAR FORGE (TITAN): dark barrels with gold glyph bands, a glowing orange core, gold drum with a blue sun disc
func _deco_solar_forge() -> void:
	var gold := _gold()
	var lap := _lapis()
	var sun := _sun()
	for z in [-0.28, -0.42]:
		tube(0.05, 0.025, Vector3(0, 0.06, z), gold)   # gold bands around the barrels
		for k in 6:
			var a: float = k * TAU / 6.0 + 0.5
			box(Vector3(0.006, 0.006, 0.006), Vector3(cos(a) * 0.051, 0.06 + sin(a) * 0.051, z), sun)
	tube(0.02, 0.36, Vector3(0, 0.06, -0.36), sun)   # glowing core between the barrels
	tube(0.05, 0.03, Vector3(0, 0.06, -0.57), gold)   # gold muzzle ring
	cb(Vector3(0.104, 0.124, 0.144), Vector3(0.08, -0.03, 0.02), gold, 0.45)   # gold drum
	tube(0.04, 0.006, Vector3(0.134, -0.03, 0.02), lap, "x")   # blue sun disc
	tube(0.024, 0.008, Vector3(0.136, -0.03, 0.02), sun, "x")
	for s in [-1, 1]:
		_glyphs(s * 0.046, 0.08, -0.1, 0.1, sun, 5)
		box(Vector3(0.003, 0.006, 0.24), Vector3(s * 0.046, 0.03, 0.0), gold)


# ---------- OSSIS (person's "Boneforge collection") ----------
func _teal() -> StandardMaterial3D:
	return _glow(Color(0.35, 1.0, 0.85))


func _leather() -> StandardMaterial3D:
	return _m(Color(0.36, 0.24, 0.15), 0.0, 0.85)


## One vertebra on a barrel along Z at p: a disc with a spike on top (and small side wings).
func _vert(p: Vector3, r: float, spike := true) -> void:
	var bone := _bone()
	tube(r, r * 0.9, p, bone)
	tube(r * 0.75, r * 0.3, p + Vector3(0, 0, r * 0.6), _m(Color(0.3, 0.28, 0.25), 0.2, 0.7))
	if spike:
		cb(Vector3(r * 0.5, r * 1.3, r * 0.5), p + Vector3(0, r * 1.3, r * 0.15), bone, 0.4, Vector3(-0.35, 0, 0))
		for s in [-1, 1]:
			cb(Vector3(r * 0.9, r * 0.35, r * 0.4), p + Vector3(s * r * 1.1, 0, 0), bone, 0.4)


## Leather straps wrapped around a part along Z.
func _wraps(x0: float, y: float, z0: float, z1: float, r: float, k := 3) -> void:
	for i in k:
		var z: float = lerpf(z0, z1, (i + 0.5) / k)
		tube(r, 0.01, Vector3(x0, y, z), _leather())


## A bone charm on a chain (skull) hanging from p.
func _bone_charm(p: Vector3, r := 0.016) -> void:
	var steel := _m(Color(0.55, 0.56, 0.58), 0.8, 0.3)
	for k in 3:
		cb(Vector3(0.005, 0.013, 0.007), p + Vector3(0, -0.01 - k * 0.013, 0), steel, 0.3)
	_skull(p + Vector3(0, -0.06, 0), r, Vector3(0, -PI / 2, 0))


## MARROW REAPER (TALON): bone body, vertebra barrel with a claw muzzle, ribs over the top, teal light, bone mag sticks, skull charm
func _deco_marrow_reaper() -> void:
	var bone := _bone()
	var teal := _teal()
	for k in 6:
		_vert(Vector3(0, 0.07, -0.36 - k * 0.045), 0.022)
	for s in [-1, 1]:
		_hook(Vector3(s * 0.016, 0.07, -0.64), 0.05, 1.0 if s > 0 else -1.0, bone, 0.02, 1.4)   # the claw
		box(Vector3(0.003, 0.008, 0.2), Vector3(s * 0.03, 0.06, -0.2), teal)   # teal light under the ribs
		box(Vector3(0.004, 0.014, 0.024), Vector3(s * 0.027, 0.05, 0.18), teal)   # teal eye in the stock
	for k in 7:   # ribs arching over the top
		var z := -0.02 + k * 0.03
		for s in [-1, 1]:
			cb(Vector3(0.008, 0.05, 0.012), Vector3(s * 0.03, 0.1, z), bone, 0.4, Vector3(0, 0, s * -0.5))
		cb(Vector3(0.016, 0.02, 0.012), Vector3(0, 0.13, z), bone, 0.4)
	for s in [-1, 1]:   # magazine: two bones tied together
		cb(Vector3(0.016, 0.14, 0.024), Vector3(s * 0.009, -0.05, -0.15), bone, 0.5, Vector3(0.12, 0, 0))
	_wraps(0, -0.06, -0.16, -0.14, 0.024, 2)
	_bone_charm(Vector3(0.032, 0.03, -0.3))


## OSSUARY GOLIATH (RUMBLE): vertebra barrel with a cage muzzle, skull on top, bone carry handle, teal slots, bone drum, wrapped stock
func _deco_ossuary_goliath() -> void:
	var bone := _bone()
	var teal := _teal()
	for k in 6:
		_vert(Vector3(0, 0.07, -0.34 - k * 0.045), 0.03)
	for k in 4:
		tube(0.04, 0.014, Vector3(0, 0.07, -0.61 - k * 0.018), bone)   # cage muzzle
	_skull(Vector3(0.0, 0.14, -0.12), 0.045, Vector3(0, PI, 0))   # big skull on top, facing forward
	cb(Vector3(0.018, 0.018, 0.24), Vector3(0, 0.22, -0.12), bone, 0.5)   # bone carry handle
	for z in [-0.23, -0.01]:
		cb(Vector3(0.03, 0.03, 0.03), Vector3(0, 0.22, z), bone, 0.5)
		cb(Vector3(0.014, 0.06, 0.014), Vector3(0, 0.19, z), bone, 0.5)
	for s in [-1, 1]:
		for k in 3:
			box(Vector3(0.003, 0.022, 0.008), Vector3(s * 0.04, 0.085, -0.02 - k * 0.03), teal)   # teal slots
		box(Vector3(0.003, 0.006, 0.12), Vector3(s * 0.04, 0.03, -0.24), teal)
	_ring(Vector3(0.037, -0.045, -0.12), 0.055, 0.005, teal, Vector3(0, 0, PI / 2))   # teal ring on the drum
	_wraps(0, 0.05, 0.14, 0.24, 0.06, 3)


## VERTEBRAE REAPER (CRUSHER): a big bone barrel, rib slats on top, teal light line, bone drum with teal rings, wrapped stock
func _deco_vertebrae_reaper() -> void:
	var bone := _bone()
	var teal := _teal()
	tube(0.03, 0.3, Vector3(0, 0.08, -0.36), bone)   # the big bone barrel
	for s in [-1, 1]:
		cb(Vector3(0.036, 0.05, 0.05), Vector3(s * 0.02, 0.08, -0.52), bone, 0.5)   # the bone's knobby end
		box(Vector3(0.003, 0.01, 0.26), Vector3(s * 0.032, 0.095, -0.06), teal)    # teal light
		_ring(Vector3(s * 0.03, -0.04, -0.12), 0.045, 0.004, teal, Vector3(0, 0, PI / 2))
	for k in 6:   # rib slats on top
		cb(Vector3(0.05, 0.012, 0.014), Vector3(0, 0.12, -0.18 + k * 0.035), bone, 0.4)
	for k in 8:   # notches around the drum
		var a: float = k * TAU / 8.0
		cb(Vector3(0.062, 0.014, 0.014), Vector3(0, -0.04 + sin(a) * 0.064, -0.12 + cos(a) * 0.064), bone, 0.3, Vector3(-a, 0, 0))
	_wraps(0, 0.06, 0.16, 0.28, 0.055, 3)
	_wraps(0, -0.03, 0.05, 0.09, 0.024, 2)


func _m(c: Color, metal := 0.3, rough := 0.5) -> StandardMaterial3D:
	var key := "%s%f%f" % [c.to_html(), metal, rough]
	if mats.has(key):
		return mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	mats[key] = m
	return m


func _glow(c: Color) -> StandardMaterial3D:
	var key := "glow" + c.to_html()
	if mats.has(key):
		return mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	mats[key] = m
	return m


## Bevelled block: the side outline (Y-Z) is an octagon with cut corners,
## pushed out along X. c = how much of the corner is cut (0..0.5).
static func _cmesh(s: Vector3, c: float) -> ArrayMesh:
	var key := "%s|%f" % [s, c]
	if mesh_cache.has(key):
		return mesh_cache[key]
	var hy := s.y / 2.0
	var hz := s.z / 2.0
	var hx := s.x / 2.0
	var d: float = minf(s.y, s.z) * c
	var prof := [Vector2(-hz + d, hy), Vector2(hz - d, hy), Vector2(hz, hy - d), Vector2(hz, -hy + d),
		Vector2(hz - d, -hy), Vector2(-hz + d, -hy), Vector2(-hz, -hy + d), Vector2(-hz, hy - d)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)   # flat faces: crisp bevels
	var n := prof.size()
	for side in [-1.0, 1.0]:
		var x: float = side * hx
		var centre := Vector3(x, 0, 0)
		for i in n:
			var a: Vector2 = prof[i]
			var b: Vector2 = prof[(i + 1) % n]
			var pa := Vector3(x, a.y, a.x)
			var pb := Vector3(x, b.y, b.x)
			if side > 0:
				st.add_vertex(centre); st.add_vertex(pb); st.add_vertex(pa)
			else:
				st.add_vertex(centre); st.add_vertex(pa); st.add_vertex(pb)
	for i in n:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[(i + 1) % n]
		var a0 := Vector3(-hx, a.y, a.x)
		var a1 := Vector3(hx, a.y, a.x)
		var b0 := Vector3(-hx, b.y, b.x)
		var b1 := Vector3(hx, b.y, b.x)
		st.add_vertex(a0); st.add_vertex(b1); st.add_vertex(b0)
		st.add_vertex(a0); st.add_vertex(a1); st.add_vertex(b1)
	st.generate_normals()
	var m := st.commit()
	mesh_cache[key] = m
	return m


## Bevelled block (main building piece).
func cb(s: Vector3, p: Vector3, m: Material, c := 0.3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _cmesh(s, c)
	mi.position = p
	mi.rotation = rot
	mi.material_override = m
	add_child(mi)
	return mi


func box(s: Vector3, p: Vector3, m: Material, rot := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = s
	mi.mesh = bm
	mi.position = p
	mi.rotation = rot
	mi.material_override = m
	add_child(mi)


## A tube along Z (barrel, scope), X (drum) or Y.
func tube(r: float, length: float, p: Vector3, m: Material, axis := "z") -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = length
	cm.radial_segments = 14
	cm.rings = 0
	mi.mesh = cm
	mi.position = p
	if axis == "z":
		mi.rotation.x = PI / 2
	elif axis == "x":
		mi.rotation.z = PI / 2
	mi.material_override = m
	add_child(mi)


## Glowing line on both sides of a part.
func line2(s: Vector3, p: Vector3, half_w: float, m: Material) -> void:
	box(s, Vector3(p.x - half_w, p.y, p.z), m)
	box(s, Vector3(p.x + half_w, p.y, p.z), m)


## Pistol grip, tilted back, with a coloured side panel.
func grip(p: Vector3, m: Material, panel: Material, h := 0.11, tilt := -0.28) -> void:
	cb(Vector3(0.034, h, 0.048), p, m, 0.35, Vector3(tilt, 0, 0))
	cb(Vector3(0.038, h * 0.6, 0.03), p + Vector3(0, -0.005, 0.002), panel, 0.3, Vector3(tilt, 0, 0))


## Trigger guard and trigger in front of the grip.
func trigger(p: Vector3, m: Material) -> void:
	cb(Vector3(0.012, 0.01, 0.06), p + Vector3(0, -0.03, -0.01), m, 0.4)
	cb(Vector3(0.012, 0.035, 0.01), p + Vector3(0, -0.015, -0.04), m, 0.3)
	cb(Vector3(0.006, 0.022, 0.006), p + Vector3(0, -0.012, -0.012), m, 0.3, Vector3(0.3, 0, 0))


func _build(id: String) -> void:
	var dark := _m(Color(0.13, 0.14, 0.16), 0.35, 0.45)
	var poly := _m(Color(0.09, 0.09, 0.1), 0.0, 0.75)
	var gun_metal := _m(Color(0.3, 0.32, 0.36), 0.7, 0.35)
	var steel := _m(Color(0.66, 0.68, 0.72), 0.85, 0.25)
	match id:
		"sword":   # SWORDSMAN: straight sword, bevelled blade, gold guard, glowing edge
			var gold := _m(Color(0.85, 0.66, 0.25), 0.85, 0.3)
			var g := _glow(Color(0.6, 0.9, 1.0))
			cb(Vector3(0.012, 0.055, 0.78), Vector3(0, 0, -0.5), steel, 0.45)
			cb(Vector3(0.014, 0.014, 0.7), Vector3(0, 0, -0.48), _m(Color(0.45, 0.48, 0.52), 0.8, 0.3), 0.4)
			box(Vector3(0.004, 0.008, 0.72), Vector3(0, 0.028, -0.5), g)
			cb(Vector3(0.012, 0.04, 0.09), Vector3(0, 0, -0.93), steel, 0.5, Vector3(0.55, 0, 0))
			cb(Vector3(0.17, 0.03, 0.04), Vector3(0, 0, -0.1), gold, 0.45)
			cb(Vector3(0.03, 0.045, 0.045), Vector3(0, 0, -0.1), _m(Color(0.2, 0.5, 0.9), 0.3, 0.3), 0.4)
			tube(0.017, 0.16, Vector3(0, 0, 0.0), _m(Color(0.25, 0.14, 0.08), 0.0, 0.8))
			tube(0.025, 0.035, Vector3(0, 0, 0.09), gold)
		"scythe":  # DEATH SCYTHE (knife skin): black shaft, bone grip rings, hex joint, curved bone blade with red edge, skull charm
			var bone := _bone()
			var red := _glow(Color(1.0, 0.12, 0.05))
			tube(0.016, 0.44, Vector3(0, 0, -0.1), poly)                       # lower shaft
			tube(0.016, 0.34, Vector3(0, 0.012, -0.48), poly)                  # upper shaft (slight bend)
			for k in 5:
				tube(0.021, 0.016, Vector3(0, 0, 0.1 - k * 0.032), bone)         # segmented grip
			for k in 4:
				tube(0.02, 0.014, Vector3(0, 0.014, -0.5 - k * 0.026), bone)     # rings under the joint
			cb(Vector3(0.05, 0.075, 0.075), Vector3(0, 0.02, -0.66), dark, 0.45)    # reinforced joint
			cb(Vector3(0.006, 0.034, 0.034), Vector3(0.027, 0.02, -0.66), red, 0.45)   # red hex cores
			cb(Vector3(0.006, 0.034, 0.034), Vector3(-0.027, 0.02, -0.66), red, 0.45)
			_hook(Vector3(0, 0.05, -0.66), 0.2, 1.0, bone, 0.07, 2.1)          # the big blade, up and curving back
			_hook(Vector3(0, 0.05, -0.672), 0.185, 1.0, red, 0.014, 2.05)       # red glowing edge
			box(Vector3(0.03, 0.012, 0.004), Vector3(0, 0.1, -0.667), red)      # red slot in the blade
			_hook(Vector3(0, -0.015, -0.66), 0.06, -1.0, bone, 0.04, 1.3)      # short back spike
			tube(0.02, 0.02, Vector3(0, 0, 0.13), dark)                        # butt cap
			for k in 3:
				cb(Vector3(0.006, 0.016, 0.008), Vector3(0, -0.02 - k * 0.016, 0.14), steel, 0.3)   # chain
			_skull(Vector3(0, -0.085, 0.14), 0.02)
		"spear":   # CELESTIAL SPEAR (EXFEL knife skin): gold shaft, white grip wraps, halo ring, crystal blade with crystal wings
			var gold := _gold()
			var ivory := _m(Color(0.9, 0.87, 0.8), 0.05, 0.6)
			var cr := _crystal()
			var ice := _m(Color(0.7, 0.93, 1.0), 0.2, 0.15)
			tube(0.013, 0.86, Vector3(0, 0, -0.27), gold)                     # long gold shaft
			for k in 6:
				tube(0.018, 0.022, Vector3(0, 0, 0.09 - k * 0.03), ivory)      # white wrap at the grip
			for k in 4:
				tube(0.017, 0.02, Vector3(0, 0, -0.36 - k * 0.028), ivory)     # white wrap up the shaft
			tube(0.02, 0.02, Vector3(0, 0, -0.68), gold)                        # collar
			_ring(Vector3(0, 0, -0.71), 0.05, 0.006, _glow(Color(1.0, 0.85, 0.4)), Vector3(PI / 2, 0, 0))   # glowing halo ring
			cb(Vector3(0.03, 0.05, 0.06), Vector3(0, 0, -0.74), gold, 0.4)       # head mount
			cb(Vector3(0.012, 0.012, 0.012), Vector3(0.016, 0, -0.74), cr, 0.3)
			cb(Vector3(0.012, 0.012, 0.012), Vector3(-0.016, 0, -0.74), cr, 0.3)
			cb(Vector3(0.014, 0.055, 0.26), Vector3(0, 0, -0.9), ice, 0.45)     # crystal blade
			cb(Vector3(0.016, 0.03, 0.24), Vector3(0, 0, -0.9), cr, 0.45)       # glowing core
			cb(Vector3(0.012, 0.035, 0.08), Vector3(0, 0, -1.06), ice, 0.5, Vector3(0.6, 0, 0))   # tip
			for s in [-1, 1]:
				cb(Vector3(0.012, 0.02, 0.12), Vector3(0, s * 0.045, -0.76), gold, 0.4, Vector3(s * -0.7, 0, 0))   # gold guard prongs
				for k in 4:   # crystal wing shards
					cb(Vector3(0.008, 0.016, 0.07 + k * 0.012), Vector3(0, s * (0.06 + k * 0.02), -0.73 + k * 0.012), ice, 0.4, Vector3(s * (-0.9 + k * 0.2), 0, 0))
			cb(Vector3(0.03, 0.03, 0.05), Vector3(0, 0, 0.14), gold, 0.4)       # pommel
			for s in [-1, 1]:
				cb(Vector3(0.008, 0.02, 0.06), Vector3(0, s * 0.03, 0.15), gold, 0.4, Vector3(s * 0.7, 0, 0))   # little gold wings
			for k in 3:
				cb(Vector3(0.006, 0.016, 0.008), Vector3(0, -0.02 - k * 0.016, 0.17), steel, 0.3)   # chain
			_ring(Vector3(0, -0.085, 0.17), 0.022, 0.005, gold, Vector3(0, 0, PI / 2))   # gold ring charm
		"bonekatana": # BONEFORGE KATANA (OSSIS knife skin): bone blade with teal runes and a spine of spikes, bone guard, vertebra grip with leather, goat skull pommel
			var bone := _bone()
			var teal := _teal()
			var leather := _leather()
			for i in 6:   # long bone blade, a little curved
				var z := -0.1 - i * 0.12
				var y := 0.004 * i * i
				cb(Vector3(0.01, 0.045, 0.135), Vector3(0, y, z), bone, 0.3, Vector3(atan(0.067 * i), 0, 0))
				cb(Vector3(0.014, 0.018, 0.03), Vector3(0, y + 0.03, z), bone, 0.4, Vector3(-0.5, 0, 0))   # spine spikes on the back
				for s in [-1, 1]:
					box(Vector3(0.002, 0.008, 0.05), Vector3(s * 0.0055, y - 0.004, z + 0.02), teal, Vector3(atan(0.067 * i), 0, 0))   # runes
			cb(Vector3(0.01, 0.03, 0.08), Vector3(0, 0.125, -0.78), bone, 0.5, Vector3(0.7, 0, 0))   # tip
			cb(Vector3(0.05, 0.08, 0.025), Vector3(0, 0.005, -0.045), bone, 0.5)   # bone guard
			for s in [-1, 1]:
				cb(Vector3(0.012, 0.012, 0.012), Vector3(s * 0.02, 0.02, -0.045), _m(Color(0.2, 0.18, 0.16), 0.0, 0.9), 0.4)
			for k in 5:
				tube(0.017, 0.022, Vector3(0, 0, -0.01 + k * 0.03), bone)   # vertebra grip
				cb(Vector3(0.008, 0.016, 0.008), Vector3(0, 0.02, -0.01 + k * 0.03), bone, 0.3)
			_wraps(0, 0, 0.0, 0.12, 0.019, 3)
			_skull(Vector3(0, 0.012, 0.17), 0.026, Vector3(0, PI, 0))   # goat skull pommel
			for s in [-1, 1]:
				_hook(Vector3(s * 0.018, 0.035, 0.17), 0.03, 1.0, _m(Color(0.32, 0.28, 0.24), 0.1, 0.6), 0.012, 1.8)   # horns
			for k in 3:
				cb(Vector3(0.012, 0.012, 0.016), Vector3(0, -0.03 - k * 0.02, 0.18), bone, 0.4)   # vertebra chain
			cb(Vector3(0.01, 0.05, 0.01), Vector3(0, -0.11, 0.18), bone, 0.5)
			cb(Vector3(0.02, 0.012, 0.014), Vector3(0, -0.14, 0.18), bone, 0.5)
		"khopesh": # KHOPESH OF THE SUN (HYDROX knife skin): dark curved blade with glowing glyphs, gold guard, wrapped grip, scarab pommel, ankh charm
			var gold := _gold()
			var blade := _m(Color(0.16, 0.15, 0.15), 0.7, 0.3)
			var sun := _sun()
			var wrap := _m(Color(0.4, 0.25, 0.13), 0.0, 0.8)
			var pts: Array = [Vector3(0, 0, -0.05), Vector3(0, 0.0, -0.22)]
			for i in range(1, 9):   # the sickle curve: forward, up and hooking back
				var t: float = 2.4 * i / 8.0
				pts.append(Vector3(0, 0.11 - 0.11 * cos(t), -0.22 - 0.11 * sin(t)))
			for i in pts.size() - 1:
				var p0: Vector3 = pts[i]
				var p1: Vector3 = pts[i + 1]
				var dv: Vector3 = p1 - p0
				var rot := Vector3(atan2(-dv.y, dv.z), 0, 0)
				var w: float = 0.045 if i < pts.size() - 3 else 0.03
				cb(Vector3(0.008, w, dv.length() * 1.1), (p0 + p1) / 2.0, blade, 0.3, rot)
				for sx in [-1, 1]:
					box(Vector3(0.002, 0.008, dv.length() * 0.6), (p0 + p1) / 2.0 + Vector3(sx * 0.005, 0, 0), sun, rot)   # glowing glyph line
			cb(Vector3(0.06, 0.02, 0.025), Vector3(0, 0, -0.045), gold, 0.4)   # gold guard
			for k in 4:
				tube(0.016, 0.02, Vector3(0, 0, 0.0 + k * 0.024), wrap)        # wrapped grip
			cb(Vector3(0.03, 0.026, 0.03), Vector3(0, 0, 0.1), gold, 0.5)       # scarab pommel
			cb(Vector3(0.02, 0.018, 0.02), Vector3(0, 0.012, 0.1), _lapis(), 0.5)
			box(Vector3(0.004, 0.02, 0.004), Vector3(0, -0.035, 0.11), gold)     # ankh charm
			box(Vector3(0.014, 0.004, 0.004), Vector3(0, -0.03, 0.11), gold)
			_ring(Vector3(0, -0.02, 0.11), 0.006, 0.002, gold, Vector3(0, 0, PI / 2))
		"knife":   # combat knife: bevelled light blade, red edge glow, black grip
			var kb := _m(Color(0.8, 0.82, 0.86), 0.5, 0.3)
			var g := _glow(Color(1.0, 0.3, 0.25))
			cb(Vector3(0.012, 0.055, 0.25), Vector3(0, 0.006, -0.18), kb, 0.45)
			cb(Vector3(0.01, 0.03, 0.07), Vector3(0, 0.02, -0.32), kb, 0.5, Vector3(0.5, 0, 0))
			box(Vector3(0.003, 0.006, 0.2), Vector3(0, -0.02, -0.17), g)
			cb(Vector3(0.07, 0.018, 0.025), Vector3(0, 0, -0.055), dark, 0.4)
			cb(Vector3(0.026, 0.036, 0.11), Vector3(0, -0.002, 0.0), poly, 0.45)
			cb(Vector3(0.03, 0.02, 0.06), Vector3(0, -0.002, 0.0), _m(Color(0.75, 0.2, 0.2), 0.2, 0.5), 0.4)
		"spark":   # compact pistol: white slide, black frame, cyan lines
			var body := _m(Color(0.88, 0.9, 0.93), 0.15, 0.4)
			var g := _glow(Color(0.3, 0.95, 1.0))
			cb(Vector3(0.036, 0.05, 0.21), Vector3(0, 0.074, -0.06), body, 0.35)
			cb(Vector3(0.032, 0.034, 0.18), Vector3(0, 0.035, -0.055), dark, 0.3)
			grip(Vector3(0, -0.015, 0.012), poly, _m(Color(0.2, 0.7, 0.8), 0.2, 0.5))
			trigger(Vector3(0, 0.03, -0.01), dark)
			line2(Vector3(0.003, 0.006, 0.15), Vector3(0, 0.062, -0.07), 0.0185, g)
			tube(0.009, 0.02, Vector3(0, 0.072, -0.172), dark)
			cb(Vector3(0.012, 0.012, 0.012), Vector3(0, 0.104, -0.155), dark, 0.3)
			cb(Vector3(0.024, 0.012, 0.016), Vector3(0, 0.104, 0.035), dark, 0.3)
			for k in 4:
				box(Vector3(0.038, 0.034, 0.003), Vector3(0, 0.078, 0.01 + k * 0.009), dark)
		"snub":    # tiny double-barrel: orange frame, steel barrels, wood grip
			var body := _m(Color(0.95, 0.55, 0.2), 0.2, 0.45)
			var g := _glow(Color(1.0, 0.75, 0.3))
			tube(0.017, 0.18, Vector3(-0.017, 0.064, -0.11), steel)
			tube(0.017, 0.18, Vector3(0.017, 0.064, -0.11), steel)
			cb(Vector3(0.07, 0.016, 0.16), Vector3(0, 0.086, -0.1), body, 0.4)
			cb(Vector3(0.074, 0.05, 0.08), Vector3(0, 0.052, 0.0), dark, 0.35)
			grip(Vector3(0, -0.02, 0.04), _m(Color(0.42, 0.25, 0.13), 0.0, 0.7), body, 0.115, -0.45)
			trigger(Vector3(0, 0.03, 0.02), dark)
			box(Vector3(0.074, 0.006, 0.012), Vector3(0, 0.096, -0.18), g)
			cb(Vector3(0.02, 0.025, 0.03), Vector3(0, 0.095, 0.035), dark, 0.35, Vector3(-0.5, 0, 0))
		"thunder": # heavy revolver: navy frame, gold cylinder, ribbed barrel
			var body := _m(Color(0.16, 0.22, 0.36), 0.45, 0.35)
			var gold := _m(Color(0.86, 0.66, 0.22), 0.9, 0.3)
			var g := _glow(Color(1.0, 0.85, 0.3))
			tube(0.015, 0.22, Vector3(0, 0.072, -0.15), steel)
			cb(Vector3(0.026, 0.03, 0.22), Vector3(0, 0.094, -0.15), body, 0.4)
			box(Vector3(0.004, 0.006, 0.2), Vector3(0, 0.111, -0.15), g)
			tube(0.032, 0.055, Vector3(0, 0.062, -0.018), gold)
			for k in 6:
				var a := TAU * k / 6.0
				tube(0.006, 0.057, Vector3(sin(a) * 0.022, 0.062 + cos(a) * 0.022, -0.018), dark)
			cb(Vector3(0.036, 0.06, 0.07), Vector3(0, 0.058, 0.03), body, 0.35)
			grip(Vector3(0, -0.012, 0.055), _m(Color(0.42, 0.25, 0.13), 0.0, 0.7), gold, 0.12, -0.4)
			trigger(Vector3(0, 0.03, 0.03), dark)
			cb(Vector3(0.012, 0.02, 0.012), Vector3(0, 0.115, -0.25), dark, 0.3)
		"hornet":  # SMG: yellow upper, black lower, stubby stock, yellow lines
			var body := _m(Color(0.95, 0.78, 0.18), 0.2, 0.45)
			var g := _glow(Color(1.0, 0.9, 0.3))
			cb(Vector3(0.05, 0.06, 0.32), Vector3(0, 0.08, -0.1), body, 0.35)
			cb(Vector3(0.046, 0.04, 0.26), Vector3(0, 0.035, -0.09), dark, 0.3)
			tube(0.013, 0.1, Vector3(0, 0.075, -0.3), dark)
			tube(0.02, 0.05, Vector3(0, 0.075, -0.33), poly)
			cb(Vector3(0.03, 0.15, 0.042), Vector3(0, -0.05, -0.12), poly, 0.35, Vector3(0.15, 0, 0))
			cb(Vector3(0.034, 0.02, 0.046), Vector3(0, -0.125, -0.13), body, 0.4, Vector3(0.15, 0, 0))
			grip(Vector3(0, -0.015, 0.0), poly, body)
			trigger(Vector3(0, 0.02, -0.03), dark)
			cb(Vector3(0.03, 0.05, 0.13), Vector3(0, 0.06, 0.12), dark, 0.4)
			cb(Vector3(0.034, 0.08, 0.025), Vector3(0, 0.045, 0.19), poly, 0.4)
			line2(Vector3(0.003, 0.008, 0.22), Vector3(0, 0.085, -0.11), 0.026, g)
			cb(Vector3(0.026, 0.024, 0.08), Vector3(0, 0.122, -0.06), dark, 0.4)
			box(Vector3(0.02, 0.012, 0.004), Vector3(0, 0.125, -0.1), _glow(Color(1.0, 0.3, 0.2)))
		"blitz":   # boxy SMG: red/black, mag in the grip, top rail glow
			var body := _m(Color(0.85, 0.2, 0.22), 0.2, 0.45)
			var g := _glow(Color(1.0, 0.35, 0.35))
			cb(Vector3(0.056, 0.09, 0.24), Vector3(0, 0.06, -0.07), dark, 0.25)
			cb(Vector3(0.06, 0.04, 0.16), Vector3(0, 0.07, -0.1), body, 0.35)
			tube(0.012, 0.08, Vector3(0, 0.07, -0.23), steel)
			tube(0.02, 0.04, Vector3(0, 0.07, -0.26), poly)
			cb(Vector3(0.032, 0.2, 0.04), Vector3(0, -0.06, -0.015), poly, 0.3)
			cb(Vector3(0.036, 0.025, 0.044), Vector3(0, -0.16, -0.015), body, 0.4)
			trigger(Vector3(0, 0.0, -0.05), dark)
			box(Vector3(0.022, 0.008, 0.2), Vector3(0, 0.109, -0.07), g)
			cb(Vector3(0.024, 0.02, 0.012), Vector3(0, 0.12, -0.16), dark, 0.3)
			cb(Vector3(0.024, 0.02, 0.012), Vector3(0, 0.12, 0.02), dark, 0.3)
			cb(Vector3(0.012, 0.012, 0.12), Vector3(-0.018, 0.075, 0.1), steel, 0.4)
			cb(Vector3(0.012, 0.012, 0.12), Vector3(0.018, 0.075, 0.1), steel, 0.4)
			cb(Vector3(0.05, 0.07, 0.02), Vector3(0, 0.06, 0.165), poly, 0.4)
		"boomer":  # pump shotgun: teal receiver, wood stock + pump, orange bead
			var body := _m(Color(0.18, 0.52, 0.55), 0.3, 0.4)
			var wood := _m(Color(0.5, 0.3, 0.16), 0.0, 0.65)
			var g := _glow(Color(1.0, 0.55, 0.15))
			tube(0.021, 0.5, Vector3(0, 0.08, -0.31), steel)
			tube(0.017, 0.38, Vector3(0, 0.045, -0.25), dark)
			cb(Vector3(0.054, 0.05, 0.13), Vector3(0, 0.045, -0.3), wood, 0.4)
			for k in 4:
				box(Vector3(0.056, 0.004, 0.006), Vector3(0, 0.07, -0.35 + k * 0.03), dark)
			cb(Vector3(0.056, 0.085, 0.16), Vector3(0, 0.065, -0.01), body, 0.3)
			line2(Vector3(0.003, 0.006, 0.12), Vector3(0, 0.08, -0.01), 0.029, g)
			grip(Vector3(0, -0.02, 0.06), poly, body, 0.1, -0.35)
			trigger(Vector3(0, 0.02, 0.03), dark)
			cb(Vector3(0.048, 0.1, 0.26), Vector3(0, 0.035, 0.2), wood, 0.4, Vector3(0.12, 0, 0))
			cb(Vector3(0.05, 0.11, 0.02), Vector3(0, 0.02, 0.33), poly, 0.4, Vector3(0.12, 0, 0))
			tube(0.006, 0.01, Vector3(0, 0.105, -0.55), g, "y")
		"standard": # everyday rifle: grey-white body, blue panels, blue light
			var body := _m(Color(0.82, 0.84, 0.88), 0.2, 0.4)
			var blue := _m(Color(0.2, 0.42, 0.85), 0.3, 0.4)
			var g := _glow(Color(0.35, 0.75, 1.0))
			cb(Vector3(0.05, 0.065, 0.3), Vector3(0, 0.075, -0.08), body, 0.3)
			cb(Vector3(0.046, 0.05, 0.22), Vector3(0, 0.035, -0.12), dark, 0.3)
			cb(Vector3(0.054, 0.05, 0.16), Vector3(0, 0.07, -0.27), blue, 0.4)
			tube(0.012, 0.18, Vector3(0, 0.07, -0.42), dark)
			cb(Vector3(0.026, 0.026, 0.05), Vector3(0, 0.07, -0.52), poly, 0.4)
			cb(Vector3(0.032, 0.14, 0.05), Vector3(0, -0.04, -0.12), poly, 0.3, Vector3(0.22, 0, 0))
			grip(Vector3(0, -0.015, 0.0), poly, blue)
			trigger(Vector3(0, 0.02, -0.03), dark)
			cb(Vector3(0.044, 0.06, 0.12), Vector3(0, 0.07, 0.12), dark, 0.35)
			cb(Vector3(0.046, 0.1, 0.1), Vector3(0, 0.05, 0.22), body, 0.4)
			cb(Vector3(0.05, 0.11, 0.02), Vector3(0, 0.045, 0.28), poly, 0.4)
			cb(Vector3(0.03, 0.035, 0.09), Vector3(0, 0.125, -0.07), dark, 0.4)
			box(Vector3(0.024, 0.02, 0.003), Vector3(0, 0.13, -0.116), _glow(Color(0.6, 0.9, 1.0)))
			line2(Vector3(0.003, 0.007, 0.24), Vector3(0, 0.06, -0.1), 0.026, g)
		"talon":   # battle rifle: olive and black, long rail, green lights
			var body := _m(Color(0.36, 0.42, 0.28), 0.2, 0.5)
			var g := _glow(Color(0.4, 1.0, 0.5))
			cb(Vector3(0.056, 0.08, 0.42), Vector3(0, 0.07, -0.13), body, 0.28)
			cb(Vector3(0.05, 0.04, 0.3), Vector3(0, 0.025, -0.1), dark, 0.3)
			tube(0.015, 0.24, Vector3(0, 0.07, -0.46), steel)
			cb(Vector3(0.036, 0.036, 0.07), Vector3(0, 0.07, -0.6), dark, 0.4)
			cb(Vector3(0.036, 0.13, 0.065), Vector3(0, -0.04, -0.15), poly, 0.3, Vector3(0.12, 0, 0))
			grip(Vector3(0, -0.02, 0.0), poly, body)
			trigger(Vector3(0, 0.01, -0.03), dark)
			cb(Vector3(0.05, 0.1, 0.22), Vector3(0, 0.045, 0.18), dark, 0.35)
			cb(Vector3(0.052, 0.12, 0.025), Vector3(0, 0.04, 0.3), poly, 0.4)
			cb(Vector3(0.03, 0.018, 0.38), Vector3(0, 0.12, -0.13), gun_metal, 0.3)
			for k in 10:
				box(Vector3(0.032, 0.006, 0.006), Vector3(0, 0.13, -0.3 + k * 0.036), dark)
			line2(Vector3(0.003, 0.008, 0.18), Vector3(0, 0.075, -0.24), 0.028, g)
			box(Vector3(0.058, 0.01, 0.04), Vector3(0, 0.045, 0.18), g)
		"flick":   # machine pistol: red slide, black frame, long mag, red lines
			var body := _m(Color(0.82, 0.18, 0.2), 0.2, 0.45)
			var g := _glow(Color(1.0, 0.35, 0.3))
			cb(Vector3(0.036, 0.04, 0.2), Vector3(0, 0.07, -0.05), body, 0.35)
			cb(Vector3(0.034, 0.03, 0.17), Vector3(0, 0.038, -0.04), dark, 0.3)
			tube(0.009, 0.05, Vector3(0, 0.07, -0.17), dark)
			cb(Vector3(0.03, 0.03, 0.04), Vector3(0, 0.07, -0.16), poly, 0.4)
			grip(Vector3(0, -0.02, 0.02), poly, body, 0.12)
			cb(Vector3(0.026, 0.09, 0.034), Vector3(0, -0.1, 0.03), dark, 0.3, Vector3(-0.28, 0, 0))
			trigger(Vector3(0, 0.02, -0.02), dark)
			line2(Vector3(0.003, 0.006, 0.15), Vector3(0, 0.072, -0.05), 0.019, g)
			cb(Vector3(0.026, 0.02, 0.05), Vector3(0, 0.035, -0.12), body, 0.4)
		"razor":   # SMG: teal and grey, square body, side mag, folding stock
			var body := _m(Color(0.16, 0.6, 0.58), 0.25, 0.45)
			var grey := _m(Color(0.6, 0.62, 0.66), 0.4, 0.4)
			var g := _glow(Color(0.3, 1.0, 0.9))
			cb(Vector3(0.05, 0.07, 0.3), Vector3(0, 0.07, -0.08), body, 0.3)
			cb(Vector3(0.046, 0.03, 0.24), Vector3(0, 0.025, -0.08), grey, 0.3)
			tube(0.012, 0.12, Vector3(0, 0.07, -0.29), dark)
			cb(Vector3(0.034, 0.034, 0.06), Vector3(0, 0.07, -0.33), poly, 0.4)
			cb(Vector3(0.024, 0.13, 0.04), Vector3(0, -0.05, -0.16), poly, 0.3)
			grip(Vector3(0, -0.02, 0.02), poly, body)
			trigger(Vector3(0, 0.015, -0.01), dark)
			cb(Vector3(0.012, 0.012, 0.2), Vector3(0.018, 0.06, 0.18), dark, 0.2)
			cb(Vector3(0.012, 0.012, 0.2), Vector3(-0.018, 0.06, 0.18), dark, 0.2)
			cb(Vector3(0.05, 0.08, 0.02), Vector3(0, 0.05, 0.28), grey, 0.4)
			line2(Vector3(0.003, 0.008, 0.24), Vector3(0, 0.08, -0.08), 0.026, g)
			cb(Vector3(0.03, 0.03, 0.08), Vector3(0, 0.12, -0.05), dark, 0.4)
		"crusher": # auto shotgun: olive and black, drum mag, wide muzzle
			var body := _m(Color(0.42, 0.46, 0.28), 0.2, 0.55)
			var g := _glow(Color(1.0, 0.6, 0.2))
			cb(Vector3(0.06, 0.08, 0.36), Vector3(0, 0.07, -0.06), body, 0.35)
			tube(0.02, 0.24, Vector3(0, 0.08, -0.36), dark)
			cb(Vector3(0.06, 0.05, 0.06), Vector3(0, 0.08, -0.48), poly, 0.4)
			tube(0.065, 0.05, Vector3(0, -0.04, -0.12), dark, "x")
			tube(0.035, 0.054, Vector3(0, -0.04, -0.12), body, "x")
			grip(Vector3(0, -0.02, 0.06), poly, body)
			trigger(Vector3(0, 0.02, 0.03), dark)
			cb(Vector3(0.05, 0.1, 0.16), Vector3(0, 0.05, 0.22), dark, 0.4)
			line2(Vector3(0.003, 0.008, 0.28), Vector3(0, 0.09, -0.06), 0.031, g)
			cb(Vector3(0.016, 0.016, 0.3), Vector3(0, 0.12, -0.12), poly, 0.3)
		"nova":    # marksman rifle: white and orange, long barrel, small scope
			var body := _m(Color(0.92, 0.92, 0.94), 0.15, 0.4)
			var orange := _m(Color(0.95, 0.5, 0.15), 0.3, 0.4)
			var g := _glow(Color(1.0, 0.65, 0.25))
			cb(Vector3(0.05, 0.07, 0.32), Vector3(0, 0.07, -0.06), body, 0.3)
			cb(Vector3(0.054, 0.05, 0.16), Vector3(0, 0.065, -0.28), orange, 0.4)
			tube(0.012, 0.26, Vector3(0, 0.07, -0.48), dark)
			cb(Vector3(0.03, 0.03, 0.05), Vector3(0, 0.07, -0.62), poly, 0.4)
			tube(0.022, 0.16, Vector3(0, 0.135, -0.08), dark)
			tube(0.026, 0.03, Vector3(0, 0.135, -0.17), orange)
			cb(Vector3(0.03, 0.12, 0.045), Vector3(0, -0.04, -0.1), poly, 0.3, Vector3(0.12, 0, 0))
			grip(Vector3(0, -0.015, 0.03), poly, orange)
			trigger(Vector3(0, 0.02, 0.0), dark)
			cb(Vector3(0.046, 0.1, 0.2), Vector3(0, 0.045, 0.2), body, 0.4, Vector3(0.05, 0, 0))
			cb(Vector3(0.05, 0.11, 0.02), Vector3(0, 0.035, 0.3), orange, 0.4)
			line2(Vector3(0.003, 0.008, 0.26), Vector3(0, 0.08, -0.08), 0.026, g)
		"hawk":    # light sniper: black and gold, slim body, long scope, thin stock
			var body := _m(Color(0.16, 0.16, 0.18), 0.4, 0.4)
			var gold := _m(Color(0.9, 0.72, 0.25), 0.7, 0.3)
			var g := _glow(Color(1.0, 0.85, 0.35))
			tube(0.013, 0.5, Vector3(0, 0.07, -0.44), dark)
			cb(Vector3(0.04, 0.035, 0.05), Vector3(0, 0.07, -0.7), gold, 0.4)
			cb(Vector3(0.048, 0.065, 0.3), Vector3(0, 0.06, -0.05), body, 0.3)
			cb(Vector3(0.05, 0.035, 0.14), Vector3(0, 0.05, -0.24), gold, 0.4)
			tube(0.025, 0.3, Vector3(0, 0.135, -0.08), dark)
			tube(0.03, 0.04, Vector3(0, 0.135, -0.24), gold)
			tube(0.028, 0.03, Vector3(0, 0.135, 0.07), gold)
			tube(0.026, 0.004, Vector3(0, 0.135, -0.262), g)
			grip(Vector3(0, -0.02, 0.04), poly, gold)
			trigger(Vector3(0, 0.02, 0.01), dark)
			cb(Vector3(0.026, 0.08, 0.04), Vector3(0, -0.01, -0.07), poly, 0.3)
			cb(Vector3(0.02, 0.07, 0.26), Vector3(0, 0.03, 0.22), body, 0.3, Vector3(0.08, 0, 0))
			cb(Vector3(0.044, 0.11, 0.02), Vector3(0, 0.03, 0.35), gold, 0.4)
			line2(Vector3(0.003, 0.007, 0.22), Vector3(0, 0.07, -0.05), 0.025, g)
		"titan":   # minigun: six barrels, big ammo box, carry handle
			var body := _m(Color(0.35, 0.36, 0.4), 0.6, 0.35)
			var red := _m(Color(0.75, 0.15, 0.12), 0.3, 0.45)
			var g := _glow(Color(1.0, 0.3, 0.2))
			for k in 6:
				var a: float = k * TAU / 6.0
				tube(0.011, 0.42, Vector3(cos(a) * 0.03, 0.06 + sin(a) * 0.03, -0.36), dark)
			tube(0.048, 0.03, Vector3(0, 0.06, -0.2), body)
			tube(0.048, 0.03, Vector3(0, 0.06, -0.55), body)
			cb(Vector3(0.09, 0.1, 0.26), Vector3(0, 0.06, 0.0), body, 0.35)
			cb(Vector3(0.1, 0.12, 0.14), Vector3(0.08, -0.03, 0.02), red, 0.4)
			cb(Vector3(0.02, 0.05, 0.14), Vector3(0, 0.15, -0.02), dark, 0.3)
			grip(Vector3(0, -0.04, 0.1), poly, red)
			trigger(Vector3(0, 0.0, 0.07), dark)
			cb(Vector3(0.07, 0.08, 0.08), Vector3(0, 0.05, 0.16), dark, 0.4)
			line2(Vector3(0.003, 0.01, 0.2), Vector3(0, 0.07, 0.0), 0.046, g)
		"longshot": # sniper: purple and white, big scope, bipod, muzzle brake
			var body := _m(Color(0.9, 0.9, 0.94), 0.2, 0.4)
			var purple := _m(Color(0.45, 0.22, 0.75), 0.3, 0.4)
			var g := _glow(Color(0.85, 0.35, 1.0))
			tube(0.015, 0.62, Vector3(0, 0.07, -0.48), dark)
			cb(Vector3(0.05, 0.04, 0.06), Vector3(0, 0.07, -0.81), poly, 0.4)
			line2(Vector3(0.002, 0.026, 0.008), Vector3(0, 0.07, -0.8), 0.026, g)
			cb(Vector3(0.056, 0.075, 0.32), Vector3(0, 0.06, -0.05), body, 0.3)
			cb(Vector3(0.058, 0.04, 0.2), Vector3(0, 0.045, -0.26), purple, 0.4)
			tube(0.03, 0.26, Vector3(0, 0.14, -0.08), dark)
			tube(0.036, 0.05, Vector3(0, 0.14, -0.22), purple)
			tube(0.034, 0.04, Vector3(0, 0.14, 0.06), purple)
			tube(0.031, 0.004, Vector3(0, 0.14, -0.246), g)
			cb(Vector3(0.014, 0.04, 0.025), Vector3(0, 0.105, -0.14), dark, 0.3)
			cb(Vector3(0.014, 0.04, 0.025), Vector3(0, 0.105, 0.0), dark, 0.3)
			grip(Vector3(0, -0.02, 0.04), poly, purple)
			trigger(Vector3(0, 0.02, 0.01), dark)
			cb(Vector3(0.03, 0.09, 0.05), Vector3(0, -0.02, -0.06), poly, 0.3)
			cb(Vector3(0.046, 0.1, 0.24), Vector3(0, 0.045, 0.22), body, 0.4, Vector3(0.06, 0, 0))
			cb(Vector3(0.05, 0.12, 0.025), Vector3(0, 0.035, 0.345), purple, 0.4)
			cb(Vector3(0.05, 0.02, 0.1), Vector3(0, 0.105, 0.17), purple, 0.4)
			line2(Vector3(0.003, 0.007, 0.2), Vector3(0, 0.07, -0.04), 0.0285, g)
			cb(Vector3(0.01, 0.13, 0.01), Vector3(-0.022, 0.0, -0.45), dark, 0.3, Vector3(0, 0, 0.3))
			cb(Vector3(0.01, 0.13, 0.01), Vector3(0.022, 0.0, -0.45), dark, 0.3, Vector3(0, 0, -0.3))
		_:   # "rumble": heavy gun: orange/black, drum, carry handle, wide barrel
			var body := _m(Color(0.95, 0.45, 0.12), 0.2, 0.45)
			var g := _glow(Color(1.0, 0.45, 0.1))
			cb(Vector3(0.074, 0.1, 0.44), Vector3(0, 0.06, -0.12), dark, 0.25)
			cb(Vector3(0.078, 0.05, 0.3), Vector3(0, 0.085, -0.1), body, 0.35)
			tube(0.022, 0.3, Vector3(0, 0.07, -0.48), steel)
			tube(0.034, 0.1, Vector3(0, 0.07, -0.6), dark)
			for k in 4:
				tube(0.036, 0.01, Vector3(0, 0.07, -0.57 - k * 0.022), body)
			tube(0.075, 0.07, Vector3(0, -0.045, -0.12), dark, "x")
			tube(0.05, 0.072, Vector3(0, -0.045, -0.12), body, "x")
			tube(0.022, 0.074, Vector3(0, -0.045, -0.12), g, "x")
			grip(Vector3(0, -0.02, 0.06), poly, body)
			trigger(Vector3(0, 0.02, 0.03), dark)
			cb(Vector3(0.022, 0.03, 0.18), Vector3(0, 0.15, -0.12), poly, 0.45)
			cb(Vector3(0.022, 0.04, 0.02), Vector3(0, 0.125, -0.2), poly, 0.3)
			cb(Vector3(0.022, 0.04, 0.02), Vector3(0, 0.125, -0.04), poly, 0.3)
			cb(Vector3(0.056, 0.11, 0.18), Vector3(0, 0.05, 0.19), body, 0.4)
			cb(Vector3(0.06, 0.12, 0.025), Vector3(0, 0.045, 0.29), poly, 0.4)
			line2(Vector3(0.003, 0.01, 0.26), Vector3(0, 0.04, -0.14), 0.038, g)
