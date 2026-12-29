extends "res://scripts/bastion_model.gd"
## THANATOS, the Harvest Arbiter (from the person's concept sheet, unmasked human form): short messy
## dark hair and stubble, torn dark hooded cape over the shoulders and back, black tactical suit, dark
## grey armour plates with red glowing lights, olive pouches, 2 vials on the chest, a skull hanging
## from the belt, thigh holster, knee pads, shin guards, brown boots, folded harvester scythe in hand.
## Same joints and animation as Kai. NOT in the game yet (person's ask).


var head_node: Node3D   # the Death form swaps this head for the skull mask


func _init() -> void:
	super()
	name = "Thanatos"


func _build() -> void:
	var skin_c := Color(0.8, 0.6, 0.47)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.15), 0.6)
	var stub := _mat(skin_c.lerp(Color(0.25, 0.2, 0.16), 0.35), 0.9)
	var hairc := _mat(Color(0.13, 0.1, 0.08), 0.55)
	var white := _mat(Color(0.95, 0.95, 0.93), 0.4)
	var iris := _mat(Color(0.3, 0.24, 0.16), 0.3)
	var black := _mat(Color(0.02, 0.02, 0.02), 0.3)
	var lip := _mat(skin_c.darkened(0.25), 0.6)
	var suit := _mat(Color(0.1, 0.1, 0.11), 0.9)
	var suit_d := _mat(Color(0.07, 0.07, 0.075), 0.9)
	var plate := _mat(Color(0.36, 0.37, 0.39), 0.6, 0.15)
	var plate_d := _mat(Color(0.25, 0.26, 0.27), 0.65, 0.12)
	var plate_l := _mat(Color(0.52, 0.53, 0.55), 0.5, 0.2)
	var olive := _mat(Color(0.27, 0.27, 0.2), 0.85)
	var olive_d := _mat(Color(0.2, 0.2, 0.15), 0.85)
	var strap := _mat(Color(0.18, 0.18, 0.15), 0.8)
	var boot := _mat(Color(0.3, 0.24, 0.17), 0.75)
	var boot_d := _mat(Color(0.15, 0.12, 0.09), 0.75)
	var cape := _mat(Color(0.16, 0.16, 0.14), 0.95)
	cape.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cape_d := _mat(Color(0.11, 0.11, 0.1), 0.95)
	cape_d.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bone := _mat(Color(0.72, 0.68, 0.6), 0.85)
	var blade := _mat(Color(0.75, 0.77, 0.8), 0.25, 0.8)
	var glass := _mat(Color(0.65, 0.7, 0.72, 0.75), 0.2)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.9, 0.05, 0.03)
	red.emission_enabled = true
	red.emission = Color(0.9, 0.02, 0.0)
	red.emission_energy_multiplier = 1.2
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), suit, Vector3(1.06, 0.62, 0.82))
	# belt with olive pouches, the skull hanging on the left hip
	p(hips, Y(0.198, 0.198, 0.05), Vector3(0, 0.95 - HIP, 0), strap, Vector3(1.03, 1, 0.84))
	p(hips, B(0.07, 0.05, 0.02), Vector3(0, 0.95 - HIP, 0.168), plate_d)
	for ang in [-125.0, -75.0, -35.0, 35.0, 75.0, 180.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.2, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.165)
		p(hips, B(0.075, 0.09, 0.05), bp, olive, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
		p(hips, B(0.077, 0.025, 0.053), bp + Vector3(0, 0.04, 0), olive_d, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	var sk := Vector3(-0.2, 0.76 - HIP, 0.1)   # skull
	p(hips, B(0.012, 0.1, 0.012), sk + Vector3(0, 0.1, 0), strap)
	p(hips, S(0.065), sk, bone, Vector3(0.9, 1.0, 1.0))
	p(hips, B(0.07, 0.04, 0.06), sk + Vector3(0, -0.06, 0.01), bone)
	for s in [-1, 1]:
		p(hips, S(0.016), sk + Vector3(s * 0.025, 0.005, 0.052), black)
	p(hips, B(0.012, 0.016, 0.01), sk + Vector3(0, -0.025, 0.06), black)
	# ---- legs: suit, straps, holster on the right, knee pads, shin guards, boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.105, 0.45), Vector3(0, 0.72 - HIP, 0), suit)
		for k in 2:
			p(hip, Y(0.108, 0.108, 0.025), Vector3(0, 0.7 - k * 0.1 - HIP, 0), strap)
		if s > 0:   # holster with a pistol grip
			p(hip, B(0.05, 0.16, 0.09), Vector3(0.11, 0.68 - HIP, 0.0), olive_d)
			p(hip, B(0.03, 0.06, 0.05), Vector3(0.11, 0.79 - HIP, -0.01), suit_d)
		else:
			p(hip, B(0.05, 0.12, 0.1), Vector3(-0.115, 0.66 - HIP, 0.01), olive)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.088), Vector3(0, 0, 0.005), suit)
		p(knee, S(0.085), Vector3(0, 0.01, 0.06), plate_d, Vector3(1.0, 1.05, 0.65))   # knee pad
		p(knee, C(0.08, 0.34), Vector3(0, 0.36 - KNEE, 0), suit)
		p(knee, B(0.11, 0.24, 0.05), Vector3(0, 0.27 - KNEE, 0.07), plate)              # shin guard
		p(knee, B(0.03, 0.2, 0.052), Vector3(0, 0.27 - KNEE, 0.072), plate_l)
		p(knee, Y(0.084, 0.088, 0.13), Vector3(0, 0.1 - KNEE, 0), boot)
		p(knee, B(0.13, 0.05, 0.29), Vector3(0, 0.02 - KNEE, 0.045), boot_d)
		p(knee, S(0.08), Vector3(0, 0.075 - KNEE, 0.11), boot, Vector3(0.95, 0.65, 1.05))
		for k in 3:
			p(knee, B(0.012, 0.008, 0.06), Vector3(0, 0.11 + k * 0.03 - KNEE, 0.14), boot_d)   # laces
		legs.append([hip, knee])

	# ---- upper body: black suit, segmented dark chest plate, harness, pouches, vials ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.06 - o, 0), suit, Vector3(1.1, 1.15, 0.82))
	p(torso, S(0.22), Vector3(0, 1.26 - o, 0), suit, Vector3(1.2, 1.0, 0.75))
	p(torso, B(0.28, 0.18, 0.05), Vector3(0, 1.31 - o, 0.14), plate)         # chest plate
	p(torso, B(0.12, 0.12, 0.052), Vector3(0, 1.17 - o, 0.15), plate_d)       # stomach plate
	for k in 3:
		p(torso, B(0.13, 0.012, 0.054), Vector3(0, 1.13 + k * 0.035 - o, 0.152), suit_d)
	for k in 4:   # spine plates on the back
		p(torso, B(0.12 - k * 0.01, 0.06, 0.04), Vector3(0, 1.36 - k * 0.075 - o, -0.15), plate_d)
	for s in [-1, 1]:
		p(torso, B(0.05, 0.44, 0.012), Vector3(s * 0.08, 1.27 - o, 0.18), strap, Vector3.ONE, Vector3(0, 0, -s * 24))
		p(torso, B(0.05, 0.44, 0.012), Vector3(s * 0.08, 1.27 - o, -0.17), strap, Vector3.ONE, Vector3(0, 0, s * 24))
	p(torso, B(0.36, 0.04, 0.012), Vector3(0, 1.2 - o, 0.18), strap)
	for x in [-0.12, -0.04]:   # mag pouches on the left chest
		p(torso, B(0.07, 0.1, 0.05), Vector3(x, 1.2 - o, 0.2), olive)
		p(torso, B(0.072, 0.025, 0.054), Vector3(x, 1.25 - o, 0.202), olive_d)
	for x in [0.07, 0.12]:   # 2 vials on the right chest
		p(torso, Y(0.022, 0.022, 0.1), Vector3(x, 1.28 - o, 0.2), glass)
		p(torso, Y(0.024, 0.024, 0.02), Vector3(x, 1.34 - o, 0.2), plate_l)
	p(torso, B(0.1, 0.012, 0.03), Vector3(0.095, 1.24 - o, 0.19), strap)

	# ---- torn hooded cape: hood around the neck, cloth over both shoulders and down the back ----
	p(torso, Y(0.17, 0.2, 0.12), Vector3(0, 1.47 - o, -0.01), cape, Vector3(1.0, 1, 0.9))   # cowl
	p(torso, S(0.13), Vector3(0, 1.5 - o, -0.08), cape_d, Vector3(1.0, 0.7, 0.8))          # hood down on the back
	for s in [-1, 1]:
		p(torso, S(0.15), Vector3(s * 0.2, 1.43 - o, -0.02), cape, Vector3(1.0, 0.45, 1.0))
	for k in 7:   # back, in torn strips
		var x := -0.27 + k * 0.09
		var ln: float = 0.75 + [0.05, 0.2, -0.05, 0.25, 0.0, 0.18, -0.08][k]
		p(torso, B(0.095, ln, 0.03), Vector3(x, 1.42 - ln / 2.0 - o, -0.19 - absf(x) * 0.15), cape if k % 2 == 0 else cape_d, Vector3.ONE, Vector3(-5, 0, 0))
	for s in [-1, 1]:   # sides flaring out
		for k in 3:
			var ln2: float = 0.55 + k * 0.1
			p(torso, B(0.02, ln2, 0.14), Vector3(s * (0.34 + k * 0.012), 1.42 - ln2 / 2.0 - o, -0.04 - k * 0.06), cape_d if k == 1 else cape, Vector3.ONE, Vector3(0, 0, s * (3 + k * 2)))

	# ---- arms: armoured shoulders with red lights, black sleeves, forearm guards, gloves ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.28, 1.37 - o, 0))
		p(sh, S(0.115), Vector3(s * 0.03, 0.0, 0), plate, Vector3(1.0, 0.85, 1.05))
		p(sh, S(0.11), Vector3(s * 0.05, -0.07, 0), plate_d, Vector3(0.95, 0.55, 1.0))
		p(sh, B(0.012, 0.022, 0.07), Vector3(s * 0.135, -0.02, 0.02), red)   # red light
		for k in 4:   # tally marks under the light
			p(sh, B(0.012, 0.035, 0.006), Vector3(s * 0.13, -0.07, -0.02 + k * 0.014), red, Vector3.ONE, Vector3(0, 0, 0 if k < 3 else 40))
		p(sh, C(0.07, 0.3), Vector3(0, -0.16, 0), suit)
		p(sh, Y(0.072, 0.07, 0.06), Vector3(0, -0.22, 0), plate_d)
		p(sh, S(0.064), Vector3(0, -0.3, 0), plate)   # elbow pad
		var el := node(sh, Vector3(0, -0.3, 0))
		p(el, C(0.06, 0.22), Vector3(0, -0.12, 0), suit)
		p(el, B(0.075, 0.16, 0.08), Vector3(0, -0.13, 0.02), plate)   # forearm guard
		p(el, B(0.012, 0.06, 0.012), Vector3(s * 0.035, -0.12, 0.062), red)
		p(el, B(0.09, 0.08, 0.1), Vector3(0, -0.29, 0.005), suit_d)   # fingerless glove
		p(el, B(0.092, 0.025, 0.06), Vector3(0, -0.32, 0.03), skin)
		if false:   # (old built-in scythe; the weapon in hand is now the real one he holds)
			p(el, Y(0.016, 0.016, 0.5), Vector3(0, -0.5, 0.04), suit_d)   # shaft
			for k in 4:
				p(el, Y(0.02, 0.02, 0.02), Vector3(0, -0.34 - k * 0.11, 0.04), plate_l)
			var top := Vector3(0, -0.76, 0.04)
			p(el, B(0.05, 0.06, 0.05), top, plate_d)
			for k in 4:   # curved blade, in 4 pieces
				var bz := -0.06 - k * 0.085
				p(el, B(0.012, 0.07 - k * 0.012, 0.095), top + Vector3(0, 0.02 + k * k * 0.012, bz), blade, Vector3.ONE, Vector3(-20 - k * 14, 0, 0))
			p(el, B(0.014, 0.014, 0.14), top + Vector3(0, 0.035, -0.1), red, Vector3.ONE, Vector3(-20, 0, 0))
		arms.append([sh, el])

	# ---- head: stubble, short messy dark hair, serious face ----
	var head := node(torso, Vector3(0, 1.665 - o, 0.005))
	head_node = head
	p(head, S(0.137), Vector3(0, -0.002, 0), skin, Vector3(0.98, 1.12, 1.0))
	p(head, S(0.137), Vector3(0, -0.062, 0.003), stub, Vector3(0.985, 0.98, 1.0))
	var ez := 0.122
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.13, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.047, 0.012, ez))
		p(eye, S(0.022), Vector3.ZERO, white, Vector3(1.15, 0.6, 0.45))
		p(eye, S(0.0135), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.0065), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, B(0.058, 0.013, 0.015), Vector3(0, 0.015, 0.007), hairc, Vector3.ONE, Vector3(0, 0, s * 10))   # frowning brow
	p(head, S(0.025), Vector3(0, -0.026, ez + 0.014), skin_dark, Vector3(0.95, 1.15, 1.0))   # nose
	p(head, C(0.008, 0.044), Vector3(0, -0.078, 0.137), lip, Vector3.ONE, Vector3(0, 0, 90))
	var hc: Color = hairc.albedo_color
	p(head, S(0.132), Vector3(0, -0.02, -0.04), _mat(skin_c.lerp(hc, 0.65), 0.9), Vector3(0.98, 1.05, 0.95))
	p(head, S(0.142), Vector3(0, 0.07, -0.012), hairc, Vector3(0.99, 0.78, 1.04))
	var tufts := [Vector3(0.0, 0.15, 0.09), Vector3(-0.05, 0.14, 0.08), Vector3(0.05, 0.14, 0.075),
			Vector3(-0.03, 0.17, 0.02), Vector3(0.035, 0.17, 0.02), Vector3(0, 0.172, -0.035),
			Vector3(-0.07, 0.145, -0.02), Vector3(0.07, 0.145, -0.02), Vector3(0.0, 0.15, -0.09),
			Vector3(-0.02, 0.115, 0.125), Vector3(0.03, 0.11, 0.125)]
	var rots := [-30, 15, -25, 40, -10, 20, 55, -40, 10, -20, 25]
	for i in tufts.size():
		p(head, S(0.046), tufts[i] - Vector3(0, 0.012, 0), hairc, Vector3(1.3, 0.6, 1.25), Vector3(-30, rots[i], 0))
