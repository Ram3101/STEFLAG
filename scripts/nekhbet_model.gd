extends "res://scripts/annie_model.gd"
## NEKHBET, the Guardian of the Tomb (person's concept sheet, 2026-12-31): gold jackal helmet with tall
## ears and glowing teal eyes over a black face mask, long black braids with gold beads, gold collar
## with teal gems and a scarab, dark armour with gold trim, gold pauldrons, ankh on the belt with
## leather pouches, wrapped arms, gold bracers with teal gems, fingerless gloves, dark split skirt with
## a gold front panel and teal glyph bands, wrapped legs, gold knee and shin guards, sandals, and a
## curved khopesh sword in her right hand. Same joints and animation as Kai. NOT in the game yet.


func _init() -> void:
	super()
	name = "Nekhbet"


func _glow(c: Color, e := 1.3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	return m


func _build() -> void:
	var skin_c := Color(0.62, 0.44, 0.32)
	var skin := _mat(skin_c, 0.6)
	var gold := _mat(Color(0.83, 0.64, 0.3), 0.35, 0.75)
	var gold_d := _mat(Color(0.6, 0.45, 0.2), 0.45, 0.7)
	var armor := _mat(Color(0.1, 0.1, 0.13), 0.55, 0.3)
	var armor_l := _mat(Color(0.17, 0.17, 0.21), 0.5, 0.3)
	var cloth := _mat(Color(0.13, 0.12, 0.2), 0.9)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cloth_d := _mat(Color(0.08, 0.08, 0.12), 0.9)
	cloth_d.cull_mode = BaseMaterial3D.CULL_DISABLED
	var linen := _mat(Color(0.72, 0.62, 0.45), 0.95)
	linen.cull_mode = BaseMaterial3D.CULL_DISABLED
	var wrap := _mat(Color(0.55, 0.48, 0.38), 0.95)
	var leather := _mat(Color(0.33, 0.24, 0.16), 0.8)
	var leather_d := _mat(Color(0.22, 0.16, 0.11), 0.8)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.5)
	var hairc := _mat(Color(0.05, 0.04, 0.04), 0.6)
	var blade := _mat(Color(0.78, 0.8, 0.82), 0.2, 0.85)
	var teal := _glow(Color(0.1, 0.8, 0.78), 0.55)
	var teal_d := _glow(Color(0.06, 0.5, 0.5), 0.35)
	const HIP := 0.9
	const KNEE := 0.5

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.17), Vector3(0, -0.02, 0), black, Vector3(1.1, 0.62, 0.82))
	# belt: leather with gold buckle, an ankh hanging in front, pouches around
	p(hips, Y(0.185, 0.185, 0.05), Vector3(0, 0.96 - HIP, 0), leather, Vector3(1.05, 1, 0.84))
	p(hips, Y(0.188, 0.188, 0.012), Vector3(0, 0.985 - HIP, 0), gold_d, Vector3(1.05, 1, 0.84))
	p(hips, B(0.06, 0.05, 0.02), Vector3(0, 0.96 - HIP, 0.16), gold)
	var ak := Vector3(0, 0.87 - HIP, 0.17)   # ankh
	p(hips, Y(0.03, 0.03, 0.012), ak + Vector3(0, 0.055, 0), gold, Vector3(0.9, 1, 1.3), Vector3(90, 0, 0))
	p(hips, B(0.012, 0.09, 0.012), ak + Vector3(0, -0.01, 0), gold)
	p(hips, B(0.075, 0.012, 0.012), ak + Vector3(0, 0.025, 0), gold)
	for ang in [-115.0, -60.0, 60.0, 115.0, 165.0, -165.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.2, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.165)
		var ry := rad_to_deg(atan2(bp.x, bp.z))
		p(hips, B(0.07, 0.085, 0.045), bp, leather_d, Vector3.ONE, Vector3(0, ry, 0))
		p(hips, B(0.072, 0.02, 0.048), bp + Vector3(0, 0.035, 0), leather, Vector3.ONE, Vector3(0, ry, 0))
	# skirt: dark split panels with teal glyph bands, gold front panel with linen under it
	p(hips, B(0.13, 0.44, 0.012), Vector3(0, 0.72 - HIP, 0.17), linen, Vector3.ONE, Vector3(-6, 0, 0))
	p(hips, B(0.1, 0.32, 0.014), Vector3(0, 0.78 - HIP, 0.178), cloth_d, Vector3.ONE, Vector3(-6, 0, 0))
	p(hips, B(0.016, 0.3, 0.016), Vector3(-0.05, 0.78 - HIP, 0.182), gold, Vector3.ONE, Vector3(-6, 0, 0))
	p(hips, B(0.016, 0.3, 0.016), Vector3(0.05, 0.78 - HIP, 0.182), gold, Vector3.ONE, Vector3(-6, 0, 0))
	for k in 4:   # glyphs down the front panel
		p(hips, B(0.035, 0.025, 0.006), Vector3(0, 0.88 - k * 0.06 - HIP, 0.19 - k * 0.006), teal_d, Vector3.ONE, Vector3(-6, 0, 0))
	for side in [-1, 1]:
		for k in 3:   # side and back panels, longer at the back (calf length)
			var ang2: float = side * (70.0 + k * 45.0)
			var ln := 0.48 + k * 0.08
			var pp := Vector3(sin(deg_to_rad(ang2)) * 0.2, 0.96 - ln / 2.0 - HIP, cos(deg_to_rad(ang2)) * 0.17)
			var rot := Vector3(-8 if k == 2 else 0, ang2, side * 4)
			p(hips, B(0.15, ln, 0.012), pp, cloth if k != 1 else cloth_d, Vector3.ONE, rot)
			p(hips, B(0.15, 0.035, 0.014), pp + Vector3(0, -ln / 2.0 + 0.04, 0), gold_d, Vector3.ONE, rot)
			p(hips, B(0.13, 0.02, 0.016), pp + Vector3(0, -ln / 2.0 + 0.075, 0), teal_d, Vector3.ONE, rot)

	# ---- legs: wrapped linen, gold knee caps, gold shin guards with teal gem, sandals ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, 0, 0))
		p(hip, C(0.09, 0.44), Vector3(0, 0.7 - HIP, 0), black)
		for k in 4:
			p(hip, Y(0.093, 0.093, 0.022), Vector3(0, 0.62 - k * 0.07 - HIP, 0), wrap, Vector3.ONE, Vector3(0, 0, s * 6))
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.075), Vector3(0, 0, 0.005), black)
		p(knee, S(0.072), Vector3(0, 0.01, 0.05), gold, Vector3(1.0, 1.1, 0.6))
		p(knee, C(0.07, 0.32), Vector3(0, 0.3 - KNEE, 0), wrap)
		p(knee, B(0.1, 0.28, 0.045), Vector3(0, 0.24 - KNEE, 0.06), gold)            # shin guard
		p(knee, B(0.07, 0.24, 0.047), Vector3(0, 0.24 - KNEE, 0.062), armor)
		p(knee, S(0.016), Vector3(0, 0.3 - KNEE, 0.088), teal)
		p(knee, Y(0.06, 0.055, 0.07), Vector3(0, 0.07 - KNEE, 0), skin)               # ankle / foot top
		p(knee, B(0.1, 0.06, 0.2), Vector3(0, 0.03 - KNEE, 0.045), skin)
		p(knee, B(0.11, 0.02, 0.24), Vector3(0, 0.006 - KNEE, 0.045), leather_d)      # sandal sole
		for k in 3:
			p(knee, B(0.112, 0.014, 0.025), Vector3(0, 0.045 - KNEE, 0.0 + k * 0.05), leather)
		legs.append([hip, knee])

	# ---- upper body: dark armour with gold trim, gold collar with teal gems and a scarab ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, Y(0.13, 0.15, 0.12), Vector3(0, 1.0 - o, 0), armor, Vector3(1, 1, 0.78))
	p(torso, S(0.165), Vector3(0, 1.2 - o, 0), armor, Vector3(1.0, 0.95, 0.72))
	p(torso, S(0.17), Vector3(0, 1.3 - o, -0.005), armor, Vector3(1.22, 0.62, 0.7))
	for s in [-1, 1]:
		p(torso, S(0.058), Vector3(s * 0.062, 1.23 - o, 0.075), armor_l, Vector3(1.0, 0.9, 0.7))
	for k in 3:   # segmented gold-edged stomach plates
		p(torso, B(0.16 - k * 0.01, 0.012, 0.012), Vector3(0, 1.06 + k * 0.045 - o, 0.12), gold_d)
	p(torso, B(0.012, 0.16, 0.012), Vector3(0, 1.1 - o, 0.125), gold_d)
	# broad collar (usekh): gold rings with a teal band, scarab in the middle
	p(torso, Y(0.2, 0.22, 0.025), Vector3(0, 1.4 - o, 0.0), gold, Vector3(1.0, 1, 0.8))
	p(torso, Y(0.17, 0.195, 0.02), Vector3(0, 1.38 - o, 0.0), teal_d, Vector3(1.0, 1, 0.82))
	p(torso, Y(0.15, 0.17, 0.02), Vector3(0, 1.36 - o, 0.0), gold_d, Vector3(1.0, 1, 0.84))
	p(torso, S(0.04), Vector3(0, 1.31 - o, 0.135), gold, Vector3(1.2, 0.9, 0.5))   # scarab body
	p(torso, S(0.018), Vector3(0, 1.36 - o, 0.13), teal)
	for s in [-1, 1]:
		p(torso, B(0.07, 0.025, 0.01), Vector3(s * 0.055, 1.32 - o, 0.13), gold, Vector3.ONE, Vector3(0, 0, s * 20))
	p(torso, Y(0.05, 0.055, 0.08), Vector3(0, 1.48 - o, 0.0), black)   # neck under the mask
	# back: a gold V and a long dark cape from the shoulders
	for s in [-1, 1]:
		p(torso, B(0.02, 0.18, 0.012), Vector3(s * 0.04, 1.28 - o, -0.125), gold, Vector3.ONE, Vector3(0, 0, s * 25))
		p(torso, B(0.12, 0.95, 0.012), Vector3(s * 0.18, 0.93 - o, -0.15), cloth_d, Vector3.ONE, Vector3(-4, 0, s * 4))
		p(torso, B(0.015, 0.95, 0.014), Vector3(s * 0.235, 0.93 - o, -0.148), teal_d, Vector3.ONE, Vector3(-4, 0, s * 4))

	# ---- arms: gold pauldrons, wrapped arms, gold bracers with teal gems, gloves; khopesh ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.195, 1.36 - o, 0))
		p(sh, S(0.066), Vector3(0, 0, 0), armor, Vector3(1.05, 0.9, 1.0))
		for k in 3:   # layered gold shoulder plates
			p(sh, S(0.09 - k * 0.006), Vector3(s * (0.02 + k * 0.012), 0.03 - k * 0.035, 0), gold if k != 1 else gold_d, Vector3(1.05, 0.35, 1.1), Vector3(0, 0, s * -15))
		p(sh, B(0.05, 0.014, 0.08), Vector3(s * 0.09, -0.02, 0), teal_d, Vector3.ONE, Vector3(0, 0, s * -25))
		p(sh, C(0.052, 0.28), Vector3(0, -0.14, 0), skin)
		for k in 3:
			p(sh, Y(0.056, 0.056, 0.022), Vector3(0, -0.12 - k * 0.05, 0), wrap, Vector3.ONE, Vector3(0, 0, s * 8))
		var el := node(sh, Vector3(0, -0.28, 0))
		p(el, C(0.046, 0.2), Vector3(0, -0.11, 0), wrap)
		p(el, Y(0.058, 0.055, 0.14), Vector3(0, -0.13, 0), gold)                      # bracer
		p(el, Y(0.06, 0.06, 0.015), Vector3(0, -0.07, 0), gold_d)
		p(el, B(0.03, 0.06, 0.02), Vector3(s * 0.0, -0.12, 0.055), teal)              # gem
		p(el, S(0.044), Vector3(0, -0.25, 0), leather_d, Vector3(0.78, 1.15, 1.0))    # fingerless glove
		p(el, C(0.02, 0.06), Vector3(0, -0.31, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s > 0:   # curved khopesh held down along the arm (-Y), the hook curving forward (+Z)
			p(el, Y(0.016, 0.016, 0.1), Vector3(0, -0.33, 0.03), leather_d)
			p(el, B(0.06, 0.018, 0.03), Vector3(0, -0.385, 0.03), gold)
			p(el, B(0.012, 0.16, 0.035), Vector3(0, -0.47, 0.03), blade)
			for k in 5:
				var a := deg_to_rad(15 + k * 32)
				var c := Vector3(0, -0.55 - sin(a) * 0.1, 0.03 + 0.1 - cos(a) * 0.1)
				p(el, B(0.01, 0.075, 0.045 + (0.015 if k == 2 else 0.0)), c, blade, Vector3.ONE, Vector3(rad_to_deg(a) - 90, 0, 0))
			p(el, B(0.012, 0.05, 0.012), Vector3(0, -0.45, 0.052), teal)
		arms.append([sh, el])

	# ---- head: black mask under a gold jackal helmet, glowing teal eyes, black braids ----
	var head := node(torso, Vector3(0, 1.64 - o, 0.005))
	p(head, S(0.125), Vector3(0, -0.01, 0), black, Vector3(0.92, 1.12, 0.98))       # masked face
	p(head, S(0.135), Vector3(0, 0.03, -0.005), gold, Vector3(1.0, 0.95, 1.05))     # helmet dome
	p(head, S(0.12), Vector3(0, 0.02, 0.03), gold, Vector3(0.95, 0.7, 1.0))         # gold face plate over the eyes
	for k in 4:   # ribbed bands on the helmet
		p(head, Y(0.137 - k * 0.012, 0.137 - k * 0.012, 0.01), Vector3(0, 0.03 + k * 0.03, -0.005), gold_d, Vector3(1, 1, 1.05))
	# jackal snout over the face, with a black nose tip
	var cn := CylinderMesh.new()   # long tapered snout
	cn.top_radius = 0.025
	cn.bottom_radius = 0.06
	cn.height = 0.17
	cn.radial_segments = 6
	p(head, cn, Vector3(0, 0.0, 0.17), gold, Vector3(1.0, 1.0, 0.75), Vector3(100, 0, 0))
	p(head, S(0.026), Vector3(0, -0.012, 0.26), black, Vector3(1.0, 0.7, 0.8))   # nose tip
	for s in [-1, 1]:
		p(head, B(0.05, 0.018, 0.02), Vector3(s * 0.05, 0.05, 0.13), teal, Vector3.ONE, Vector3(0, s * 25, s * -15))   # eyes
		p(head, B(0.02, 0.12, 0.11), Vector3(s * 0.12, -0.04, 0.02), gold, Vector3.ONE, Vector3(0, 0, s * -6))          # cheek guards
		p(head, S(0.018), Vector3(s * 0.135, 0.0, 0.02), teal_d)
		var ear := node(head, Vector3(s * 0.07, 0.13, -0.01))
		ear.rotation_degrees = Vector3(-5, 0, s * -12)
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.05
		cm.height = 0.2
		cm.radial_segments = 4
		p(ear, cm, Vector3(0, 0.09, 0), gold, Vector3(1, 1, 0.4))
		p(ear, cm, Vector3(0, 0.08, 0.012), black, Vector3(0.55, 0.8, 0.2))
	# long black braids down the back and over the shoulders, gold beads at the ends
	for i in 9:
		var ang := deg_to_rad(-120 + i * 30)
		var top := Vector3(sin(ang) * 0.12, -0.04, cos(ang) * 0.12 - 0.02)
		if top.z > 0.04:
			continue
		var bot := top + Vector3(sin(ang) * 0.05, -0.32 - (i % 3) * 0.04, -0.04)
		_strand(head, top, bot, 0.014, hairc)
		p(head, Y(0.018, 0.018, 0.03), bot + Vector3(0, -0.01, 0), gold)
	for s in [-1, 1]:
		var t2 := Vector3(s * 0.12, -0.05, 0.03)
		_strand(head, t2, Vector3(s * 0.15, -0.28, 0.07), 0.013, hairc)
		p(head, Y(0.017, 0.017, 0.028), Vector3(s * 0.15, -0.29, 0.07), gold)
