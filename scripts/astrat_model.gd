extends "res://scripts/annie_model.gd"
## ASTRAT, kitsune recon tracker (from the person's concept sheet): dark red hair in a high ponytail
## with side bangs, fox ears (white inside, red tips), a headset with a mic, a long white coat with
## a high collar, gold trim and red lining, a red and black sash, olive harness with pouches, red
## shoulder plates with gold, orange bead charms with tassels, black gloves with gold, black pants,
## knee pads, black and red boots, and a big white fox tail with a red tip.


func _init() -> void:
	super()
	name = "Astrat"


func _build() -> void:
	var skin_c := Color(0.92, 0.76, 0.66)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.12), 0.6)
	var hairc := _mat(Color(0.3, 0.06, 0.05), 0.55)
	var hair_l := _mat(Color(0.4, 0.1, 0.07), 0.55)
	var hair_d := _mat(Color(0.2, 0.04, 0.03), 0.55)
	var white := _mat(Color(0.93, 0.92, 0.88), 0.7)
	var white_d := _mat(Color(0.82, 0.8, 0.76), 0.7)
	var red := _mat(Color(0.62, 0.1, 0.08), 0.6)
	var red_d := _mat(Color(0.4, 0.06, 0.05), 0.6)
	var black := _mat(Color(0.08, 0.08, 0.09), 0.6)
	var olive := _mat(Color(0.3, 0.3, 0.2), 0.7)
	var olive_d := _mat(Color(0.22, 0.22, 0.15), 0.7)
	var gold := _mat(Color(0.78, 0.6, 0.28), 0.3, 0.7)
	var pad := _mat(Color(0.18, 0.18, 0.2), 0.45, 0.4)
	var fur := _mat(Color(0.97, 0.95, 0.92), 0.9)
	var fur_r := _mat(Color(0.85, 0.25, 0.12), 0.85)
	var bead := StandardMaterial3D.new()
	bead.albedo_color = Color(0.95, 0.45, 0.1)
	bead.emission_enabled = true
	bead.emission = Color(1.0, 0.45, 0.1)
	bead.emission_energy_multiplier = 0.4
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.75, 0.3, 0.75)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.7, 0.2)
	glow.emission_energy_multiplier = 1.2
	var iris := _mat(Color(0.75, 0.45, 0.15), 0.3)
	var ink := _mat(Color(0.02, 0.02, 0.03), 0.3)
	var eyew := _mat(Color(0.98, 0.98, 0.98), 0.3)
	var lip := _mat(Color(0.72, 0.32, 0.3), 0.5)
	var gunm := _mat(Color(0.12, 0.12, 0.14), 0.45, 0.4)
	const HIP := 0.9
	const KNEE := 0.5

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.165), Vector3(0, -0.02, 0), black, Vector3(1.08, 0.62, 0.82))
	# wide red sash with a black band and gold rope, olive belt with pouches
	p(hips, Y(0.178, 0.178, 0.1), Vector3(0, 0.97 - HIP, 0), red, Vector3(1.05, 1, 0.84))
	p(hips, Y(0.181, 0.181, 0.03), Vector3(0, 0.97 - HIP, 0), black, Vector3(1.05, 1, 0.84))
	p(hips, Y(0.183, 0.183, 0.01), Vector3(0, 0.95 - HIP, 0), gold, Vector3(1.05, 1, 0.84))
	p(hips, Y(0.18, 0.18, 0.035), Vector3(0, 0.9 - HIP, 0), olive, Vector3(1.07, 1, 0.87))
	p(hips, B(0.05, 0.04, 0.02), Vector3(0, 0.9 - HIP, 0.155), gold)
	for s in [-1, 1]:
		p(hips, B(0.08, 0.09, 0.06), Vector3(s * 0.15, 0.86 - HIP, 0.09), olive_d)          # pouches
		p(hips, B(0.082, 0.025, 0.062), Vector3(s * 0.15, 0.9 - HIP, 0.09), olive)
		p(hips, B(0.07, 0.08, 0.06), Vector3(s * 0.16, 0.86 - HIP, -0.09), olive_d)
	# orange bead charms with gold tassels on her right hip
	for k in 3:
		p(hips, S(0.03 - k * 0.003), Vector3(0.19, 0.82 - HIP - k * 0.065, 0.06), bead)
	p(hips, C(0.012, 0.07), Vector3(0.19, 0.6 - HIP, 0.06), gold)
	_strand(hips, Vector3(0.05, 0.92 - HIP, 0.15), Vector3(0.04, 0.78 - HIP, 0.16), 0.01, gold)
	p(hips, C(0.012, 0.06), Vector3(0.04, 0.74 - HIP, 0.16), gold)
	# long white coat skirt, open at the front showing the red lining, gold trim at the hem
	var skirt := CylinderMesh.new()
	skirt.top_radius = 0.18
	skirt.bottom_radius = 0.27
	skirt.height = 0.64
	skirt.radial_segments = 20
	skirt.cap_top = false
	skirt.cap_bottom = false
	var white2 := white.duplicate()
	white2.cull_mode = BaseMaterial3D.CULL_DISABLED
	p(hips, skirt, Vector3(0, 0.58 - HIP, -0.01), white2, Vector3(1, 1, 0.82))
	var hem := CylinderMesh.new()
	hem.top_radius = 0.272
	hem.bottom_radius = 0.275
	hem.height = 0.035
	hem.radial_segments = 20
	hem.cap_top = false
	hem.cap_bottom = false
	var gold2 := gold.duplicate()
	gold2.cull_mode = BaseMaterial3D.CULL_DISABLED
	p(hips, hem, Vector3(0, 0.275 - HIP, -0.01), gold2, Vector3(1, 1, 0.82))
	for sd in [-1, 1]:   # the open front edges: red lining with gold trim
		p(hips, B(0.035, 0.64, 0.012), Vector3(sd * 0.075, 0.58 - HIP, 0.175), red, Vector3.ONE, Vector3(-8, 0, sd * 7))
		p(hips, B(0.008, 0.64, 0.014), Vector3(sd * 0.095, 0.58 - HIP, 0.178), gold, Vector3.ONE, Vector3(-8, 0, sd * 7))
	p(hips, B(0.1, 0.1, 0.01), Vector3(0, 0.36 - HIP, -0.215), red, Vector3.ONE, Vector3(10, 0, 45))
	# big fluffy fox tail, white with a red tip, curling out to her side
	var tail := node(hips, Vector3(0, 0.9 - HIP, -0.15))
	var tp := [Vector3(0, 0, 0), Vector3(0.05, -0.12, -0.12), Vector3(0.14, -0.24, -0.2), Vector3(0.28, -0.32, -0.22),
		Vector3(0.42, -0.34, -0.18), Vector3(0.55, -0.3, -0.12), Vector3(0.64, -0.22, -0.06)]
	var tr := [0.05, 0.075, 0.095, 0.105, 0.1, 0.085, 0.065]
	for k in tp.size():
		p(tail, S(tr[k]), tp[k], fur if k < 5 else fur_r, Vector3(1.15, 1, 1))
	p(tail, S(0.05), Vector3(0.71, -0.15, -0.02), fur_r)

	# ---- legs: black pants, grey knee pads, black boots with red bands ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, 0, 0))
		p(hip, C(0.095, 0.44), Vector3(0, 0.7 - HIP, 0), black)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.08), Vector3(0, 0, 0.005), black)
		p(knee, B(0.11, 0.14, 0.045), Vector3(0, 0.0, 0.07), pad, Vector3.ONE, Vector3(-6, 0, 0))
		p(knee, B(0.06, 0.07, 0.05), Vector3(0, 0.0, 0.085), pad.duplicate(), Vector3.ONE, Vector3(-6, 0, 0))
		p(knee, C(0.075, 0.3), Vector3(0, 0.33 - KNEE, 0), black)
		p(knee, Y(0.074, 0.07, 0.26), Vector3(0, 0.15 - KNEE, 0), black)                     # tall boot
		p(knee, Y(0.077, 0.077, 0.03), Vector3(0, 0.27 - KNEE, 0), red_d)
		p(knee, B(0.12, 0.025, 0.04), Vector3(0, 0.13 - KNEE, 0.065), red)
		p(knee, S(0.07), Vector3(0, 0.05 - KNEE, 0.09), black, Vector3(0.95, 0.6, 1.2))
		p(knee, B(0.13, 0.03, 0.27), Vector3(0, 0.017 - KNEE, 0.04), red_d)                    # red sole
		p(knee, B(0.135, 0.012, 0.275), Vector3(0, 0.004 - KNEE, 0.04), black)
		legs.append([hip, knee])

	# ---- upper body: white wrap coat with red and gold collar, olive harness ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, Y(0.13, 0.15, 0.12), Vector3(0, 1.0 - o, 0), white, Vector3(1, 1, 0.78))
	p(torso, S(0.165), Vector3(0, 1.2 - o, 0), white, Vector3(1.0, 0.95, 0.72))
	p(torso, S(0.17), Vector3(0, 1.3 - o, -0.005), white, Vector3(1.22, 0.62, 0.7))
	p(torso, C(0.06, 0.42), Vector3(0, 1.365 - o, -0.005), white, Vector3(1, 1, 1.45), Vector3(0, 0, 90))
	for s in [-1, 1]:
		p(torso, S(0.058), Vector3(s * 0.062, 1.23 - o, 0.075), white, Vector3(1.0, 0.9, 0.7))
	# crossed kimono front: red then gold edges in a V, black under-layer at the neck
	p(torso, B(0.06, 0.18, 0.02), Vector3(0, 1.32 - o, 0.1), black)
	for s in [-1, 1]:
		p(torso, B(0.03, 0.26, 0.012), Vector3(s * 0.045, 1.3 - o, 0.122), red, Vector3.ONE, Vector3(0, 0, s * -18))
		p(torso, B(0.008, 0.26, 0.014), Vector3(s * 0.03, 1.3 - o, 0.125), gold, Vector3.ONE, Vector3(0, 0, s * -18))
	# olive harness, chest strap, pouches on the shoulder straps
	for s in [-1, 1]:
		p(torso, B(0.04, 0.32, 0.014), Vector3(s * 0.1, 1.24 - o, 0.12), olive, Vector3.ONE, Vector3(0, 0, s * -4))
		p(torso, B(0.04, 0.34, 0.014), Vector3(s * 0.09, 1.22 - o, -0.125), olive, Vector3.ONE, Vector3(0, 0, s * 16))
		p(torso, B(0.06, 0.07, 0.035), Vector3(s * 0.11, 1.34 - o, 0.13), olive_d)
	p(torso, B(0.26, 0.035, 0.014), Vector3(0, 1.16 - o, 0.118), olive)
	p(torso, B(0.04, 0.03, 0.02), Vector3(0, 1.16 - o, 0.126), gold)
	p(torso, B(0.12, 0.1, 0.01), Vector3(0, 1.26 - o, -0.125), gold, Vector3.ONE, Vector3(0, 0, 45))   # gold fox emblem
	# tall stiff collar: white outside, red inside, gold rim
	p(torso, Y(0.07, 0.085, 0.13), Vector3(0, 1.46 - o, -0.005), white)
	p(torso, Y(0.072, 0.072, 0.012), Vector3(0, 1.525 - o, -0.005), gold)
	p(torso, Y(0.066, 0.066, 0.12), Vector3(0, 1.465 - o, -0.003), red_d)
	p(torso, Y(0.046, 0.05, 0.06), Vector3(0, 1.52 - o, 0.0), skin)

	# ---- arms: wide white sleeves with gold trim, red shoulder plates, black gloves ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.195, 1.36 - o, 0))
		p(sh, S(0.068), Vector3(0, 0, 0), white, Vector3(1.05, 0.9, 1.0))
		p(sh, S(0.085), Vector3(s * 0.02, 0.02, 0), red, Vector3(1.05, 0.55, 1.1))              # shoulder plate
		p(sh, S(0.087), Vector3(s * 0.02, 0.015, 0), gold, Vector3(1.06, 0.2, 1.11))
		p(sh, B(0.05, 0.05, 0.01), Vector3(s * 0.08, -0.03, 0), gold, Vector3.ONE, Vector3(0, s * 90, 45))
		p(sh, C(0.06, 0.3), Vector3(0, -0.14, 0), white)
		p(sh, Y(0.035, 0.035, 0.04), Vector3(0, -0.18, 0), olive, Vector3(1.9, 1, 1.9))         # arm strap
		var el := node(sh, Vector3(0, -0.28, 0))
		p(el, Y(0.065, 0.09, 0.18), Vector3(0, -0.06, 0), white)                                # wide sleeve
		p(el, Y(0.092, 0.092, 0.02), Vector3(0, -0.15, 0), gold)
		p(el, Y(0.088, 0.088, 0.015), Vector3(0, -0.135, 0), red)
		p(el, C(0.048, 0.18), Vector3(0, -0.12, 0), black)
		p(el, Y(0.052, 0.05, 0.05), Vector3(0, -0.19, 0), gold)                                 # gold cuff
		p(el, S(0.045), Vector3(0, -0.25, 0), black, Vector3(0.75, 1.15, 1.0))
		p(el, B(0.04, 0.03, 0.03), Vector3(0, -0.24, 0.035), gold)
		p(el, C(0.022, 0.06), Vector3(0, -0.31, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s < 0:   # glowing fox spirit and paper charms over the open hand
			p(el, S(0.05), Vector3(0, -0.36, 0.06), glow, Vector3(1, 0.9, 0.8))
			for e2 in [-1, 1]:
				p(el, B(0.02, 0.04, 0.01), Vector3(e2 * 0.03, -0.31, 0.06), glow, Vector3.ONE, Vector3(0, 0, e2 * -15))
			for k in 4:
				var an := k * TAU / 4.0
				p(el, B(0.03, 0.05, 0.004), Vector3(cos(an) * 0.1, -0.33 + sin(an) * 0.05, 0.04 + sin(an) * 0.05), glow, Vector3.ONE, Vector3(10 * k, 30 * k, 20))
		else:
			p(el, B(0.045, 0.3, 0.06), Vector3(-0.02, -0.38, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.075), Vector3(-0.02, -0.31, 0.075), gunm)
			p(el, Y(0.011, 0.011, 0.1), Vector3(-0.02, -0.57, 0.03), gunm)
			p(el, B(0.012, 0.12, 0.02), Vector3(-0.02, -0.42, 0.065), gold)
		arms.append([sh, el])

	# ---- head: amber eyes, sharp brows; fox ears; headset; dark red high ponytail ----
	var head := node(torso, Vector3(0, 1.64 - o, 0.005))
	p(head, S(0.125), Vector3(0, -0.005, 0), skin, Vector3(0.9, 1.12, 0.98))
	var ez := 0.112
	for s in [-1, 1]:
		var eye := node(head, Vector3(s * 0.043, 0.008, ez))
		p(eye, S(0.024), Vector3.ZERO, eyew, Vector3(1.2, 0.7, 0.45))
		p(eye, S(0.016), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1.1, 0.4))
		p(eye, S(0.0072), Vector3(0, -0.001, 0.0135), ink, Vector3(1, 1, 0.4))
		p(eye, S(0.004), Vector3(s * -0.005, 0.006, 0.016), eyew)
		p(eye, B(0.054, 0.008, 0.012), Vector3(s * 0.004, 0.015, 0.006), ink, Vector3.ONE, Vector3(0, 0, s * -14))
		p(head, C(0.006, 0.05), Vector3(s * 0.045, 0.043, ez + 0.002), hair_d, Vector3.ONE, Vector3(0, 0, s * 72))   # sharp brows
	p(head, S(0.012), Vector3(0, -0.03, ez + 0.006), skin_dark, Vector3(0.8, 1.1, 1.0))
	p(head, C(0.005, 0.03), Vector3(0, -0.068, ez - 0.002), lip, Vector3.ONE, Vector3(0, 0, 90))
	# hair cap
	p(head, S(0.134), Vector3(0, 0.03, -0.015), hairc, Vector3(1.0, 0.96, 1.04))
	p(head, S(0.12), Vector3(0, 0.08, 0.0), hair_l, Vector3(1.05, 0.7, 1.08))
	# side bangs: flat locks swept across the forehead, a long lock down each side of the face
	p(head, S(0.06), Vector3(-0.02, 0.1, 0.085), hair_l, Vector3(1.6, 0.6, 0.6), Vector3(0, 0, 15))
	p(head, S(0.05), Vector3(0.05, 0.1, 0.09), hairc, Vector3(1.3, 0.55, 0.55), Vector3(0, 0, -20))
	_strand(head, Vector3(-0.04, 0.1, 0.1), Vector3(-0.075, 0.035, 0.11), 0.02, hair_l)
	_strand(head, Vector3(0.03, 0.1, 0.105), Vector3(0.0, 0.055, 0.12), 0.016, hairc)
	for s2 in [-1, 1]:
		p(head, S(0.05), Vector3(s2 * 0.1, 0.0, 0.06), hairc, Vector3(0.5, 1.6, 0.8))
		_strand(head, Vector3(s2 * 0.1, -0.06, 0.07), Vector3(s2 * 0.09, -0.15, 0.06), 0.02, hair_l)
	# fox ears: red-brown outside, white fluff inside
	for s in [-1, 1]:
		var ear := node(head, Vector3(s * 0.075, 0.13, -0.01))
		ear.rotation_degrees = Vector3(-8, 0, s * -22)
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.055
		cm.height = 0.13
		cm.radial_segments = 4
		p(ear, cm, Vector3(0, 0.06, 0), hairc, Vector3(1, 1, 0.45))
		p(ear, cm, Vector3(0, 0.05, 0.016), fur, Vector3(0.6, 0.78, 0.2))
		var tipm := CylinderMesh.new()
		tipm.top_radius = 0.0
		tipm.bottom_radius = 0.017
		tipm.height = 0.035
		tipm.radial_segments = 4
		p(ear, tipm, Vector3(0, 0.115, 0), fur_r, Vector3(1, 1, 0.5))
	# headset: band over the head, cups, mic on her right
	_strand(head, Vector3(-0.13, 0.03, 0.0), Vector3(0, 0.15, -0.01), 0.008, black)
	_strand(head, Vector3(0, 0.15, -0.01), Vector3(0.13, 0.03, 0.0), 0.008, black)
	for s in [-1, 1]:
		p(head, Y(0.04, 0.04, 0.03), Vector3(s * 0.128, 0.0, 0.0), olive_d, Vector3.ONE, Vector3(0, 0, 90))
		p(head, Y(0.025, 0.025, 0.033), Vector3(s * 0.13, 0.0, 0.0), black, Vector3.ONE, Vector3(0, 0, 90))
	_strand(head, Vector3(0.13, -0.02, 0.02), Vector3(0.06, -0.07, 0.11), 0.005, black)
	p(head, S(0.01), Vector3(0.055, -0.07, 0.115), black)
	# high ponytail: tied at the back of the crown, a thick wavy tail falling to her shoulder blades
	var pt := Vector3(0, 0.13, -0.11)
	p(head, Y(0.03, 0.03, 0.03), pt, red_d, Vector3.ONE, Vector3(60, 0, 0))
	var chain := [Vector3(0, 0.15, -0.15), Vector3(0.0, 0.11, -0.2), Vector3(0.01, 0.03, -0.22), Vector3(0.0, -0.06, -0.21),
		Vector3(-0.015, -0.15, -0.2), Vector3(0.0, -0.24, -0.19), Vector3(0.015, -0.32, -0.18)]
	var cr := [0.05, 0.058, 0.06, 0.056, 0.05, 0.04, 0.028]
	for k in chain.size():
		p(head, S(cr[k]), chain[k], hairc if k % 2 == 0 else hair_l, Vector3(1.05, 1.5, 0.85))
	for i in 5:   # a few loose locks on the surface so it doesn't look smooth
		var sx := (i - 2) * 0.025
		_strand(head, Vector3(sx, 0.12, -0.2), Vector3(sx * 1.3 + sin(i) * 0.01, -0.3, -0.19 - 0.02 * (i % 2)), 0.018, hair_d if i % 2 else hair_l)
