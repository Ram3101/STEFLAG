extends "res://scripts/bastion_model.gd"
## AZRAEL, the Heavenly Arbiter (person's concept sheet, 2026-12-30): short swept-back silver-white hair,
## glowing pale eyes, gold halo, white plate armour with gold trim over a navy suit, gold wing emblem on
## the chest, gold winged pauldrons, two big glowing gold-white wings, long white tabard and coat tails
## with gold edges, brown belt + pouches + a cross strap, golden sword at the left hip, silver gauntlets,
## white greaves with small gold wings at the ankles. Same joints and animation as Kai.
## NOT in the game yet (waits for the person's "update").


func _init() -> void:
	super()
	name = "Azrael"


func _glowm(c: Color, e := 1.4, a := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, a)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	if a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _build() -> void:
	var skin_c := Color(0.93, 0.8, 0.7)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.12), 0.6)
	var hairc := _mat(Color(0.88, 0.88, 0.86), 0.5)
	var hair_d := _mat(Color(0.74, 0.74, 0.73), 0.55)
	var eyeglow := _glowm(Color(1.0, 0.96, 0.8), 1.6)
	var lip := _mat(skin_c.darkened(0.2), 0.6)
	var navy := _mat(Color(0.17, 0.2, 0.3), 0.85)
	var navy_d := _mat(Color(0.12, 0.14, 0.22), 0.85)
	var white := _mat(Color(0.93, 0.93, 0.9), 0.35, 0.15)
	var white_d := _mat(Color(0.8, 0.8, 0.78), 0.4, 0.15)
	var gold := _mat(Color(0.88, 0.7, 0.3), 0.3, 0.75)
	var gold_d := _mat(Color(0.7, 0.53, 0.2), 0.35, 0.7)
	var cloth := _mat(Color(0.95, 0.94, 0.9), 0.9)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cloth_d := _mat(Color(0.85, 0.84, 0.8), 0.9)
	cloth_d.cull_mode = BaseMaterial3D.CULL_DISABLED
	var leather := _mat(Color(0.42, 0.32, 0.2), 0.75)
	var leather_d := _mat(Color(0.3, 0.22, 0.14), 0.75)
	var silver := _mat(Color(0.7, 0.72, 0.76), 0.35, 0.6)
	var sole := _mat(Color(0.35, 0.33, 0.3), 0.8)
	var halo := _glowm(Color(1.0, 0.85, 0.4), 2.2)
	var wing := _glowm(Color(1.0, 0.93, 0.7), 0.9, 0.85)
	var wing_l := _glowm(Color(1.0, 0.98, 0.9), 0.7, 0.9)
	var wing_g := _glowm(Color(1.0, 0.8, 0.35), 1.3, 0.9)
	var sword := _glowm(Color(0.95, 0.78, 0.35), 0.5)
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), navy, Vector3(1.06, 0.62, 0.82))
	# brown belt, gold buckle, pouches all round
	p(hips, Y(0.2, 0.2, 0.05), Vector3(0, 0.95 - HIP, 0), leather, Vector3(1.03, 1, 0.84))
	p(hips, B(0.08, 0.06, 0.02), Vector3(0, 0.95 - HIP, 0.17), gold)
	for ang in [-120.0, -70.0, -35.0, 35.0, 70.0, 120.0, 180.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.2, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.165)
		p(hips, B(0.07, 0.085, 0.05), bp, leather, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
		p(hips, B(0.072, 0.025, 0.053), bp + Vector3(0, 0.035, 0), leather_d, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	# white tabard in front (gold edges + gold wing mark), long coat tails at the sides and back
	p(hips, B(0.17, 0.5, 0.012), Vector3(0, 0.66 - HIP, 0.17), cloth, Vector3.ONE, Vector3(-6, 0, 0))
	for s in [-1, 1]:
		p(hips, B(0.012, 0.5, 0.014), Vector3(s * 0.085, 0.66 - HIP, 0.172), gold, Vector3.ONE, Vector3(-6, 0, 0))
	p(hips, B(0.17, 0.012, 0.014), Vector3(0, 0.41 - HIP, 0.2), gold, Vector3.ONE, Vector3(-6, 0, 0))
	for s in [-1, 0, 1]:
		p(hips, B(0.012, 0.08, 0.014), Vector3(s * 0.025, 0.47 - HIP, 0.196), gold, Vector3.ONE, Vector3(-6, 0, s * -25))
	for k in 5:   # coat tails: sides and back
		var a: float = deg_to_rad(-100 + k * 50)
		var cp := Vector3(sin(a) * 0.23, 0.6 - HIP, -cos(a) * 0.17)
		if k == 2:
			cp.z -= 0.02
		var ln: float = 0.62 if k != 2 else 0.68
		p(hips, B(0.16, ln, 0.014), cp + Vector3(0, 0.3 - ln / 2.0, 0), cloth if k % 2 == 0 else cloth_d, Vector3.ONE, Vector3(8, rad_to_deg(-a) + 180, 0))
		p(hips, B(0.16, 0.014, 0.018), cp + Vector3(0, 0.3 - ln, 0), gold, Vector3.ONE, Vector3(8, rad_to_deg(-a) + 180, 0))
	# golden sword at the left hip (scabbard angled back)
	var sw := node(hips, Vector3(-0.24, 0.85 - HIP, 0.02), Vector3(25, 0, 8))
	p(sw, B(0.035, 0.55, 0.05), Vector3(0, -0.28, 0), leather_d)
	p(sw, B(0.04, 0.03, 0.055), Vector3(0, -0.56, 0), gold)
	p(sw, B(0.15, 0.025, 0.04), Vector3(0, 0.02, 0), gold)
	p(sw, Y(0.016, 0.016, 0.12), Vector3(0, 0.09, 0), leather)
	p(sw, S(0.025), Vector3(0, 0.16, 0), gold)
	p(sw, B(0.03, 0.2, 0.006), Vector3(0, -0.15, 0.03), sword)
	# ---- legs: white greaves, navy knees, gold trims, small gold wings at the ankles ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.105, 0.45), Vector3(0, 0.72 - HIP, 0), navy)
		p(hip, B(0.15, 0.24, 0.06), Vector3(s * 0.01, 0.72 - HIP, 0.07), white)   # thigh plate
		p(hip, B(0.15, 0.015, 0.062), Vector3(s * 0.01, 0.6 - HIP, 0.072), gold)
		p(hip, B(0.06, 0.2, 0.1), Vector3(s * 0.1, 0.72 - HIP, 0.0), white_d)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.088), Vector3(0, 0, 0.005), navy_d)
		p(knee, S(0.07), Vector3(0, 0.0, 0.06), silver, Vector3(1.0, 1.0, 0.6))
		p(knee, C(0.08, 0.34), Vector3(0, 0.36 - KNEE, 0), navy)
		p(knee, Y(0.095, 0.085, 0.3), Vector3(0, 0.27 - KNEE, 0.005), white)   # greave
		p(knee, B(0.13, 0.015, 0.05), Vector3(0, 0.41 - KNEE, 0.07), gold)
		p(knee, B(0.03, 0.2, 0.04), Vector3(0, 0.27 - KNEE, 0.085), gold_d)
		p(knee, Y(0.088, 0.09, 0.12), Vector3(0, 0.08 - KNEE, 0), white)   # boot
		p(knee, B(0.13, 0.04, 0.29), Vector3(0, 0.015 - KNEE, 0.045), sole)
		p(knee, S(0.08), Vector3(0, 0.07 - KNEE, 0.11), white, Vector3(0.95, 0.6, 1.05))
		for k in 3:   # ankle wing (on the outside)
			p(knee, B(0.012, 0.022, 0.09 - k * 0.02), Vector3(s * 0.095, 0.12 + k * 0.025 - KNEE, -0.02 - k * 0.012), gold, Vector3.ONE, Vector3(-25 - k * 10, 0, 0))
		legs.append([hip, knee])

	# ---- upper body: white breastplate with a gold wing emblem, navy sides, cross strap ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.06 - o, 0), navy, Vector3(1.1, 1.15, 0.82))
	p(torso, S(0.22), Vector3(0, 1.26 - o, 0), navy, Vector3(1.2, 1.0, 0.75))
	p(torso, S(0.2), Vector3(0, 1.28 - o, 0.03), white, Vector3(1.1, 0.95, 0.75))   # breastplate
	for k in 3:   # stomach plates
		p(torso, B(0.18 - k * 0.02, 0.045, 0.05), Vector3(0, 1.12 - k * 0.05 - o, 0.15 - k * 0.005), white_d if k % 2 else white)
	p(torso, B(0.04, 0.06, 0.03), Vector3(0, 1.31 - o, 0.19), gold)   # wing emblem: centre
	for s in [-1, 1]:
		for k in 3:
			p(torso, B(0.09 - k * 0.018, 0.022, 0.02), Vector3(s * (0.05 + k * 0.02), 1.33 + k * 0.02 - o, 0.18 - k * 0.01), gold, Vector3.ONE, Vector3(0, 0, s * (20 + k * 14)))
		p(torso, B(0.012, 0.18, 0.02), Vector3(s * 0.15, 1.27 - o, 0.15), gold_d, Vector3.ONE, Vector3(0, 0, s * 8))
	p(torso, Y(0.11, 0.13, 0.06), Vector3(0, 1.47 - o, 0), white)   # collar
	p(torso, Y(0.112, 0.112, 0.012), Vector3(0, 1.5 - o, 0), gold)
	p(torso, B(0.05, 0.5, 0.014), Vector3(-0.02, 1.15 - o, 0.18), leather, Vector3.ONE, Vector3(0, 0, -32))   # cross strap
	p(torso, B(0.22, 0.24, 0.06), Vector3(0, 1.28 - o, -0.16), white)   # back plate
	p(torso, B(0.06, 0.06, 0.02), Vector3(0, 1.3 - o, -0.195), gold)

	# ---- the wings: arched top edge going up and out, long feathers hanging down, gold coverts ----
	for s in [-1, 1]:
		var wr := node(torso, Vector3(s * 0.1, 1.33 - o, -0.2), Vector3(0, s * -20, 0))
		p(wr, S(0.05), Vector3.ZERO, gold)
		var n := 9
		for i in n:
			var t := float(i) / float(n - 1)
			# point on the arch: rises then curves down at the tip
			var ax: float = s * (0.05 + t * 0.62)
			var ay := 0.05 + sin(t * PI * 0.85) * 0.42
			var ln: float = 0.35 + sin(t * PI) * 0.45 + t * 0.15
			var tilt: float = s * (-8.0 - t * 38.0)   # feathers lean outward toward the tip
			var f := node(wr, Vector3(ax, ay, -0.01 - t * 0.04), Vector3(0, 0, tilt))
			p(f, B(0.085, ln, 0.012), Vector3(0, -ln / 2.0, 0), wing if i % 2 == 0 else wing_l)
			p(f, B(0.012, ln * 0.85, 0.016), Vector3(0, -ln / 2.0, 0.002), wing_g)
			# gold covert feather on the top edge
			p(f, B(0.1, 0.14, 0.02), Vector3(0, -0.04, 0.01), gold if i % 2 == 0 else gold_d)
		for i in 6:   # top edge (the "arm" of the wing)
			var t2 := (float(i) + 0.5) / 6.0
			var bx: float = s * (0.05 + t2 * 0.62)
			var by := 0.05 + sin(t2 * PI * 0.85) * 0.42
			p(wr, S(0.035), Vector3(bx, by + 0.02, -0.01 - t2 * 0.04), gold, Vector3(1.6, 0.8, 0.8))

	# ---- arms: gold winged pauldrons, navy sleeves, white plates, silver gauntlets ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.28, 1.37 - o, 0))
		p(sh, S(0.12), Vector3(s * 0.03, 0.0, 0), white, Vector3(1.0, 0.85, 1.05))
		p(sh, S(0.12), Vector3(s * 0.04, -0.06, 0), gold, Vector3(1.0, 0.5, 1.05))
		for k in 3:   # little gold wing on the pauldron
			p(sh, B(0.012, 0.03, 0.11 - k * 0.02), Vector3(s * 0.13, 0.03 + k * 0.025, -0.01 - k * 0.01), gold, Vector3.ONE, Vector3(-20 - k * 12, 0, 0))
		p(sh, S(0.03), Vector3(s * 0.13, -0.01, 0.05), gold_d)
		p(sh, C(0.07, 0.3), Vector3(0, -0.16, 0), navy)
		p(sh, Y(0.08, 0.075, 0.12), Vector3(0, -0.17, 0), white)
		p(sh, S(0.064), Vector3(0, -0.3, 0), gold_d)   # elbow
		var el := node(sh, Vector3(0, -0.3, 0))
		p(el, C(0.06, 0.22), Vector3(0, -0.12, 0), navy)
		p(el, Y(0.07, 0.065, 0.16), Vector3(0, -0.13, 0.005), white)   # vambrace
		p(el, Y(0.072, 0.072, 0.015), Vector3(0, -0.2, 0.005), gold)
		p(el, B(0.09, 0.09, 0.1), Vector3(0, -0.29, 0.005), silver)   # gauntlet
		for k in 3:
			p(el, B(0.092, 0.012, 0.102), Vector3(0, -0.27 - k * 0.025, 0.005), white_d)
		arms.append([sh, el])

	# ---- head: calm face, glowing pale eyes, short swept-back silver hair, gold halo ----
	var head := node(torso, Vector3(0, 1.665 - o, 0.005))
	p(head, S(0.135), Vector3(0, -0.002, 0), skin, Vector3(0.96, 1.12, 1.0))
	p(head, S(0.12), Vector3(0, -0.07, 0.01), skin, Vector3(0.95, 0.9, 1.0))   # strong jaw
	var ez := 0.12
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.128, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.046, 0.012, ez))
		p(eye, S(0.021), Vector3.ZERO, eyeglow, Vector3(1.2, 0.55, 0.45))
		p(eye, B(0.055, 0.012, 0.015), Vector3(0, 0.017, 0.006), hair_d, Vector3.ONE, Vector3(0, 0, s * 6))
	p(head, S(0.024), Vector3(0, -0.026, ez + 0.014), skin_dark, Vector3(0.9, 1.2, 1.0))   # nose
	p(head, C(0.007, 0.04), Vector3(0, -0.08, 0.13), lip, Vector3.ONE, Vector3(0, 0, 90))
	p(head, S(0.14), Vector3(0, 0.06, -0.02), hairc, Vector3(1.0, 0.8, 1.04))   # hair cap
	p(head, S(0.13), Vector3(0, -0.01, -0.05), hairc, Vector3(1.0, 1.0, 0.95))  # back of the head
	for i in 7:   # swept-back locks: from the forehead over the top to the back
		var x: float = -0.075 + i * 0.025
		p(head, S(0.05), Vector3(x, 0.15, 0.06 - absf(x) * 0.3), hairc if i % 2 == 0 else hair_d, Vector3(0.7, 0.55, 1.6), Vector3(25, x * 120.0, 0))
		p(head, S(0.045), Vector3(x * 1.1, 0.14, -0.04), hair_d if i % 2 == 0 else hairc, Vector3(0.7, 0.55, 1.5), Vector3(15, 0, 0))
	for s in [-1, 1]:   # short sides
		p(head, S(0.05), Vector3(s * 0.12, 0.05, -0.02), hair_d, Vector3(0.5, 0.9, 1.3))
	# halo floating above the head
	var hm := TorusMesh.new()
	hm.inner_radius = 0.105
	hm.outer_radius = 0.125
	hm.rings = 24
	hm.ring_segments = 6
	var h := MeshInstance3D.new()
	h.mesh = hm
	h.material_override = halo
	h.position = Vector3(0, 0.235, -0.02)
	h.rotation_degrees = Vector3(-8, 0, 0)
	head.add_child(h)
