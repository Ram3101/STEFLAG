extends "res://scripts/kiff_model.gd"
## ASSOX 3D model (from the person's concept sheet): messy dark brown hair swept to the side
## (person: keep this hairstyle), teal long coat with a high collar and tan lining, navy shirt,
## crossed brown straps on chest and back, grey shoulder plates with glowing gold eye-orbs,
## armoured left forearm with gold orbs, belt with pouches, navy cargo pants, grey knee pads,
## black lace-up boots, scar on the cheek. Same joints as Kai.


func _init() -> void:
	super()
	name = "Assox"


func _build() -> void:
	var skin_c := Color(0.92, 0.75, 0.62)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.14), 0.6)
	var hair_c := Color(0.22, 0.15, 0.1)
	var hairc := _mat(hair_c, 0.55)
	var hair_l := _mat(hair_c.lightened(0.12), 0.55)
	var hair_d := _mat(hair_c.darkened(0.3), 0.55)
	var coat := _mat(Color(0.1, 0.33, 0.39), 0.75)
	var coat_d := _mat(Color(0.07, 0.24, 0.29), 0.8)
	var lining := _mat(Color(0.62, 0.5, 0.33), 0.8)
	var shirt := _mat(Color(0.1, 0.12, 0.22), 0.7)
	var pants := _mat(Color(0.11, 0.12, 0.18), 0.85)
	var strap := _mat(Color(0.33, 0.23, 0.14), 0.6)
	var pouch := _mat(Color(0.3, 0.24, 0.17), 0.75)
	var plate := _mat(Color(0.5, 0.52, 0.55), 0.4, 0.6)
	var brass := _mat(Color(0.72, 0.55, 0.25), 0.35, 0.7)
	var boot := _mat(Color(0.14, 0.13, 0.12), 0.55)
	var glove := _mat(Color(0.1, 0.11, 0.15), 0.6)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.32, 0.22, 0.15), 0.3)
	var black := _mat(Color(0.04, 0.04, 0.05), 0.4)
	var lip := _mat(Color(0.72, 0.5, 0.45), 0.5)
	var scar := _mat(Color(0.72, 0.45, 0.42), 0.6)
	var orb := _glow_mat(Color(1.0, 0.72, 0.25))
	orb.emission_energy_multiplier = 0.9
	var gunm := _mat(Color(0.1, 0.11, 0.12), 0.45, 0.4)
	var gun_teal := _mat(Color(0.12, 0.45, 0.5), 0.45, 0.3)
	const HIP := 0.95
	const KNEE := 0.54

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), pants, Vector3(1.05, 0.62, 0.8))
	# brown belt with brass buckle and pouches
	p(hips, Y(0.2, 0.2, 0.045), Vector3(0, 0.96 - HIP, 0), strap, Vector3(1.05, 1, 0.86))
	p(hips, B(0.06, 0.045, 0.02), Vector3(0, 0.96 - HIP, 0.175), brass)
	for ang in [-50.0, 50.0, 110.0, -110.0, 180.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.205, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.165)
		var pm := p(hips, B(0.08, 0.1, 0.05), bp, pouch, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
		p(hips, S(0.012), bp + Vector3(0, 0.02, 0) + Vector3(bp.x, 0, bp.z).normalized() * 0.028, plate)
	# long coat skirt: open at the front, tan lining inside, down to the knees
	for s in [-1, 1]:
		p(hips, B(0.17, 0.5, 0.025), Vector3(s * 0.13, 0.7 - HIP, 0.12), coat, Vector3.ONE, Vector3(8, s * -18, s * 3))
		p(hips, B(0.16, 0.49, 0.01), Vector3(s * 0.125, 0.7 - HIP, 0.1), lining, Vector3.ONE, Vector3(8, s * -18, s * 3))
		p(hips, B(0.03, 0.5, 0.2), Vector3(s * 0.215, 0.69 - HIP, -0.02), coat, Vector3.ONE, Vector3(0, 0, s * 6))
	p(hips, B(0.42, 0.55, 0.025), Vector3(0, 0.67 - HIP, -0.15), coat, Vector3.ONE, Vector3(-8, 0, 0))
	p(hips, B(0.02, 0.3, 0.03), Vector3(0, 0.55 - HIP, -0.165), coat_d, Vector3.ONE, Vector3(-8, 0, 0))   # back vent

	# ---- legs: navy cargo pants, thigh holster, grey knee pads, black lace-up boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.1, 0.44), Vector3(0, 0.74 - HIP, 0), pants)
		p(hip, Y(0.104, 0.104, 0.03), Vector3(0, 0.78 - HIP, 0), strap)   # thigh strap
		p(hip, B(0.06, 0.12, 0.08), Vector3(s * 0.105, 0.7 - HIP, 0.01), pants)   # cargo pocket
		if s > 0:   # holster on the right leg
			p(hip, B(0.07, 0.17, 0.09), Vector3(0.12, 0.72 - HIP, 0.0), pouch)
			p(hip, B(0.04, 0.06, 0.05), Vector3(0.12, 0.83 - HIP, -0.02), gunm)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.082), Vector3(0, 0, 0.005), pants)
		p(knee, B(0.11, 0.13, 0.05), Vector3(0, 0.0, 0.075), plate, Vector3.ONE, Vector3(-8, 0, 0))   # knee pad
		p(knee, Y(0.084, 0.084, 0.02), Vector3(0, 0.05, 0), strap)
		p(knee, C(0.078, 0.3), Vector3(0, 0.4 - KNEE, 0), pants)
		p(knee, Y(0.084, 0.088, 0.24), Vector3(0, 0.17 - KNEE, 0), boot)          # lace-up boot
		p(knee, Y(0.09, 0.088, 0.04), Vector3(0, 0.29 - KNEE, 0), boot)            # boot cuff
		for k in 4:   # laces
			p(knee, B(0.06, 0.01, 0.01), Vector3(0, 0.12 + k * 0.045 - KNEE, 0.087), _mat(Color(0.3, 0.28, 0.25), 0.8))
		p(knee, B(0.12, 0.05, 0.27), Vector3(0, 0.025 - KNEE, 0.045), black)
		p(knee, S(0.072), Vector3(0, 0.075 - KNEE, 0.11), boot, Vector3(0.95, 0.65, 1.05))
		legs.append([hip, knee])

	# ---- upper body: navy shirt, open teal coat with high collar, crossed straps ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.1 - o, 0), shirt, Vector3(1.08, 1.15, 0.8))
	p(torso, S(0.22), Vector3(0, 1.3 - o, 0), shirt, Vector3(1.18, 1.0, 0.72))
	for s in [-1, 1]:   # coat fronts (open), with lining edge
		p(torso, B(0.13, 0.42, 0.05), Vector3(s * 0.15, 1.22 - o, 0.115), coat, Vector3.ONE, Vector3(-4, s * -14, s * 3))
		p(torso, B(0.02, 0.42, 0.055), Vector3(s * 0.088, 1.22 - o, 0.135), lining, Vector3.ONE, Vector3(-4, s * -14, s * 3))
		p(torso, B(0.12, 0.4, 0.2), Vector3(s * 0.2, 1.22 - o, -0.02), coat, Vector3.ONE, Vector3(0, 0, s * 4))   # sides
		for k in 2:   # brass buttons
			p(torso, S(0.012), Vector3(s * 0.12, 1.33 - k * 0.1 - o, 0.15), brass)
	p(torso, B(0.42, 0.44, 0.06), Vector3(0, 1.24 - o, -0.13), coat)   # coat back
	# crossed straps on the chest and on the back (an X)
	for side in [1, -1]:
		var z := 0.165 if side > 0 else -0.165
		p(torso, B(0.04, 0.5, 0.015), Vector3(0, 1.25 - o, z), strap, Vector3.ONE, Vector3(0, 0, 32))
		p(torso, B(0.04, 0.5, 0.015), Vector3(0, 1.25 - o, z), strap, Vector3.ONE, Vector3(0, 0, -32))
		p(torso, S(0.022), Vector3(0, 1.25 - o, z + side * 0.01), brass)
	# high collar, open at the front
	p(torso, Y(0.07, 0.08, 0.08), Vector3(0, 1.5 - o, 0), skin)
	p(torso, Y(0.07, 0.07, 0.06), Vector3(0, 1.47 - o, 0), shirt)
	for s in [-1, 1]:
		p(torso, B(0.1, 0.12, 0.022), Vector3(s * 0.085, 1.52 - o, 0.055), coat, Vector3.ONE, Vector3(-15, s * -40, s * -6))
		p(torso, B(0.095, 0.115, 0.01), Vector3(s * 0.08, 1.52 - o, 0.042), lining, Vector3.ONE, Vector3(-15, s * -40, s * -6))
	p(torso, Y(0.1, 0.11, 0.12), Vector3(0, 1.52 - o, -0.025), coat, Vector3(1.05, 1, 0.9))   # collar wraps the neck at the back

	# ---- arms: coat sleeves, grey shoulder plates with gold orbs, armoured left forearm ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.27, 1.38 - o, 0))
		p(sh, S(0.095), Vector3(0, 0, 0), coat, Vector3(1.1, 0.95, 1.0))
		p(sh, S(0.105), Vector3(s * 0.03, 0.01, 0), plate, Vector3(0.75, 0.75, 1.0))   # shoulder plate
		p(sh, S(0.035), Vector3(s * 0.1, 0.0, 0.0), orb)
		p(sh, Y(0.04, 0.04, 0.012), Vector3(s * 0.098, 0.0, 0.0), brass, Vector3.ONE, Vector3(0, 0, 90))
		p(sh, C(0.086, 0.3), Vector3(0, -0.15, 0), coat)
		p(sh, Y(0.088, 0.088, 0.03), Vector3(0, -0.2, 0), strap)   # arm strap
		p(sh, S(0.075), Vector3(0, -0.29, 0), coat)
		var el := node(sh, Vector3(0, -0.29, 0))
		p(el, C(0.072, 0.22), Vector3(0, -0.09, 0), coat)
		p(el, Y(0.078, 0.07, 0.04), Vector3(0, -0.2, 0), coat_d)   # sleeve cuff
		if s < 0:   # left forearm: armour plates with three glowing gold orbs
			p(el, Y(0.082, 0.074, 0.18), Vector3(0, -0.12, 0), plate)
			for k in 3:
				p(el, S(0.026), Vector3(-0.07, -0.05 - k * 0.065, 0.02), orb)
				p(el, Y(0.03, 0.03, 0.01), Vector3(-0.065, -0.05 - k * 0.065, 0.02), brass, Vector3.ONE, Vector3(0, 0, 90))
		p(el, S(0.052), Vector3(0, -0.27, 0), glove, Vector3(0.74, 1.15, 1.0))   # fingerless glove
		p(el, C(0.03, 0.07), Vector3(0, -0.33, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s > 0:   # teal rifle with a gold scope
			p(el, B(0.05, 0.38, 0.07), Vector3(-0.02, -0.41, 0.03), gunm)
			p(el, B(0.052, 0.14, 0.072), Vector3(-0.02, -0.5, 0.03), gun_teal)
			p(el, Y(0.02, 0.02, 0.14), Vector3(-0.02, -0.38, 0.09), brass)
			p(el, Y(0.012, 0.012, 0.14), Vector3(-0.02, -0.66, 0.03), gunm)
		arms.append([sh, el])

	# ---- head: brown eyes, calm mouth, scar on the left cheek ----
	var head := node(torso, Vector3(0, 1.69 - o, 0.005))
	p(head, S(0.135), Vector3(0, -0.002, 0), skin, Vector3(0.93, 1.15, 1.0))
	p(head, S(0.08), Vector3(0, -0.08, 0.04), skin, Vector3(1.0, 0.7, 1.0))   # jaw
	var ez := 0.122
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.126, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.046, 0.012, ez))
		p(eye, S(0.022), Vector3.ZERO, white, Vector3(1.2, 0.65, 0.45))
		p(eye, S(0.0135), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.0065), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.005, 0.016), white)
		p(head, C(0.01, 0.065), Vector3(s * 0.05, 0.042, ez + 0.004), hair_d, Vector3.ONE, Vector3(0, 0, s * 96))   # brows
	p(head, S(0.022), Vector3(0, -0.028, ez + 0.012), skin_dark, Vector3(0.85, 1.15, 1.0))
	p(head, C(0.007, 0.045), Vector3(0, -0.078, ez - 0.006), lip, Vector3.ONE, Vector3(0, 0, 90))
	# scar on his left cheek: two short lines
	p(head, B(0.008, 0.05, 0.006), Vector3(-0.075, -0.025, ez - 0.012), scar, Vector3.ONE, Vector3(0, -20, 25))
	p(head, B(0.007, 0.035, 0.006), Vector3(-0.09, -0.03, ez - 0.022), scar, Vector3.ONE, Vector3(0, -25, 25))
	# hair: messy dark brown, full on top, short at the back, fringe swept over the forehead
	p(head, S(0.142), Vector3(0, 0.03, -0.014), hairc, Vector3(1.0, 0.9, 1.03))
	p(head, S(0.13), Vector3(0, 0.085, 0.005), hairc, Vector3(1.02, 0.62, 1.05))
	p(head, S(0.1), Vector3(0.01, 0.125, 0.03), hair_l, Vector3(1.1, 0.55, 1.0))
	for s in [-1, 1]:   # short sideburns
		p(head, B(0.02, 0.06, 0.03), Vector3(s * 0.125, -0.01, 0.04), hairc)
	# soft locks: [where it starts, which way it points, length, thickness]
	var locks := [
		# fringe falling forward and to his right, over the forehead
		[Vector3(-0.07, 0.12, 0.08), Vector3(0.35, -0.45, 0.8), 0.1, 0.038],
		[Vector3(-0.02, 0.13, 0.09), Vector3(0.3, -0.55, 0.75), 0.11, 0.04],
		[Vector3(0.03, 0.12, 0.09), Vector3(0.45, -0.6, 0.6), 0.1, 0.036],
		[Vector3(0.075, 0.1, 0.08), Vector3(0.55, -0.7, 0.4), 0.08, 0.03],
		# messy top pieces
		[Vector3(-0.05, 0.14, 0.04), Vector3(-0.2, 0.35, 0.9), 0.07, 0.045],
		[Vector3(0.01, 0.15, 0.02), Vector3(0.25, 0.4, 0.85), 0.07, 0.048],
		[Vector3(0.06, 0.13, 0.02), Vector3(0.8, 0.3, 0.5), 0.06, 0.042],
		[Vector3(-0.09, 0.12, 0.0), Vector3(-0.9, 0.25, 0.2), 0.055, 0.04],
		[Vector3(0.09, 0.12, -0.02), Vector3(0.9, 0.2, -0.1), 0.055, 0.04],
		[Vector3(-0.04, 0.14, -0.06), Vector3(-0.3, 0.3, -0.9), 0.06, 0.044],
		[Vector3(0.04, 0.14, -0.07), Vector3(0.3, 0.25, -0.9), 0.06, 0.044],
		# short pieces at the back and over the ears
		[Vector3(0.0, 0.05, -0.12), Vector3(0.0, -0.6, -0.8), 0.07, 0.035],
		[Vector3(-0.1, 0.06, -0.06), Vector3(-0.6, -0.5, -0.6), 0.06, 0.03],
		[Vector3(0.1, 0.06, -0.06), Vector3(0.6, -0.5, -0.6), 0.06, 0.03],
		[Vector3(-0.115, 0.05, 0.03), Vector3(-0.4, -0.85, 0.3), 0.06, 0.026],
		[Vector3(0.115, 0.05, 0.03), Vector3(0.4, -0.85, 0.3), 0.06, 0.026],
	]
	var cols := [hairc, hair_l, hairc, hair_d]
	for i in locks.size():
		_spike(head, locks[i][0], locks[i][1], locks[i][2], locks[i][3], cols[i % 4])
