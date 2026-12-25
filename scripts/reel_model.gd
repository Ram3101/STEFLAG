extends "res://scripts/vex_model.gd"
## REEL, grappling-hook Snatcher (from the person's concept sheet): messy dark brown hair with
## short sides, orange goggles on a headband, earpiece, cream sleeveless hoodie with a burnt-orange
## bottom and hood lining, black tank top with orange lines, bandaged arms, fingerless gloves,
## hook launcher on the right wrist, climbing harness with carabiners, coiled orange rope and a
## glowing grapple hook in the left hand, a rope reel on the belt, olive cargo joggers with knee
## pads, grey-and-orange sneakers. Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Reel"


func _build() -> void:
	var skin_c := Color(0.84, 0.64, 0.5)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.15), 0.6)
	var hairc := _mat(Color(0.14, 0.1, 0.08), 0.55)
	var hair_l := _mat(Color(0.22, 0.16, 0.12), 0.55)
	var fade := _mat(skin_c.lerp(Color(0.14, 0.1, 0.08), 0.82), 0.9)
	var cream := _mat(Color(0.8, 0.76, 0.65), 0.85)       # sleeveless hoodie
	var cream_d := _mat(Color(0.68, 0.64, 0.54), 0.85)
	var rust := _mat(Color(0.72, 0.38, 0.18), 0.8)          # orange bottom + hood lining
	var tank := _mat(Color(0.13, 0.13, 0.14), 0.8)
	var pants := _mat(Color(0.27, 0.29, 0.22), 0.9)         # olive joggers
	var pants_d := _mat(Color(0.2, 0.21, 0.16), 0.9)
	var strap := _mat(Color(0.2, 0.19, 0.17), 0.7)          # harness
	var tan := _mat(Color(0.6, 0.38, 0.22), 0.7)            # leather tabs
	var metal := _mat(Color(0.55, 0.56, 0.58), 0.35, 0.75)
	var metal_d := _mat(Color(0.25, 0.26, 0.28), 0.4, 0.6)
	var bandage := _mat(Color(0.9, 0.86, 0.78), 0.9)
	var glove := _mat(Color(0.22, 0.2, 0.18), 0.6)
	var shoe := _mat(Color(0.33, 0.32, 0.3), 0.7)
	var shoe_d := _mat(Color(0.16, 0.15, 0.14), 0.7)
	var sole := _mat(Color(0.88, 0.85, 0.8), 0.7)
	var pad := _mat(Color(0.22, 0.23, 0.2), 0.6)
	var rope := _mat(Color(0.9, 0.55, 0.2), 0.6)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.6, 0.15)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.45, 0.05)
	glow.emission_energy_multiplier = 1.2
	var lens := StandardMaterial3D.new()
	lens.albedo_color = Color(1.0, 0.55, 0.12)
	lens.metallic = 0.5
	lens.roughness = 0.15
	lens.emission_enabled = true
	lens.emission = Color(0.6, 0.25, 0.0)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.3, 0.22, 0.15), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.64, 0.43, 0.36), 0.5)
	var gunm := _mat(Color(0.14, 0.14, 0.16), 0.45, 0.4)
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.185), Vector3(0, -0.02, 0), pants, Vector3(1.04, 0.62, 0.8))
	p(hips, Y(0.188, 0.188, 0.05), Vector3(0, 0.95 - HIP, 0), strap, Vector3(1.03, 1, 0.83))   # harness belt
	p(hips, B(0.09, 0.05, 0.02), Vector3(0, 0.95 - HIP, 0.155), metal)                         # buckle
	p(hips, B(0.05, 0.025, 0.024), Vector3(0, 0.95 - HIP, 0.158), metal_d)
	# carabiners hanging from the belt
	for cx in [-0.13, 0.06, -0.16]:
		var cz := 0.14 if cx > -0.15 else -0.08
		p(hips, Y(0.022, 0.022, 0.01), Vector3(cx, 0.9 - HIP, cz), metal, Vector3(1, 1, 1), Vector3(90, 0, 0))
		p(hips, B(0.012, 0.06, 0.012), Vector3(cx, 0.87 - HIP, cz), metal)
	# rope reel on the right hip
	p(hips, Y(0.065, 0.065, 0.06), Vector3(0.2, 0.9 - HIP, -0.02), metal_d, Vector3.ONE, Vector3(0, 0, 90))
	p(hips, Y(0.055, 0.055, 0.045), Vector3(0.205, 0.9 - HIP, -0.02), rope, Vector3.ONE, Vector3(0, 0, 90))
	p(hips, Y(0.07, 0.07, 0.008), Vector3(0.235, 0.9 - HIP, -0.02), metal, Vector3.ONE, Vector3(0, 0, 90))
	p(hips, Y(0.07, 0.07, 0.008), Vector3(0.175, 0.9 - HIP, -0.02), metal, Vector3.ONE, Vector3(0, 0, 90))

	# ---- legs: olive joggers with harness leg loops, knee pads, sneakers ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.11, 0, 0))
		p(hip, C(0.104, 0.45), Vector3(0, 0.72 - HIP, 0), pants)
		p(hip, B(0.05, 0.15, 0.11), Vector3(s * 0.105, 0.64 - HIP, 0.01), pants_d)   # cargo pocket
		p(hip, B(0.052, 0.03, 0.112), Vector3(s * 0.106, 0.71 - HIP, 0.01), pants)   # pocket flap
		p(hip, Y(0.108, 0.108, 0.03), Vector3(0, 0.76 - HIP, 0), strap)              # leg loop
		p(hip, B(0.03, 0.04, 0.02), Vector3(s * 0.02, 0.76 - HIP, 0.105), tan)
		p(hip, B(0.03, 0.12, 0.02), Vector3(s * 0.1, 0.83 - HIP, 0.06), strap)       # strap up to the belt
		p(hip, B(0.11, 0.025, 0.11), Vector3(0, 0.6 - HIP, 0.0), tan, Vector3(1, 1, 0.9))   # thigh tab
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.088), Vector3(0, 0, 0.005), pants)
		p(knee, S(0.08), Vector3(0, 0.0, 0.058), pad, Vector3(1.0, 1.2, 0.6))       # knee pad
		p(knee, C(0.084, 0.28), Vector3(0, 0.33 - KNEE, 0), pants)
		p(knee, Y(0.07, 0.074, 0.07), Vector3(0, 0.18 - KNEE, 0), pants_d)          # jogger cuff
		# high-top sneakers: grey with orange bits and white soles
		p(knee, Y(0.072, 0.076, 0.11), Vector3(0, 0.1 - KNEE, 0), shoe)
		p(knee, B(0.13, 0.03, 0.27), Vector3(0, 0.015 - KNEE, 0.045), sole)
		p(knee, S(0.072), Vector3(0, 0.06 - KNEE, 0.11), shoe, Vector3(0.95, 0.6, 1.1))
		p(knee, S(0.078), Vector3(0, 0.07 - KNEE, 0.02), shoe, Vector3(0.95, 0.8, 1.4))
		p(knee, B(0.11, 0.03, 0.06), Vector3(0, 0.1 - KNEE, 0.07), shoe_d)          # strap
		p(knee, B(0.006, 0.04, 0.1), Vector3(s * 0.067, 0.06 - KNEE, 0.06), rust)   # orange side stripe
		p(knee, B(0.12, 0.012, 0.08), Vector3(0, 0.035 - KNEE, 0.15), rust)
		legs.append([hip, knee])

	# ---- upper body: black tank, cream sleeveless hoodie with an orange bottom ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.17), Vector3(0, 1.06 - o, 0), tank, Vector3(1.04, 1.15, 0.78))
	p(torso, S(0.2), Vector3(0, 1.26 - o, 0), tank, Vector3(1.12, 1.0, 0.72))
	for s in [-1, 1]:   # orange lines on the tank
		p(torso, B(0.006, 0.2, 0.004), Vector3(s * 0.05, 1.2 - o, 0.146), glow)
	# open vest: two front panels, back, orange band at the bottom, frayed arm holes
	for s in [-1, 1]:
		p(torso, B(0.11, 0.33, 0.045), Vector3(s * 0.13, 1.22 - o, 0.12), cream, Vector3.ONE, Vector3(0, s * -12, 0))
		p(torso, B(0.11, 0.1, 0.05), Vector3(s * 0.13, 1.03 - o, 0.122), rust, Vector3.ONE, Vector3(0, s * -12, 0))
		p(torso, B(0.06, 0.06, 0.012), Vector3(s * 0.13, 1.06 - o, 0.155), rust.duplicate(), Vector3.ONE, Vector3(0, s * -12, 0))   # pocket
		p(torso, B(0.045, 0.36, 0.22), Vector3(s * 0.195, 1.2 - o, -0.01), cream)                      # sides
		p(torso, B(0.05, 0.1, 0.225), Vector3(s * 0.195, 1.03 - o, -0.01), rust)
		p(torso, Y(0.006, 0.006, 0.12), Vector3(s * 0.05, 1.37 - o, 0.15), rust)                        # hood strings
		p(torso, S(0.008), Vector3(s * 0.05, 1.31 - o, 0.152), metal)
		for k in 3:   # frayed edge at the shoulder
			p(torso, B(0.02, 0.03, 0.02), Vector3(s * 0.24, 1.42 - k * 0.03 - o, 0.03 - k * 0.03), cream_d, Vector3.ONE, Vector3(0, 0, s * (20 + k * 15)))
	p(torso, B(0.36, 0.4, 0.045), Vector3(0, 1.22 - o, -0.135), cream)
	p(torso, B(0.39, 0.11, 0.055), Vector3(0, 1.03 - o, -0.137), rust)
	p(torso, B(0.39, 0.03, 0.06), Vector3(0, 0.98 - o, -0.135), cream_d)       # ribbed hem
	p(torso, B(0.3, 0.006, 0.006), Vector3(0, 1.2 - o, -0.162), cream_d)        # back seam
	# hood: cream outside, orange lining, lying on the shoulders
	p(torso, S(0.13), Vector3(0, 1.47 - o, -0.06), cream, Vector3(1.35, 0.7, 1.1))
	p(torso, S(0.1), Vector3(0, 1.49 - o, -0.03), rust, Vector3(1.3, 0.55, 1.0))
	p(torso, S(0.1), Vector3(0, 1.43 - o, -0.16), cream, Vector3(1.0, 1.1, 0.6))
	p(torso, Y(0.066, 0.072, 0.1), Vector3(0, 1.51 - o, 0), skin)
	# harness straps over the chest
	for s in [-1, 1]:
		p(torso, B(0.035, 0.3, 0.012), Vector3(s * 0.08, 1.1 - o, 0.15), strap, Vector3.ONE, Vector3(0, 0, s * 8))
	p(torso, B(0.18, 0.03, 0.012), Vector3(0, 1.0 - o, 0.152), strap)

	# ---- arms: bare, bandaged, fingerless gloves; hook launcher on the right wrist ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.25, 1.37 - o, 0))
		p(sh, S(0.085), Vector3(s * -0.005, -0.01, 0), skin, Vector3(1.1, 0.95, 1.0))
		p(sh, C(0.066, 0.32), Vector3(0, -0.15, 0), skin)
		p(sh, S(0.06), Vector3(s * 0.005, -0.12, 0.02), skin, Vector3(1.0, 1.4, 0.9))   # muscles
		if s < 0:   # bandage on the left upper arm
			p(sh, Y(0.07, 0.07, 0.06), Vector3(0, -0.13, 0), bandage)
			p(sh, Y(0.071, 0.071, 0.01), Vector3(0, -0.12, 0), bandage.duplicate())
		p(sh, S(0.062), Vector3(0, -0.3, 0), skin)
		var el := node(sh, Vector3(0, -0.3, 0))
		p(el, C(0.058, 0.2), Vector3(0, -0.08, 0), skin)
		for k in 4:   # wrapped forearm
			p(el, Y(0.062 - k * 0.002, 0.062 - k * 0.002, 0.035), Vector3(0, -0.06 - k * 0.04, 0), bandage, Vector3.ONE, Vector3(0, 0, 4 * (k % 2 * 2 - 1)))
		p(el, S(0.048), Vector3(0, -0.25, 0), glove, Vector3(0.75, 1.15, 1.0))
		p(el, C(0.028, 0.06), Vector3(0, -0.3, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s > 0:   # hook launcher on the wrist + gun
			p(el, B(0.07, 0.15, 0.08), Vector3(0.025, -0.15, 0.0), metal_d)
			p(el, Y(0.02, 0.02, 0.16), Vector3(0.06, -0.15, 0.03), metal)
			p(el, B(0.012, 0.08, 0.04), Vector3(0.062, -0.15, -0.02), glow)
			p(el, B(0.05, 0.34, 0.07), Vector3(-0.02, -0.4, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.08), Vector3(-0.02, -0.33, 0.08), gunm)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.62, 0.03), gunm)
			p(el, B(0.052, 0.03, 0.072), Vector3(-0.02, -0.48, 0.03), glow)
		else:       # coiled rope and the glowing grapple hook in the left hand
			for k in 4:   # loops of rope hanging from the fist
				var tm := TorusMesh.new()
				tm.inner_radius = 0.07 + k * 0.012
				tm.outer_radius = tm.inner_radius + 0.014
				tm.rings = 16
				tm.ring_segments = 6
				p(el, tm, Vector3(0.01 * k, -0.36 - k * 0.035, 0.03), rope, Vector3(1, 1.25, 1), Vector3(90, 0, 8 * k - 12))
			var hk := node(el, Vector3(0, -0.6, 0.04))
			_cable(el, Vector3(0, -0.3, 0.03), Vector3(0, -0.56, 0.04), 0.007, rope)
			p(hk, Y(0.012, 0.012, 0.03), Vector3(0, 0.03, 0), metal)          # ring
			p(hk, Y(0.022, 0.026, 0.09), Vector3(0, -0.03, 0), metal_d)        # shaft
			for c in 3:
				var a := c * TAU / 3.0
				var tip := Vector3(cos(a) * 0.07, -0.09, sin(a) * 0.07)
				_cable(hk, Vector3(0, -0.06, 0), tip, 0.012, metal)
				_cable(hk, tip, tip + Vector3(cos(a) * 0.01, 0.05, sin(a) * 0.01), 0.01, glow)   # glowing claw tip
		arms.append([sh, el])

	# ---- head: friendly smile, earpiece, orange goggles on a headband ----
	var head := node(torso, Vector3(0, 1.675 - o, 0.005))
	p(head, S(0.133), Vector3(0, -0.002, 0), skin, Vector3(0.95, 1.14, 1.0))
	p(head, S(0.12), Vector3(0, -0.055, 0.012), skin, Vector3(0.95, 0.9, 1.0))   # jaw
	var ez := 0.12
	for s in [-1, 1]:
		p(head, S(0.028), Vector3(s * 0.128, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))   # ears
		var eye := node(head, Vector3(s * 0.045, 0.012, ez))
		p(eye, S(0.021), Vector3.ZERO, white, Vector3(1.2, 0.65, 0.45))
		p(eye, S(0.013), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.006), Vector3(0, -0.001, 0.013), black, Vector3(1, 1, 0.4))
		p(head, C(0.009, 0.062), Vector3(s * 0.048, 0.043, ez + 0.004), hairc, Vector3.ONE, Vector3(0, 0, s * 100))   # brows
	p(head, S(0.022), Vector3(0, -0.026, ez + 0.012), skin_dark, Vector3(0.85, 1.15, 1.0))   # nose
	p(head, C(0.007, 0.046), Vector3(0, -0.074, ez + 0.006), lip, Vector3.ONE, Vector3(-8, 0, 90))   # smile
	for s in [-1, 1]:
		p(head, S(0.006), Vector3(s * 0.025, -0.07, ez - 0.004), lip)
	# earpiece on the right ear
	p(head, B(0.02, 0.035, 0.03), Vector3(0.138, -0.01, 0.0), black)
	p(head, B(0.008, 0.008, 0.045), Vector3(0.138, -0.03, 0.035), black)
	# hair: short faded sides, thick messy top
	p(head, S(0.136), Vector3(0, 0.005, -0.02), fade, Vector3(0.985, 1.02, 1.0))
	p(head, S(0.135), Vector3(0, 0.075, -0.006), hairc, Vector3(1.0, 0.78, 1.05))
	p(head, S(0.1), Vector3(0, 0.12, 0.01), hair_l, Vector3(1.1, 0.6, 1.05))
	var locks := [
		[Vector3(-0.06, 0.125, 0.075), Vector3(-0.35, 0.1, 0.9), 0.08, 0.04],
		[Vector3(-0.01, 0.135, 0.08), Vector3(0.0, 0.05, 1.0), 0.085, 0.042],
		[Vector3(0.045, 0.13, 0.075), Vector3(0.4, 0.05, 0.9), 0.08, 0.04],
		[Vector3(-0.025, 0.115, 0.1), Vector3(-0.15, -0.7, 0.65), 0.07, 0.028],   # lock on the forehead
		[Vector3(0.02, 0.118, 0.1), Vector3(0.25, -0.6, 0.7), 0.06, 0.026],
		[Vector3(-0.05, 0.15, 0.02), Vector3(-0.45, 0.35, 0.75), 0.07, 0.045],
		[Vector3(0.035, 0.155, 0.01), Vector3(0.5, 0.35, 0.7), 0.07, 0.045],
		[Vector3(0.0, 0.16, -0.03), Vector3(0.05, 0.45, 0.85), 0.065, 0.045],
		[Vector3(-0.08, 0.135, -0.02), Vector3(-0.9, 0.25, 0.2), 0.065, 0.04],
		[Vector3(0.085, 0.135, -0.02), Vector3(0.9, 0.25, 0.15), 0.065, 0.04],
		[Vector3(0.0, 0.14, -0.08), Vector3(0.0, 0.2, -0.95), 0.065, 0.042],
		[Vector3(-0.055, 0.13, -0.075), Vector3(-0.55, 0.15, -0.8), 0.06, 0.04],
		[Vector3(0.055, 0.13, -0.075), Vector3(0.55, 0.15, -0.8), 0.06, 0.04],
	]
	var cols := [hairc, hair_l, hairc, hairc, hair_l, hairc, hair_l, hairc, hairc, hair_l, hairc, hairc, hair_l]
	for i in locks.size():
		_lock(head, locks[i][0], locks[i][1], locks[i][2] * 1.25, locks[i][3] * 1.2, cols[i])
	# headband with the goggles pushed up on the forehead
	p(head, Y(0.142, 0.142, 0.028), Vector3(0, 0.07, -0.005), strap, Vector3(0.98, 1.0, 1.02), Vector3(-8, 0, 0))
	for s in [-1, 1]:
		var g := Vector3(s * 0.045, 0.085, 0.13)
		p(head, Y(0.034, 0.034, 0.03), g, metal_d, Vector3.ONE, Vector3(80, 0, 0))
		p(head, Y(0.027, 0.027, 0.032), g + Vector3(0, 0.003, 0.003), lens, Vector3.ONE, Vector3(80, 0, 0))
	p(head, B(0.03, 0.014, 0.02), Vector3(0, 0.085, 0.14), metal_d)
