extends "res://scripts/kiff_model.gd"
## FENIR (human form) 3D model, from the person's concept sheet: messy dark brown hair
## (person: keep this hairstyle), worn dark leather jacket with a thick grey fur collar and
## rolled-up sleeves, olive shirt, chest straps with a buckle, crossed straps on the back,
## belt with olive pouches, fingerless gloves, a silver claw blade on the left wrist,
## dark cargo pants, knee pads, brown lace-up boots. Same joints as Kai.


func _init() -> void:
	super()
	name = "Fenir"


func _build() -> void:
	var skin_c := Color(0.86, 0.68, 0.55)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.14), 0.6)
	var hair_c := Color(0.17, 0.12, 0.09)
	var hairc := _mat(hair_c, 0.55)
	var hair_l := _mat(hair_c.lightened(0.12), 0.55)
	var hair_d := _mat(hair_c.darkened(0.3), 0.55)
	var leather := _mat(Color(0.25, 0.22, 0.18), 0.55)
	var leather_d := _mat(Color(0.18, 0.16, 0.13), 0.6)
	var leather_l := _mat(Color(0.36, 0.3, 0.23), 0.55)
	var fur := _mat(Color(0.6, 0.58, 0.55), 1.0)
	var fur_l := _mat(Color(0.75, 0.73, 0.7), 1.0)
	var fur_d := _mat(Color(0.45, 0.43, 0.41), 1.0)
	var shirt := _mat(Color(0.22, 0.24, 0.17), 0.85)
	var pants := _mat(Color(0.17, 0.17, 0.15), 0.85)
	var olive := _mat(Color(0.3, 0.29, 0.2), 0.8)
	var strap := _mat(Color(0.28, 0.25, 0.17), 0.65)
	var metal := _mat(Color(0.55, 0.56, 0.58), 0.35, 0.7)
	var blade := _mat(Color(0.75, 0.76, 0.8), 0.2, 0.9)
	var pad := _mat(Color(0.15, 0.15, 0.14), 0.5)
	var boot := _mat(Color(0.33, 0.25, 0.17), 0.65)
	var sole := _mat(Color(0.12, 0.1, 0.08), 0.8)
	var glove := _mat(Color(0.12, 0.11, 0.1), 0.6)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.3, 0.22, 0.14), 0.3)
	var black := _mat(Color(0.04, 0.04, 0.05), 0.4)
	var lip := _mat(Color(0.7, 0.5, 0.44), 0.5)
	var gunm := _mat(Color(0.1, 0.1, 0.1), 0.45, 0.4)
	const HIP := 0.95
	const KNEE := 0.54

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), pants, Vector3(1.05, 0.62, 0.8))
	# olive belt with metal buckle and olive pouches all around
	p(hips, Y(0.2, 0.2, 0.05), Vector3(0, 0.96 - HIP, 0), olive, Vector3(1.05, 1, 0.86))
	p(hips, B(0.07, 0.05, 0.02), Vector3(0, 0.96 - HIP, 0.175), metal)
	for ang in [-45.0, 45.0, -100.0, 100.0, 150.0, -150.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.205, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.165)
		p(hips, B(0.09, 0.1, 0.055), bp, olive, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
		p(hips, B(0.092, 0.03, 0.058), bp + Vector3(0, 0.04, 0), strap, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	# leather jacket skirt to mid-thigh, open at the front, slit at the back
	for s in [-1, 1]:
		p(hips, B(0.17, 0.32, 0.025), Vector3(s * 0.13, 0.78 - HIP, 0.12), leather, Vector3.ONE, Vector3(6, s * -16, s * 3))
		p(hips, B(0.03, 0.32, 0.2), Vector3(s * 0.215, 0.77 - HIP, -0.02), leather, Vector3.ONE, Vector3(0, 0, s * 6))
		p(hips, B(0.2, 0.34, 0.025), Vector3(s * 0.11, 0.76 - HIP, -0.15), leather, Vector3.ONE, Vector3(-6, 0, s * -4))
	# ---- legs: dark cargo pants, holster on the right thigh, knee pads, brown lace-up boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.1, 0.44), Vector3(0, 0.74 - HIP, 0), pants)
		p(hip, B(0.065, 0.12, 0.08), Vector3(s * 0.105, 0.68 - HIP, 0.01), pants)   # cargo pocket
		p(hip, Y(0.104, 0.104, 0.025), Vector3(0, 0.66 - HIP, 0), strap)
		if s > 0:
			p(hip, B(0.07, 0.2, 0.09), Vector3(0.12, 0.7 - HIP, 0.0), olive)
			p(hip, B(0.04, 0.07, 0.05), Vector3(0.12, 0.83 - HIP, -0.02), gunm)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.082), Vector3(0, 0, 0.005), pants)
		p(knee, S(0.075), Vector3(0, 0.0, 0.06), pad, Vector3(1.1, 1.15, 0.7))   # round knee pad
		p(knee, Y(0.084, 0.084, 0.02), Vector3(0, 0.06, 0), strap)
		p(knee, Y(0.084, 0.084, 0.02), Vector3(0, -0.06, 0), strap)
		p(knee, C(0.078, 0.3), Vector3(0, 0.4 - KNEE, 0), pants)
		p(knee, Y(0.088, 0.09, 0.26), Vector3(0, 0.17 - KNEE, 0), boot)
		p(knee, Y(0.096, 0.09, 0.05), Vector3(0, 0.3 - KNEE, 0), boot)   # folded boot top
		for k in 5:
			p(knee, B(0.06, 0.01, 0.01), Vector3(0, 0.08 + k * 0.045 - KNEE, 0.09), _mat(Color(0.2, 0.15, 0.1), 0.8))
		p(knee, B(0.125, 0.05, 0.28), Vector3(0, 0.025 - KNEE, 0.045), sole)
		p(knee, S(0.075), Vector3(0, 0.075 - KNEE, 0.115), boot, Vector3(0.95, 0.65, 1.05))
		legs.append([hip, knee])

	# ---- upper body: olive shirt, open leather jacket, chest straps, fur collar ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.1 - o, 0), shirt, Vector3(1.08, 1.15, 0.8))
	p(torso, S(0.22), Vector3(0, 1.3 - o, 0), shirt, Vector3(1.18, 1.0, 0.72))
	for s in [-1, 1]:
		p(torso, B(0.14, 0.44, 0.055), Vector3(s * 0.145, 1.22 - o, 0.115), leather, Vector3.ONE, Vector3(-4, s * -14, s * 3))
		p(torso, B(0.12, 0.42, 0.2), Vector3(s * 0.2, 1.22 - o, -0.02), leather, Vector3.ONE, Vector3(0, 0, s * 4))
		p(torso, B(0.1, 0.06, 0.05), Vector3(s * 0.15, 1.12 - o, 0.15), leather_l)   # chest pocket flaps
		p(torso, B(0.1, 0.012, 0.058), Vector3(s * 0.15, 1.3 - o, 0.15), leather_d)   # seams
	p(torso, B(0.42, 0.46, 0.06), Vector3(0, 1.24 - o, -0.13), leather)
	# chest: two straps down from the shoulders joined by a buckle strap
	for s in [-1, 1]:
		p(torso, B(0.04, 0.42, 0.015), Vector3(s * 0.1, 1.28 - o, 0.165), strap, Vector3.ONE, Vector3(0, 0, s * -6))
	p(torso, B(0.22, 0.035, 0.015), Vector3(0, 1.36 - o, 0.17), strap)
	p(torso, B(0.05, 0.045, 0.02), Vector3(0, 1.36 - o, 0.18), metal)
	p(torso, B(0.04, 0.5, 0.015), Vector3(0.02, 1.2 - o, 0.17), strap, Vector3.ONE, Vector3(0, 0, 38))   # diagonal strap
	# back: crossed straps (an X)
	p(torso, B(0.04, 0.5, 0.015), Vector3(0, 1.26 - o, -0.165), strap, Vector3.ONE, Vector3(0, 0, 32))
	p(torso, B(0.04, 0.5, 0.015), Vector3(0, 1.26 - o, -0.165), strap, Vector3.ONE, Vector3(0, 0, -32))
	p(torso, B(0.05, 0.05, 0.02), Vector3(0, 1.26 - o, -0.175), metal)
	# neck
	p(torso, Y(0.07, 0.08, 0.08), Vector3(0, 1.5 - o, 0), skin)
	p(torso, Y(0.075, 0.075, 0.06), Vector3(0, 1.48 - o, 0), shirt)
	# thick fur collar all around the neck and over the shoulders
	for i in 18:
		var a := TAU * i / 18.0
		var rr := 0.17 + (0.03 if absf(sin(a)) > 0.6 else 0.0)
		var fp := Vector3(sin(a) * rr, 1.5 - o + (0.02 if cos(a) < 0 else 0.0), cos(a) * rr * 0.8 - 0.01)
		if cos(a) > 0.85:
			continue   # open at the front
		var fm: Material = [fur, fur_l, fur_d][i % 3]
		p(torso, S(0.07), fp, fm, Vector3(1.1, 0.9, 1.0))
	for s in [-1, 1]:
		p(torso, S(0.08), Vector3(s * 0.2, 1.47 - o, 0.02), fur_l, Vector3(1.2, 0.8, 1.0))
		p(torso, S(0.07), Vector3(s * 0.1, 1.44 - o, 0.12), fur, Vector3(1.0, 1.2, 0.8))   # lapels of fur

	# ---- arms: leather sleeves rolled to the elbow, bare forearms, fingerless gloves ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.27, 1.38 - o, 0))
		p(sh, S(0.1), Vector3(0, 0, 0), leather, Vector3(1.1, 0.95, 1.0))
		p(sh, S(0.095), Vector3(s * 0.025, 0.02, 0), leather_l, Vector3(0.8, 0.6, 1.0))   # shoulder panel
		p(sh, C(0.088, 0.3), Vector3(0, -0.15, 0), leather)
		p(sh, Y(0.096, 0.094, 0.07), Vector3(0, -0.27, 0), leather_d)   # rolled-up cuff
		p(sh, S(0.068), Vector3(0, -0.29, 0), skin)
		var el := node(sh, Vector3(0, -0.29, 0))
		p(el, C(0.062, 0.22), Vector3(0, -0.1, 0), skin)
		p(el, S(0.054), Vector3(0, -0.27, 0), glove, Vector3(0.74, 1.15, 1.0))
		p(el, Y(0.058, 0.058, 0.05), Vector3(0, -0.21, 0), glove)
		p(el, C(0.03, 0.07), Vector3(0, -0.33, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s < 0:   # silver claw blade on the left wrist
			p(el, Y(0.068, 0.066, 0.08), Vector3(0, -0.16, 0), leather_d)
			for k in 3:
				var bl := p(el, B(0.012, 0.2 - k * 0.04, 0.03), Vector3(-0.07, -0.12 + k * 0.03, -0.02 + k * 0.03), blade, Vector3.ONE, Vector3(-15 + k * 12, 0, 12))
		else:   # his rifle
			p(el, B(0.05, 0.38, 0.07), Vector3(-0.02, -0.41, 0.03), gunm)
			p(el, B(0.052, 0.12, 0.072), Vector3(-0.02, -0.5, 0.03), olive)
			p(el, Y(0.012, 0.012, 0.14), Vector3(-0.02, -0.66, 0.03), gunm)
		arms.append([sh, el])

	# ---- head: serious brown eyes, strong brows, stubble ----
	var head := node(torso, Vector3(0, 1.69 - o, 0.005))
	p(head, S(0.135), Vector3(0, -0.002, 0), skin, Vector3(0.93, 1.15, 1.0))
	p(head, S(0.085), Vector3(0, -0.08, 0.04), skin, Vector3(1.0, 0.7, 1.0))
	p(head, S(0.083), Vector3(0, -0.085, 0.038), _mat(Color(0.55, 0.45, 0.38), 0.8), Vector3(1.01, 0.68, 1.0))   # stubble
	var ez := 0.122
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.126, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.046, 0.012, ez))
		p(eye, S(0.022), Vector3.ZERO, white, Vector3(1.2, 0.6, 0.45))
		p(eye, S(0.0135), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.0065), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.005, 0.016), white)
		p(head, C(0.012, 0.07), Vector3(s * 0.05, 0.04, ez + 0.004), hair_d, Vector3.ONE, Vector3(0, 0, s * 100))   # heavy brows
	p(head, S(0.022), Vector3(0, -0.028, ez + 0.012), skin_dark, Vector3(0.85, 1.15, 1.0))
	p(head, C(0.007, 0.05), Vector3(0, -0.078, ez - 0.002), lip, Vector3.ONE, Vector3(0, 0, 90))
	# hair: messy dark brown, thick on top, locks falling over the forehead, short at the back
	p(head, S(0.142), Vector3(0, 0.03, -0.014), hairc, Vector3(1.0, 0.9, 1.03))
	p(head, S(0.13), Vector3(0, 0.085, 0.0), hairc, Vector3(1.03, 0.66, 1.06))
	p(head, S(0.1), Vector3(-0.01, 0.13, 0.02), hair_l, Vector3(1.1, 0.55, 1.0))
	for s in [-1, 1]:
		p(head, B(0.02, 0.065, 0.03), Vector3(s * 0.125, -0.01, 0.04), hairc)
	var locks := [
		[Vector3(-0.06, 0.12, 0.085), Vector3(-0.1, -0.6, 0.75), 0.11, 0.036],
		[Vector3(-0.015, 0.13, 0.09), Vector3(0.1, -0.65, 0.7), 0.12, 0.038],
		[Vector3(0.035, 0.12, 0.09), Vector3(0.3, -0.6, 0.6), 0.1, 0.034],
		[Vector3(0.08, 0.1, 0.075), Vector3(0.55, -0.7, 0.35), 0.08, 0.03],
		[Vector3(-0.09, 0.1, 0.07), Vector3(-0.55, -0.65, 0.4), 0.08, 0.03],
		[Vector3(-0.04, 0.15, 0.03), Vector3(-0.35, 0.45, 0.8), 0.08, 0.046],
		[Vector3(0.02, 0.155, 0.01), Vector3(0.3, 0.5, 0.75), 0.08, 0.048],
		[Vector3(0.07, 0.14, 0.0), Vector3(0.85, 0.35, 0.3), 0.065, 0.042],
		[Vector3(-0.09, 0.13, -0.01), Vector3(-0.9, 0.3, 0.1), 0.065, 0.042],
		[Vector3(-0.03, 0.15, -0.06), Vector3(-0.35, 0.35, -0.85), 0.07, 0.045],
		[Vector3(0.04, 0.145, -0.07), Vector3(0.35, 0.3, -0.85), 0.07, 0.045],
		[Vector3(0.0, 0.05, -0.12), Vector3(0.0, -0.6, -0.8), 0.07, 0.035],
		[Vector3(-0.1, 0.06, -0.06), Vector3(-0.6, -0.5, -0.6), 0.06, 0.03],
		[Vector3(0.1, 0.06, -0.06), Vector3(0.6, -0.5, -0.6), 0.06, 0.03],
		[Vector3(-0.115, 0.05, 0.03), Vector3(-0.4, -0.85, 0.3), 0.06, 0.026],
		[Vector3(0.115, 0.05, 0.03), Vector3(0.4, -0.85, 0.3), 0.06, 0.026],
	]
	var cols := [hairc, hair_l, hairc, hair_d]
	for i in locks.size():
		_spike(head, locks[i][0], locks[i][1], locks[i][2], locks[i][3], cols[i % 4])
