extends "res://scripts/vex_model.gd"
## RIO (from the person's concept sheet): messy black hair falling over the forehead, an earpiece
## with a little mic, navy bomber jacket with cream shoulder panels, a high collar with a glowing
## teal lining, teal light stripes on the sleeves, black tee, olive chest harness with glowing
## cells, a metal left arm with glowing orbs and a blue-purple energy swirl around the fist,
## fingerless glove on the right, a power canister on the right thigh, dark cargo pants with teal
## lines, armored knee pads, black boots with glowing soles. Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Rio"


func _build() -> void:
	var skin_c := Color(0.78, 0.6, 0.47)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.15), 0.6)
	var hairc := _mat(Color(0.06, 0.06, 0.08), 0.5)
	var hair_l := _mat(Color(0.12, 0.12, 0.15), 0.5)
	var navy := _mat(Color(0.17, 0.18, 0.3), 0.8)            # jacket
	var navy_d := _mat(Color(0.11, 0.12, 0.2), 0.85)
	var cream := _mat(Color(0.66, 0.65, 0.6), 0.85)           # shoulder panels
	var tee := _mat(Color(0.08, 0.08, 0.1), 0.8)
	var pants := _mat(Color(0.2, 0.22, 0.26), 0.9)
	var pants_d := _mat(Color(0.14, 0.15, 0.18), 0.9)
	var strap := _mat(Color(0.27, 0.27, 0.22), 0.75)         # olive harness
	var strap_d := _mat(Color(0.2, 0.2, 0.17), 0.75)
	var metal := _mat(Color(0.56, 0.58, 0.62), 0.3, 0.8)
	var metal_d := _mat(Color(0.26, 0.28, 0.32), 0.35, 0.7)
	var glove := _mat(Color(0.1, 0.1, 0.11), 0.6)
	var boot := _mat(Color(0.1, 0.1, 0.11), 0.6)
	var pad := _mat(Color(0.34, 0.36, 0.4), 0.5, 0.4)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.05, 0.6, 0.6)
	glow.emission_enabled = true
	glow.emission = Color(0.0, 0.75, 0.72)
	glow.emission_energy_multiplier = 0.9
	var swirl := StandardMaterial3D.new()
	swirl.albedo_color = Color(0.45, 0.55, 1.0, 0.75)
	swirl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	swirl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	swirl.cull_mode = BaseMaterial3D.CULL_DISABLED
	var swirl2 := swirl.duplicate()
	swirl2.albedo_color = Color(0.65, 0.4, 1.0, 0.65)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.22, 0.15, 0.1), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.6, 0.42, 0.36), 0.5)
	var gunm := _mat(Color(0.14, 0.14, 0.16), 0.45, 0.4)
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.185), Vector3(0, -0.02, 0), pants, Vector3(1.04, 0.62, 0.8))
	p(hips, Y(0.188, 0.188, 0.045), Vector3(0, 0.95 - HIP, 0), black, Vector3(1.03, 1, 0.83))   # belt
	p(hips, B(0.08, 0.05, 0.02), Vector3(0, 0.95 - HIP, 0.155), metal_d)                         # buckle
	p(hips, B(0.05, 0.02, 0.022), Vector3(0, 0.95 - HIP, 0.158), metal)
	p(hips, B(0.07, 0.1, 0.05), Vector3(-0.16, 0.9 - HIP, -0.1), strap)                          # pouch at the back

	# ---- legs: dark cargo pants, teal lines, thigh straps, armored knees, glowing boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.11, 0, 0))
		p(hip, C(0.104, 0.45), Vector3(0, 0.72 - HIP, 0), pants)
		p(hip, B(0.05, 0.15, 0.11), Vector3(s * 0.105, 0.64 - HIP, 0.01), pants_d)   # cargo pocket
		p(hip, B(0.052, 0.03, 0.112), Vector3(s * 0.106, 0.71 - HIP, 0.01), pants)
		p(hip, B(0.005, 0.32, 0.006), Vector3(s * 0.04, 0.7 - HIP, 0.1), glow)       # teal line down the front
		for k in 2:   # thigh straps
			p(hip, Y(0.108, 0.108, 0.025), Vector3(0, 0.78 - HIP - k * 0.12, 0), strap_d)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.088), Vector3(0, 0, 0.005), pants)
		# armored knee pad: grey plate with a teal light
		p(knee, B(0.12, 0.14, 0.05), Vector3(0, 0.0, 0.07), pad, Vector3.ONE, Vector3(-6, 0, 0))
		p(knee, B(0.13, 0.04, 0.05), Vector3(0, 0.07, 0.065), pad)
		p(knee, B(0.04, 0.012, 0.006), Vector3(0, -0.03, 0.1), glow)
		p(knee, Y(0.09, 0.09, 0.025), Vector3(0, 0.0, 0.0), strap_d)
		p(knee, C(0.084, 0.28), Vector3(0, 0.33 - KNEE, 0), pants)
		p(knee, B(0.005, 0.18, 0.006), Vector3(s * 0.03, 0.3 - KNEE, 0.085), glow)
		# tall black boots, strap, glowing strip around the sole
		p(knee, Y(0.08, 0.084, 0.2), Vector3(0, 0.12 - KNEE, 0), boot)
		p(knee, Y(0.086, 0.086, 0.03), Vector3(0, 0.19 - KNEE, 0), boot)
		p(knee, B(0.12, 0.03, 0.08), Vector3(0, 0.15 - KNEE, 0.06), strap_d)
		p(knee, S(0.08), Vector3(0, 0.06 - KNEE, 0.1), boot, Vector3(0.95, 0.65, 1.2))
		p(knee, B(0.135, 0.035, 0.28), Vector3(0, 0.02 - KNEE, 0.045), black)
		p(knee, B(0.14, 0.01, 0.285), Vector3(0, 0.03 - KNEE, 0.045), glow)
		if s > 0:   # power canister clipped to the right thigh
			var cz := Vector3(s * 0.12, 0.62 - HIP, 0.02)
			p(hip, Y(0.045, 0.045, 0.2), cz, metal_d)
			p(hip, Y(0.047, 0.047, 0.02), cz + Vector3(0, 0.07, 0), metal)
			p(hip, Y(0.047, 0.047, 0.02), cz + Vector3(0, -0.07, 0), metal)
			p(hip, Y(0.046, 0.046, 0.08), cz, glow, Vector3(1, 1, 1))
			p(hip, Y(0.048, 0.048, 0.05), cz, metal_d)
		legs.append([hip, knee])

	# ---- upper body: black tee, navy bomber with cream panels and a high glowing collar ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.17), Vector3(0, 1.06 - o, 0), tee, Vector3(1.04, 1.15, 0.78))
	p(torso, S(0.2), Vector3(0, 1.26 - o, 0), tee, Vector3(1.12, 1.0, 0.72))
	for s in [-1, 1]:
		# open front panels: navy below, cream across the chest and shoulders
		p(torso, B(0.12, 0.2, 0.05), Vector3(s * 0.13, 1.1 - o, 0.125), navy, Vector3.ONE, Vector3(0, s * -12, 0))
		p(torso, B(0.12, 0.17, 0.05), Vector3(s * 0.135, 1.3 - o, 0.115), cream, Vector3.ONE, Vector3(0, s * -12, 0))
		p(torso, B(0.012, 0.36, 0.055), Vector3(s * 0.075, 1.2 - o, 0.14), cream)    # zip edge
		p(torso, B(0.05, 0.36, 0.23), Vector3(s * 0.2, 1.2 - o, -0.01), navy)        # sides
		p(torso, B(0.05, 0.1, 0.23), Vector3(s * 0.21, 1.37 - o, -0.01), cream)
		p(torso, B(0.004, 0.06, 0.006), Vector3(s * 0.13, 1.1 - o, 0.152), glow)      # pocket light
		# high collar: navy outside, glowing teal inside
		p(torso, B(0.012, 0.1, 0.02), Vector3(s * 0.035, 1.52 - o, 0.1), glow, Vector3.ONE, Vector3(-8, s * 20, 0))   # glowing lining at the opening
	p(torso, B(0.38, 0.4, 0.05), Vector3(0, 1.22 - o, -0.135), navy)
	p(torso, B(0.36, 0.12, 0.052), Vector3(0, 1.38 - o, -0.136), cream)            # cream yoke on the back
	p(torso, B(0.4, 0.05, 0.27), Vector3(0, 0.99 - o, -0.005), navy_d)             # ribbed hem
	p(torso, Y(0.105, 0.12, 0.13), Vector3(0, 1.5 - o, -0.005), navy, Vector3(1.0, 1, 0.95))     # high collar
	p(torso, Y(0.1, 0.112, 0.1), Vector3(0, 1.515 - o, -0.005), glow, Vector3(1.0, 1, 0.95))     # teal inside
	p(torso, B(0.06, 0.13, 0.03), Vector3(0, 1.5 - o, 0.11), tee)                                  # open front
	p(torso, Y(0.066, 0.072, 0.1), Vector3(0, 1.51 - o, 0), skin)
	# chest harness: olive straps, a band of glowing cells across the chest, a plate on the back
	for s in [-1, 1]:
		p(torso, B(0.04, 0.34, 0.014), Vector3(s * 0.1, 1.24 - o, 0.155), strap, Vector3.ONE, Vector3(0, 0, s * -10))
		p(torso, B(0.04, 0.4, 0.014), Vector3(s * 0.1, 1.22 - o, -0.168), strap, Vector3.ONE, Vector3(0, 0, s * 22))   # X on the back
	p(torso, B(0.3, 0.045, 0.014), Vector3(0, 1.2 - o, 0.158), strap)
	for k in 4:
		var cx := -0.11 + k * 0.065
		p(torso, Y(0.022, 0.022, 0.07), Vector3(cx, 1.22 - o, 0.17), metal_d)
		p(torso, Y(0.023, 0.023, 0.02), Vector3(cx, 1.23 - o, 0.17), glow)
	p(torso, B(0.16, 0.14, 0.03), Vector3(0, 1.28 - o, -0.175), strap_d)           # back plate
	for s in [-1, 1]:
		p(torso, B(0.006, 0.08, 0.004), Vector3(s * 0.025, 1.27 - o, -0.192), glow)

	# ---- arms: navy sleeves with teal stripes; metal left arm with an energy swirl ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.25, 1.37 - o, 0))
		p(sh, S(0.095), Vector3(s * -0.005, -0.01, 0), cream, Vector3(1.1, 0.95, 1.0))
		p(sh, C(0.076, 0.32), Vector3(0, -0.15, 0), navy)
		p(sh, B(0.006, 0.24, 0.006), Vector3(s * 0.07, -0.16, 0.02), glow)             # sleeve stripe
		p(sh, B(0.05, 0.05, 0.01), Vector3(s * 0.05, -0.07, 0.06), strap_d)              # sleeve patch
		p(sh, S(0.07), Vector3(0, -0.3, 0), navy)
		var el := node(sh, Vector3(0, -0.3, 0))
		if s < 0:   # metal arm: plated forearm, glowing orbs, metal fist, swirl of energy
			p(el, S(0.072), Vector3(0, 0.0, 0), metal)
			p(el, Y(0.035, 0.035, 0.02), Vector3(-0.03, 0.0, 0.06), glow, Vector3.ONE, Vector3(90, 0, 0))   # elbow orb
			p(el, Y(0.064, 0.056, 0.22), Vector3(0, -0.12, 0), metal)
			p(el, Y(0.066, 0.066, 0.02), Vector3(0, -0.05, 0), metal_d)
			p(el, Y(0.06, 0.06, 0.02), Vector3(0, -0.19, 0), metal_d)
			p(el, B(0.006, 0.12, 0.006), Vector3(0.0, -0.12, 0.062), glow)
			p(el, Y(0.025, 0.025, 0.015), Vector3(0, -0.22, 0.055), glow, Vector3.ONE, Vector3(90, 0, 0))   # wrist orb
			p(el, S(0.052), Vector3(0, -0.27, 0), metal, Vector3(0.85, 1.05, 1.0))   # fist
			for f in 4:
				p(el, B(0.02, 0.03, 0.025), Vector3(-0.03 + f * 0.02, -0.3, 0.035), metal_d)
			p(el, S(0.012), Vector3(0, -0.27, 0.05), glow)
			for k in 3:   # swirling rings of light around the fist
				var tm := TorusMesh.new()
				tm.inner_radius = 0.09 + k * 0.035
				tm.outer_radius = tm.inner_radius + 0.012
				tm.rings = 24
				tm.ring_segments = 4
				p(el, tm, Vector3(0, -0.24 - k * 0.025, 0), swirl if k % 2 == 0 else swirl2, Vector3(1, 0.5, 1), Vector3(12 - k * 10, 0, 8 + k * 6))
		else:       # navy sleeve, ribbed cuff, fingerless glove, gun
			p(el, C(0.068, 0.2), Vector3(0, -0.08, 0), navy)
			p(el, B(0.006, 0.14, 0.006), Vector3(0.068, -0.1, 0.0), glow)
			p(el, Y(0.064, 0.064, 0.05), Vector3(0, -0.19, 0), navy_d)
			p(el, S(0.048), Vector3(0, -0.25, 0), glove, Vector3(0.75, 1.15, 1.0))
			p(el, C(0.028, 0.06), Vector3(0, -0.3, 0.005), skin, Vector3(0.7, 1, 1.2))
			p(el, B(0.05, 0.34, 0.07), Vector3(-0.02, -0.4, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.08), Vector3(-0.02, -0.33, 0.08), gunm)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.62, 0.03), gunm)
			p(el, B(0.052, 0.03, 0.072), Vector3(-0.02, -0.48, 0.03), glow)
		arms.append([sh, el])

	# ---- head: calm serious look, small scar, earpiece with a mic ----
	var head := node(torso, Vector3(0, 1.675 - o, 0.005))
	p(head, S(0.133), Vector3(0, -0.002, 0), skin, Vector3(0.95, 1.14, 1.0))
	p(head, S(0.12), Vector3(0, -0.055, 0.012), skin, Vector3(0.95, 0.9, 1.0))   # jaw
	var ez := 0.12
	for s in [-1, 1]:
		p(head, S(0.028), Vector3(s * 0.128, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))   # ears
		var eye := node(head, Vector3(s * 0.045, 0.012, ez))
		p(eye, S(0.021), Vector3.ZERO, white, Vector3(1.2, 0.6, 0.45))
		p(eye, S(0.013), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.006), Vector3(0, -0.001, 0.013), black, Vector3(1, 1, 0.4))
		p(head, C(0.01, 0.064), Vector3(s * 0.048, 0.04, ez + 0.006), hairc, Vector3.ONE, Vector3(0, 0, s * 96))   # straight brows
	p(head, S(0.022), Vector3(0, -0.026, ez + 0.012), skin_dark, Vector3(0.85, 1.15, 1.0))   # nose
	p(head, C(0.006, 0.04), Vector3(0, -0.072, ez + 0.006), lip, Vector3.ONE, Vector3(0, 0, 90))   # straight mouth
	p(head, B(0.003, 0.03, 0.003), Vector3(-0.07, -0.02, ez - 0.01), skin_dark, Vector3.ONE, Vector3(0, 0, 20))   # scar on the cheek
	# earpiece and a little mic on the right
	p(head, B(0.022, 0.04, 0.032), Vector3(0.138, -0.01, 0.0), black)
	p(head, S(0.008), Vector3(0.14, -0.01, 0.018), glow)
	_cable(head, Vector3(0.138, -0.03, 0.01), Vector3(0.1, -0.07, 0.09), 0.005, black)
	p(head, S(0.01), Vector3(0.1, -0.07, 0.09), black)
	# hair: messy black, longer pieces over the forehead and the ears, a little long at the back
	p(head, S(0.14), Vector3(0, 0.03, -0.02), hairc, Vector3(1.0, 0.95, 1.02))
	p(head, S(0.13), Vector3(0, 0.08, -0.004), hair_l, Vector3(1.04, 0.78, 1.06))
	var locks := [
		[Vector3(-0.05, 0.1, 0.1), Vector3(-0.25, -0.8, 0.55), 0.085, 0.032],   # bangs over the forehead
		[Vector3(-0.01, 0.11, 0.11), Vector3(0.05, -0.85, 0.5), 0.09, 0.03],
		[Vector3(0.035, 0.105, 0.105), Vector3(0.3, -0.8, 0.5), 0.08, 0.03],
		[Vector3(0.07, 0.09, 0.09), Vector3(0.55, -0.75, 0.35), 0.07, 0.028],
		[Vector3(-0.09, 0.07, 0.07), Vector3(-0.6, -0.75, 0.3), 0.08, 0.03],
		[Vector3(-0.12, 0.04, 0.02), Vector3(-0.35, -0.95, 0.0), 0.08, 0.03],   # over the ears
		[Vector3(0.12, 0.04, 0.02), Vector3(0.35, -0.95, 0.0), 0.08, 0.03],
		[Vector3(-0.04, 0.145, 0.04), Vector3(-0.45, 0.12, 0.85), 0.08, 0.045],    # messy top
		[Vector3(0.04, 0.15, 0.03), Vector3(0.5, 0.12, 0.8), 0.075, 0.045],
		[Vector3(0.0, 0.15, -0.03), Vector3(0.05, 0.15, -0.95), 0.075, 0.045],
		[Vector3(-0.08, 0.12, -0.04), Vector3(-0.9, 0.0, -0.3), 0.07, 0.04],
		[Vector3(0.085, 0.12, -0.04), Vector3(0.9, 0.0, -0.3), 0.07, 0.04],
		[Vector3(0.0, 0.06, -0.13), Vector3(0.0, -0.85, -0.45), 0.09, 0.04],    # longer at the back
		[Vector3(-0.07, 0.06, -0.11), Vector3(-0.4, -0.85, -0.3), 0.085, 0.036],
		[Vector3(0.07, 0.06, -0.11), Vector3(0.4, -0.85, -0.3), 0.085, 0.036],
	]
	for i in locks.size():
		_lock(head, locks[i][0], locks[i][1], locks[i][2] * 1.2, locks[i][3] * 1.15, hairc if i % 3 else hair_l)
