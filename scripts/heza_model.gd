extends "res://scripts/annie_model.gd"
## HEZA, toxicologist defender (from the person's concept sheet): messy black hair in a high bun
## with green streaks, a long braid over her left shoulder, green goggles on her forehead, a gas
## mask hanging at her neck with glowing filters, a black cropped jacket with a hood and olive
## rolled sleeves, brown belts with green vials and a tool apron, two glowing green tanks on her
## back with brass caps and hoses, brass gauntlets, black cargo pants, knee pads and boots.


func _init() -> void:
	super()
	name = "Heza"


func _build() -> void:
	var skin_c := Color(0.86, 0.68, 0.55)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.12), 0.6)
	var hairc := _mat(Color(0.06, 0.07, 0.06), 0.5)
	var hair_l := _mat(Color(0.11, 0.13, 0.11), 0.5)
	var hair_b := _mat(Color(0.25, 0.6, 0.12), 0.45)      # green streaks
	var hair_b2 := _mat(Color(0.08, 0.09, 0.08), 0.5)
	var suit := _mat(Color(0.08, 0.08, 0.08), 0.65)
	var suit_l := _mat(Color(0.28, 0.3, 0.2), 0.7)        # olive sleeves / panels
	var pants := _mat(Color(0.09, 0.09, 0.1), 0.85)
	var pants_d := _mat(Color(0.06, 0.06, 0.07), 0.85)
	var belt := _mat(Color(0.3, 0.2, 0.11), 0.6)
	var metal := _mat(Color(0.2, 0.22, 0.26), 0.3, 0.8)
	var metal_l := _mat(Color(0.38, 0.4, 0.45), 0.3, 0.8)
	var gold := _mat(Color(0.72, 0.55, 0.25), 0.3, 0.7)
	var pad := _mat(Color(0.16, 0.17, 0.2), 0.45, 0.4)
	var shoe := _mat(Color(0.12, 0.12, 0.11), 0.6)
	var shoe_w := _mat(Color(0.2, 0.2, 0.18), 0.7)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.2, 0.65, 0.1)
	glow.emission_enabled = true
	glow.emission = Color(0.3, 0.9, 0.1)
	glow.emission_energy_multiplier = 0.5
	var yel := StandardMaterial3D.new()
	yel.albedo_color = Color(0.2, 0.2, 0.18)
	yel.emission_enabled = true
	yel.emission = Color(0.0, 0.0, 0.0)
	yel.emission_energy_multiplier = 0.6
	var iris := _mat(Color(0.75, 0.6, 0.2), 0.3)
	var ink := _mat(Color(0.02, 0.02, 0.03), 0.3)
	var eyew := _mat(Color(0.98, 0.98, 0.98), 0.3)
	var lip := _mat(Color(0.8, 0.5, 0.48), 0.5)
	var gunm := _mat(Color(0.12, 0.12, 0.14), 0.45, 0.4)
	const HIP := 0.9
	const KNEE := 0.5

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.165), Vector3(0, -0.02, 0), pants, Vector3(1.08, 0.62, 0.82))
	# two belts: one straight, one slanted down to the right hip with glowing cells
	p(hips, Y(0.172, 0.172, 0.04), Vector3(0, 0.95 - HIP, 0), belt, Vector3(1.05, 1, 0.84))
	p(hips, B(0.06, 0.04, 0.02), Vector3(0, 0.95 - HIP, 0.147), metal_l)
	p(hips, Y(0.176, 0.176, 0.035), Vector3(0, 0.89 - HIP, 0), belt, Vector3(1.06, 1, 0.86), Vector3(0, 0, -8))
	p(hips, B(0.05, 0.035, 0.02), Vector3(0.05, 0.885 - HIP, 0.15), metal_l)
	# brown tool apron hanging at the front
	p(hips, B(0.24, 0.2, 0.02), Vector3(0, 0.8 - HIP, 0.15), belt, Vector3.ONE, Vector3(6, 0, 0))
	p(hips, B(0.08, 0.06, 0.03), Vector3(-0.07, 0.86 - HIP, 0.165), belt)
	for s in [-1, 1]:   # pouches and green vials on both hips
		p(hips, B(0.07, 0.09, 0.06), Vector3(s * 0.175, 0.86 - HIP, 0.02), belt)
		for k in 2:
			var cp := Vector3(s * 0.19, 0.85 - HIP, 0.08 + k * 0.04 - 0.02)
			p(hips, Y(0.018, 0.018, 0.08), cp, glow)
			p(hips, Y(0.02, 0.02, 0.012), cp + Vector3(0, 0.045, 0), gold)
	p(hips, S(0.035), Vector3(-0.06, 0.82 - HIP, 0.17), glow)   # round flask

	# ---- legs: black cargo joggers with teal + yellow lines, knee pads, sneakers ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, 0, 0))
		p(hip, C(0.1, 0.44), Vector3(0, 0.7 - HIP, 0), pants, Vector3(1.05, 1, 1.05))
		p(hip, B(0.05, 0.15, 0.1), Vector3(s * 0.105, 0.64 - HIP, 0.01), pants_d)          # cargo pocket
		p(hip, B(0.052, 0.03, 0.102), Vector3(s * 0.106, 0.71 - HIP, 0.01), pants)
		p(hip, B(0.03, 0.025, 0.11), Vector3(0, 0.78 - HIP, 0), belt, Vector3(3.6, 1, 1.0))    # thigh strap
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.084), Vector3(0, 0, 0.005), pants)
		p(knee, B(0.11, 0.13, 0.045), Vector3(0, 0.0, 0.07), pad, Vector3.ONE, Vector3(-6, 0, 0))   # knee pad
		p(knee, C(0.082, 0.3), Vector3(0, 0.33 - KNEE, 0), pants, Vector3(1.08, 1, 1.08))   # baggy jogger
		p(knee, Y(0.066, 0.07, 0.06), Vector3(0, 0.16 - KNEE, 0), pants_d)                 # ribbed cuff
		# navy high-tops, white side panel, glowing sole
		p(knee, Y(0.066, 0.07, 0.11), Vector3(0, 0.08 - KNEE, 0.005), shoe)
		p(knee, S(0.068), Vector3(0, 0.05 - KNEE, 0.09), shoe, Vector3(0.95, 0.6, 1.2))
		p(knee, B(0.006, 0.04, 0.12), Vector3(s * 0.066, 0.06 - KNEE, 0.05), shoe_w, Vector3.ONE, Vector3(-15, 0, 0))
		p(knee, B(0.13, 0.03, 0.27), Vector3(0, 0.017 - KNEE, 0.04), shoe_w)
		p(knee, B(0.135, 0.012, 0.275), Vector3(0, 0.004 - KNEE, 0.04), shoe)
		p(knee, Y(0.074, 0.074, 0.05), Vector3(0, 0.2 - KNEE, 0), shoe)                    # boot top
		p(knee, B(0.12, 0.015, 0.04), Vector3(0, 0.12 - KNEE, 0.06), shoe_w)                 # strap
		legs.append([hip, knee])

	# ---- upper body: black high-neck suit, teal lines, yellow accents, mesh back ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, Y(0.13, 0.15, 0.12), Vector3(0, 1.0 - o, 0), suit, Vector3(1, 1, 0.78))
	p(torso, S(0.165), Vector3(0, 1.2 - o, 0), suit, Vector3(1.0, 0.95, 0.72))
	p(torso, S(0.17), Vector3(0, 1.3 - o, -0.005), suit, Vector3(1.22, 0.62, 0.7))   # upper chest up to the shoulders
	p(torso, C(0.06, 0.42), Vector3(0, 1.365 - o, -0.005), suit, Vector3(1, 1, 1.45), Vector3(0, 0, 90))   # shoulder line
	for s in [-1, 1]:
		p(torso, S(0.058), Vector3(s * 0.062, 1.23 - o, 0.075), suit, Vector3(1.0, 0.9, 0.7))     # chest
		p(torso, B(0.09, 0.2, 0.03), Vector3(s * 0.09, 1.27 - o, 0.115), suit, Vector3.ONE, Vector3(0, 0, s * -6))   # cropped jacket front
		p(torso, B(0.006, 0.2, 0.006), Vector3(s * 0.04, 1.27 - o, 0.132), metal_l)             # zip
		p(torso, B(0.05, 0.008, 0.005), Vector3(s * 0.09, 1.31 - o, 0.112), yel, Vector3.ONE, Vector3(0, 0, s * 25))   # yellow accents
		p(torso, B(0.06, 0.2, 0.08), Vector3(s * 0.14, 1.22 - o, -0.01), suit_l)                # side panels
		p(torso, B(0.005, 0.28, 0.005), Vector3(s * 0.075, 1.2 - o, -0.118), yel, Vector3.ONE, Vector3(0, 0, s * 10))
	p(torso, B(0.2, 0.24, 0.02), Vector3(0, 1.22 - o, -0.11), suit_l)                          # mesh back
	# two glowing green tanks on her back, brass caps and hoses
	for s in [-1, 1]:
		var tp := Vector3(s * 0.075, 1.23 - o, -0.19)
		p(torso, Y(0.05, 0.05, 0.3), tp, glow)
		p(torso, Y(0.054, 0.054, 0.03), tp + Vector3(0, 0.16, 0), gold)
		p(torso, Y(0.054, 0.054, 0.03), tp + Vector3(0, -0.16, 0), gold)
		p(torso, Y(0.053, 0.053, 0.02), tp, gold)
		p(torso, Y(0.015, 0.015, 0.05), tp + Vector3(0, 0.2, 0), gold)
		_strand(torso, tp + Vector3(0, 0.22, 0), Vector3(s * 0.2, 1.28 - o, -0.05), 0.012, metal)
	p(torso, B(0.06, 0.06, 0.02), Vector3(0, 1.23 - o, -0.15), gold, Vector3.ONE, Vector3(0, 0, 45))
	# hood bunched behind the neck
	p(torso, S(0.1), Vector3(0, 1.45 - o, -0.08), suit, Vector3(1.3, 0.7, 0.8))
	for s in [-1, 1]:   # chest harness
		p(torso, B(0.035, 0.3, 0.012), Vector3(s * 0.085, 1.24 - o, 0.118), belt, Vector3.ONE, Vector3(0, 0, s * -8))
		p(torso, B(0.035, 0.32, 0.012), Vector3(s * 0.08, 1.22 - o, -0.128), belt, Vector3.ONE, Vector3(0, 0, s * 18))
	p(torso, B(0.26, 0.035, 0.014), Vector3(0, 1.13 - o, 0.112), belt)
	p(torso, B(0.04, 0.03, 0.02), Vector3(0, 1.13 - o, 0.12), metal_l)
	p(torso, Y(0.052, 0.07, 0.11), Vector3(0, 1.45 - o, 0), suit)                               # high neck, snug
	p(torso, Y(0.046, 0.05, 0.06), Vector3(0, 1.52 - o, 0.0), skin)                             # neck
	# gas mask hanging at her neck, with two glowing filters
	p(torso, S(0.036), Vector3(0, 1.46 - o, 0.09), metal, Vector3(1.2, 0.85, 0.75))
	for s in [-1, 1]:
		p(torso, Y(0.028, 0.028, 0.03), Vector3(s * 0.055, 1.46 - o, 0.095), metal_l, Vector3.ONE, Vector3(90, 0, s * 30))
		p(torso, Y(0.02, 0.02, 0.034), Vector3(s * 0.055, 1.46 - o, 0.098), glow, Vector3.ONE, Vector3(90, 0, s * 30))

	# ---- arms: black sleeves with teal lines; metal left arm with a gold elbow joint ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.195, 1.36 - o, 0))
		p(sh, S(0.068), Vector3(0, 0, 0), suit, Vector3(1.05, 0.9, 1.0))
		p(sh, C(0.058, 0.3), Vector3(0, -0.14, 0), suit)
		p(sh, Y(0.064, 0.064, 0.07), Vector3(0, -0.22, 0), suit_l)                          # rolled olive sleeve
		var el := node(sh, Vector3(0, -0.28, 0))
		if s < 0:   # glove, and purple energy swirling around the open hand
			p(el, C(0.054, 0.18), Vector3(0, -0.08, 0), suit)
			p(el, Y(0.058, 0.052, 0.13), Vector3(0, -0.1, 0), gold)                              # brass gauntlet
			p(el, Y(0.02, 0.02, 0.06), Vector3(-0.055, -0.1, 0.0), glow, Vector3.ONE, Vector3(0, 0, 0))
			p(el, S(0.045), Vector3(0, -0.25, 0), suit, Vector3(0.75, 1.15, 1.0))
			p(el, C(0.022, 0.06), Vector3(0, -0.31, 0.005), skin, Vector3(0.7, 1, 1.2))
			var sw := StandardMaterial3D.new()
			sw.albedo_color = Color(0.45, 1.0, 0.3, 0.55)
			sw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			sw.cull_mode = BaseMaterial3D.CULL_DISABLED
			for k in 3:
				var tm := TorusMesh.new()
				tm.inner_radius = 0.08 + k * 0.03
				tm.outer_radius = tm.inner_radius + 0.01
				tm.rings = 24
				tm.ring_segments = 4
				p(el, tm, Vector3(0, -0.27 - k * 0.02, 0), sw, Vector3(1, 0.5, 1), Vector3(20 - k * 15, 0, 10 + k * 20))
			p(el, S(0.03), Vector3(0, -0.29, 0.02), glow)
		else:
			p(el, C(0.054, 0.18), Vector3(0, -0.08, 0), suit)
			p(el, Y(0.058, 0.052, 0.13), Vector3(0, -0.1, 0), gold)                              # brass gauntlet with a gauge
			p(el, Y(0.025, 0.025, 0.01), Vector3(0.06, -0.08, 0.0), metal_l, Vector3.ONE, Vector3(0, 0, 90))
			p(el, S(0.045), Vector3(0, -0.25, 0), suit, Vector3(0.75, 1.15, 1.0))             # glove
			p(el, C(0.022, 0.06), Vector3(0, -0.31, 0.005), skin, Vector3(0.7, 1, 1.2))
			p(el, B(0.045, 0.32, 0.065), Vector3(-0.02, -0.38, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.075), Vector3(-0.02, -0.31, 0.075), gunm)
			p(el, Y(0.011, 0.011, 0.11), Vector3(-0.02, -0.58, 0.03), gunm)
			p(el, Y(0.022, 0.022, 0.14), Vector3(-0.02, -0.42, 0.08), glow)                      # green tube on the gun
			p(el, Y(0.025, 0.025, 0.015), Vector3(-0.02, -0.35, 0.08), gold)
			p(el, Y(0.025, 0.025, 0.015), Vector3(-0.02, -0.49, 0.08), gold)
		arms.append([sh, el])

	# ---- head: big blue eyes, small smile; headphones; black bob with blue ends ----
	var head := node(torso, Vector3(0, 1.64 - o, 0.005))
	p(head, S(0.125), Vector3(0, -0.005, 0), skin, Vector3(0.9, 1.12, 0.98))
	var ez := 0.112
	for s in [-1, 1]:
		var eye := node(head, Vector3(s * 0.043, 0.008, ez))
		p(eye, S(0.024), Vector3.ZERO, eyew, Vector3(1.2, 0.75, 0.45))
		p(eye, S(0.016), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1.1, 0.4))
		p(eye, S(0.0072), Vector3(0, -0.001, 0.0135), ink, Vector3(1, 1, 0.4))
		p(eye, S(0.004), Vector3(s * -0.005, 0.006, 0.016), eyew)
		p(eye, B(0.052, 0.008, 0.012), Vector3(s * 0.003, 0.016, 0.006), ink, Vector3.ONE, Vector3(0, 0, s * -10))   # lashes
		p(head, C(0.005, 0.045), Vector3(s * 0.045, 0.045, ez + 0.002), hairc, Vector3.ONE, Vector3(0, 0, s * 80))
	p(head, S(0.012), Vector3(0, -0.03, ez + 0.006), skin_dark, Vector3(0.8, 1.1, 1.0))      # small nose
	p(head, C(0.005, 0.03), Vector3(0, -0.068, ez - 0.002), lip, Vector3.ONE, Vector3(-6, 0, 90))   # small smile
	# hair cap
	p(head, S(0.134), Vector3(0, 0.03, -0.015), hairc, Vector3(1.0, 0.96, 1.04))
	p(head, S(0.12), Vector3(0, 0.08, 0.0), hair_l, Vector3(1.05, 0.7, 1.08))
	# messy high bun on top, with loose bits sticking out
	p(head, S(0.065), Vector3(0, 0.16, -0.04), hairc, Vector3(1.1, 0.9, 1.0))
	p(head, S(0.045), Vector3(0.03, 0.2, -0.03), hair_l)
	p(head, S(0.04), Vector3(-0.035, 0.19, -0.06), hairc)
	for k in 5:
		var an := k * TAU / 5.0
		_strand(head, Vector3(0, 0.18, -0.04), Vector3(cos(an) * 0.08, 0.2 + 0.03 * (k % 2), -0.04 + sin(an) * 0.07), 0.01, hair_b if k == 2 else hairc)
	# loose shoulder-length strands round the back and sides
	for i in 18:
		var ang := -PI * 0.1 + i * (PI * 1.2) / 17.0
		var dx := cos(ang)
		var dz := sin(ang)
		var top := Vector3(dx * 0.115, 0.04, -dz * 0.12 - 0.01)
		var end := Vector3(dx * 0.14 + sin(i * 2.3) * 0.015, -0.12 - 0.02 * (i % 3), -dz * 0.14 - 0.01)
		_strand(head, top, end, 0.028, (hair_b if i == 4 or i == 11 else (hairc if i % 2 else hair_l)))
	# messy bangs and face-framing locks, a green streak on the right
	_strand(head, Vector3(0.05, 0.12, 0.09), Vector3(0.0, 0.06, 0.12), 0.017, hairc)
	_strand(head, Vector3(-0.04, 0.12, 0.09), Vector3(-0.07, 0.05, 0.11), 0.017, hair_l)
	_strand(head, Vector3(0.1, 0.07, 0.08), Vector3(0.11, -0.08, 0.08), 0.016, hair_b)
	_strand(head, Vector3(0.11, -0.08, 0.08), Vector3(0.1, -0.15, 0.06), 0.013, hair_b)
	_strand(head, Vector3(-0.1, 0.07, 0.08), Vector3(-0.11, -0.06, 0.08), 0.016, hairc)
	# long braid from the left side over her shoulder, down the front, with a green tie
	var bp := Vector3(-0.1, -0.05, 0.05)
	for k in 9:
		var q := Vector3(-0.12 - 0.012 * k, -0.08 - k * 0.045, 0.07 + 0.006 * k)
		p(head, S(0.026 - k * 0.0012), q, hairc if k % 2 else hair_l, Vector3(1, 1.2, 1))
		bp = q
	p(head, Y(0.016, 0.016, 0.02), bp + Vector3(0, -0.03, 0), glow)
	_strand(head, bp + Vector3(0, -0.04, 0), bp + Vector3(0.0, -0.09, 0.01), 0.012, hair_b)
	# green goggles pushed up on her forehead
	for s in [-1, 1]:   # goggle strap going back over the hair
		_strand(head, Vector3(s * 0.08, 0.1, 0.11), Vector3(s * 0.13, 0.07, 0.0), 0.01, metal)
	for s in [-1, 1]:
		p(head, Y(0.034, 0.034, 0.03), Vector3(s * 0.045, 0.1, 0.12), metal, Vector3.ONE, Vector3(80, 0, 0))
		p(head, Y(0.028, 0.028, 0.034), Vector3(s * 0.045, 0.1, 0.122), glow, Vector3.ONE, Vector3(80, 0, 0))
