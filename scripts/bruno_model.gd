extends "res://scripts/kai_model.gd"
## BRUNO 3D model (from the person's concept sheet): navy tactical uniform, plate carrier,
## pads, gloves, boots, helmet on the vest, short fade. Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Bruno"


func _build() -> void:
	var skin_c := Color(0.86, 0.66, 0.53)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.15), 0.6)
	var hairc := _mat(Color(0.28, 0.18, 0.11), 0.55)
	var navy := _mat(Color(0.11, 0.14, 0.24), 0.9)
	var navy_d := _mat(Color(0.07, 0.09, 0.16), 0.9)
	var gear := _mat(Color(0.1, 0.1, 0.11), 0.7)
	var gear_l := _mat(Color(0.17, 0.17, 0.18), 0.7)
	var buckle := _mat(Color(0.3, 0.3, 0.32), 0.4, 0.5)
	var boot := _mat(Color(0.06, 0.06, 0.07), 0.5)
	var cyan := _mat(Color(0.3, 0.85, 1.0), 0.3)
	var orange := _mat(Color(1.0, 0.65, 0.25), 0.4)
	var patch := _mat(Color(0.03, 0.03, 0.04), 0.6)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.22, 0.3, 0.35), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.6, 0.4, 0.35), 0.5)
	var visor := _mat(Color(0.25, 0.28, 0.32), 0.15, 0.6)
	var gunm := _mat(Color(0.14, 0.14, 0.16), 0.45, 0.4)
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.18), Vector3(0, -0.02, 0), navy, Vector3(1.02, 0.62, 0.8))
	# belt with pouches
	p(hips, Y(0.182, 0.182, 0.05), Vector3(0, 0.95 - HIP, 0), gear, Vector3(1.03, 1, 0.83))
	p(hips, B(0.07, 0.045, 0.02), Vector3(0, 0.95 - HIP, 0.15), buckle)
	for ang in [-120.0, -40.0, 140.0, 220.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.18, 0.94 - HIP, cos(deg_to_rad(ang)) * 0.15)
		p(hips, B(0.07, 0.08, 0.045), bp, gear_l, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))

	# ---- legs (pivot at the hip, knee joint below) ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.11, 0, 0))
		p(hip, C(0.097, 0.44), Vector3(0, 0.72 - HIP, 0), navy)
		p(hip, B(0.04, 0.14, 0.12), Vector3(s * 0.098, 0.62 - HIP, 0), navy_d)
		p(hip, B(0.046, 0.04, 0.125), Vector3(s * 0.1, 0.68 - HIP, 0), navy)
		p(hip, Y(0.1, 0.1, 0.03), Vector3(0, 0.6 - HIP, 0), gear)
		if s > 0:   # holster with pistol
			p(hip, B(0.06, 0.2, 0.1), Vector3(0.1, 0.66 - HIP, 0.02), gear)
			p(hip, B(0.035, 0.08, 0.06), Vector3(0.1, 0.79 - HIP, 0.02), gear_l)
			p(hip, Y(0.1, 0.1, 0.03), Vector3(0, 0.72 - HIP, 0), gear)
		else:
			p(hip, B(0.05, 0.13, 0.09), Vector3(-0.1, 0.66 - HIP, 0), gear)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.08), Vector3(0, 0, 0.005), navy)
		p(knee, S(0.07), Vector3(0, 0, 0.055), gear, Vector3(1.0, 1.15, 0.6))   # knee pad
		p(knee, Y(0.081, 0.081, 0.025), Vector3(0, 0.47 - KNEE, 0), gear)
		p(knee, C(0.074, 0.34), Vector3(0, 0.38 - KNEE, 0), navy)
		p(knee, Y(0.07, 0.074, 0.2), Vector3(0, 0.2 - KNEE, 0), boot)
		for k in 3:
			p(knee, B(0.07, 0.006, 0.01), Vector3(0, 0.15 + k * 0.045 - KNEE, 0.07), gear_l)
		p(knee, B(0.115, 0.04, 0.26), Vector3(0, 0.02 - KNEE, 0.04), gear)
		p(knee, S(0.07), Vector3(0, 0.07 - KNEE, 0.1), boot, Vector3(0.95, 0.65, 1.05))
		p(knee, S(0.076), Vector3(0, 0.085 - KNEE, 0.02), boot, Vector3(0.95, 0.85, 1.45))
		legs.append([hip, knee])

	# ---- upper body: shirt + plate carrier ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.17), Vector3(0, 1.06 - o, 0), navy, Vector3(1.06, 1.15, 0.8))
	p(torso, S(0.205), Vector3(0, 1.26 - o, 0), navy, Vector3(1.16, 1.0, 0.7))
	p(torso, Y(0.07, 0.08, 0.08), Vector3(0, 1.47 - o, 0), navy_d)
	p(torso, Y(0.062, 0.068, 0.1), Vector3(0, 1.5 - o, 0), skin)
	p(torso, B(0.33, 0.32, 0.06), Vector3(0, 1.22 - o, 0.115), gear)
	p(torso, B(0.34, 0.36, 0.06), Vector3(0, 1.22 - o, -0.12), gear)
	p(torso, Y(0.2, 0.2, 0.22), Vector3(0, 1.16 - o, 0), gear, Vector3(1.02, 1, 0.78))
	for s in [-1, 1]:
		p(torso, B(0.07, 0.04, 0.26), Vector3(s * 0.12, 1.43 - o, 0), gear)
		p(torso, B(0.035, 0.008, 0.006), Vector3(s * 0.07, 1.36 - o, 0.149), cyan if s < 0 else orange)
	p(torso, B(0.12, 0.04, 0.006), Vector3(0, 1.33 - o, 0.148), patch)
	p(torso, B(0.09, 0.012, 0.004), Vector3(0, 1.333 - o, 0.152), white)
	for i in 3:
		p(torso, B(0.085, 0.12, 0.05), Vector3(-0.1 + i * 0.1, 1.13 - o, 0.165), gear_l)
		p(torso, B(0.088, 0.03, 0.054), Vector3(-0.1 + i * 0.1, 1.19 - o, 0.166), gear)
	for k in 4:
		p(torso, B(0.3, 0.012, 0.006), Vector3(0, 1.1 + k * 0.06 - o, -0.152), gear_l)
	p(torso, B(0.2, 0.12, 0.06), Vector3(0, 1.17 - o, -0.175), gear_l)
	p(torso, B(0.06, 0.12, 0.04), Vector3(0.09, 1.32 - o, -0.17), gear_l)
	p(torso, Y(0.005, 0.006, 0.22), Vector3(0.1, 1.48 - o, -0.17), black)
	var helm := node(torso, Vector3(-0.22, 1.16 - o, 0.12), Vector3(0, -30, 80))
	p(helm, S(0.11), Vector3.ZERO, gear, Vector3(1, 0.8, 1.05))
	p(helm, S(0.1), Vector3(0, -0.01, 0.03), visor, Vector3(0.95, 0.6, 1.0))
	p(torso, Y(0.012, 0.012, 0.06), Vector3(-0.17, 1.22 - o, 0.14), buckle, Vector3.ONE, Vector3(0, 0, 20))

	# ---- arms (pivot at the shoulder, elbow below); right hand holds the gun ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.25, 1.37 - o, 0))
		p(sh, S(0.084), Vector3(s * -0.01, 0, 0), navy, Vector3(1.1, 0.9, 1.0))
		p(sh, S(0.08), Vector3(s * 0.02, -0.04, 0), gear, Vector3(1.05, 1.2, 1.1))
		p(sh, B(0.012, 0.05, 0.05), Vector3(s * 0.085, -0.06, 0), gear_l)
		p(sh, C(0.076, 0.34), Vector3(0, -0.15, 0), navy)
		p(sh, S(0.07), Vector3(0, -0.3, 0), navy)
		p(sh, S(0.06), Vector3(0, -0.3, -0.04), gear, Vector3(1, 1.1, 0.6))
		var el := node(sh, Vector3(0, -0.3, 0))
		p(el, C(0.065, 0.22), Vector3(0, -0.09, 0), navy)
		p(el, Y(0.042, 0.05, 0.08), Vector3(0, -0.2, 0), skin)
		p(el, Y(0.046, 0.046, 0.05), Vector3(0, -0.245, 0), gear_l)
		p(el, S(0.047), Vector3(0, -0.29, 0), gear, Vector3(0.7, 1.15, 1.0))
		p(el, C(0.03, 0.09), Vector3(0, -0.35, 0.005), gear, Vector3(0.7, 1, 1.2))
		p(el, C(0.015, 0.06), Vector3(s * -0.012, -0.29, 0.04), gear, Vector3.ONE, Vector3(30, 0, s * 15))
		if s < 0:   # glowing wrist screen
			p(el, B(0.03, 0.06, 0.05), Vector3(-0.045, -0.2, 0.02), cyan)
		else:       # gun
			p(el, B(0.05, 0.34, 0.07), Vector3(-0.02, -0.4, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.08), Vector3(-0.02, -0.33, 0.08), gunm)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.62, 0.03), gunm)
			p(el, B(0.052, 0.03, 0.072), Vector3(-0.02, -0.48, 0.03), orange)
		arms.append([sh, el])

	# ---- head ----
	var head := node(torso, Vector3(0, 1.665 - o, 0.005))
	p(head, S(0.135), Vector3(0, -0.002, 0), skin, Vector3(0.96, 1.14, 1.0))
	var ez := 0.122
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.128, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.047, 0.01, ez))
		p(eye, S(0.024), Vector3.ZERO, white, Vector3(1.15, 0.8, 0.45))
		p(eye, S(0.0145), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.007), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.006, 0.016), white)
		p(eye, B(0.052, 0.007, 0.012), Vector3(0, 0.018, 0.006), black, Vector3.ONE, Vector3(0, 0, s * -4))
		p(head, C(0.01, 0.062), Vector3(s * 0.05, 0.048, ez + 0.004), hairc, Vector3.ONE, Vector3(0, 0, s * 98))
	p(head, S(0.016), Vector3(0.135, -0.005, 0.01), black)   # earpiece + mic
	p(head, Y(0.004, 0.004, 0.1), Vector3(0.125, -0.045, 0.055), black, Vector3.ONE, Vector3(-55, 0, -15))
	p(head, S(0.009), Vector3(0.09, -0.08, 0.1), black)
	p(head, S(0.024), Vector3(0, -0.028, ez + 0.012), skin_dark, Vector3(0.9, 1.1, 1.0))
	p(head, C(0.008, 0.042), Vector3(0, -0.077, ez - 0.004), lip, Vector3.ONE, Vector3(0, 0, 90))
	p(head, C(0.006, 0.014), Vector3(-0.024, -0.077, ez - 0.006), lip, Vector3.ONE, Vector3(0, -20, 90))
	p(head, C(0.006, 0.014), Vector3(0.024, -0.077, ez - 0.006), lip, Vector3.ONE, Vector3(0, 20, 90))
	var hc: Color = hairc.albedo_color
	p(head, S(0.13), Vector3(0, -0.025, -0.04), _mat(skin_c.lerp(hc, 0.55), 0.9), Vector3(0.96, 1.05, 0.95))
	var bands := [[0.65, 0.1368, -0.02, -0.032, 1.03], [0.75, 0.1374, 0.0, -0.022, 0.99],
			[0.85, 0.1384, 0.025, -0.026, 0.92], [0.93, 0.1394, 0.048, -0.028, 0.85]]
	for b in bands:
		p(head, S(b[1]), Vector3(0, b[2], b[3]), _mat(skin_c.lerp(hc, b[0]), 0.9), Vector3(0.975, b[4], 1.0))
	p(head, S(0.138), Vector3(0, 0.075, -0.012), hairc, Vector3(0.97, 0.75, 1.03))
	var tufts := [Vector3(0.0, 0.14, 0.085), Vector3(-0.055, 0.13, 0.07), Vector3(0.055, 0.13, 0.065),
			Vector3(-0.03, 0.16, 0.03), Vector3(0.035, 0.16, 0.025), Vector3(0, 0.165, -0.03),
			Vector3(-0.065, 0.14, -0.01), Vector3(0.07, 0.14, -0.015), Vector3(0.0, 0.15, -0.08),
			Vector3(-0.04, 0.155, -0.06), Vector3(0.045, 0.155, -0.06)]
	var rots := [12, 40, -18, 70, 5, -30, 55, 20, -45, 80, 33]
	for i in tufts.size():
		p(head, S(0.04), tufts[i] - Vector3(0, 0.012, 0), hairc, Vector3(1.2, 0.6, 1.2), Vector3(rots[i] * 0.3, rots[i], -rots[i] * 0.25))
	for i in 4:
		p(head, S(0.03), Vector3(-0.05 + i * 0.033, 0.105, 0.105), hairc, Vector3(1.1, 0.8, 0.7), Vector3(0, 0, [20, -15, 25, -20][i]))
