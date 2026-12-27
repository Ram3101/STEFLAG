extends "res://scripts/bastion_model.gd"
## GALLAHAD, the iron Snatcher (from the person's concept sheet): closed knight helmet with a glowing
## yellow visor slit, dark steel plate armour over a black suit, torn red cape on the left shoulder with
## a gold crest, brown harness straps and pouches, a mechanical left arm with gold joints and a chain
## down to a grappling winch, rifle in the right hand, big knee plates and steel boots.
## Same joints and animation as Kai. NOT in the game yet (person's ask).


func _init() -> void:
	super()
	name = "Gallahad"


func _build() -> void:
	var steel := _mat(Color(0.55, 0.56, 0.58), 0.4, 0.35)
	var steel_d := _mat(Color(0.36, 0.37, 0.39), 0.45, 0.3)
	var steel_l := _mat(Color(0.72, 0.73, 0.75), 0.35, 0.4)
	var suit := _mat(Color(0.1, 0.1, 0.11), 0.9)
	var suit_d := _mat(Color(0.07, 0.07, 0.075), 0.9)
	var leather := _mat(Color(0.33, 0.25, 0.16), 0.8)
	var leather_d := _mat(Color(0.24, 0.18, 0.12), 0.8)
	var pouch := _mat(Color(0.36, 0.31, 0.2), 0.85)
	var gold := _mat(Color(0.9, 0.7, 0.28), 0.35, 0.45)
	var brass := _mat(Color(0.65, 0.5, 0.25), 0.45, 0.4)
	var red := _mat(Color(0.55, 0.12, 0.1), 0.85)
	red.cull_mode = BaseMaterial3D.CULL_DISABLED
	var red_d := _mat(Color(0.4, 0.08, 0.07), 0.85)
	red_d.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gunm := _mat(Color(0.14, 0.14, 0.16), 0.45, 0.4)
	var rope := _mat(Color(0.45, 0.4, 0.3), 0.9)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.8, 0.2)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.72, 0.1)
	glow.emission_energy_multiplier = 1.6
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), suit, Vector3(1.06, 0.62, 0.82))
	# belt with pouches and a big buckle, steel tassets hanging over the hips
	p(hips, Y(0.198, 0.198, 0.055), Vector3(0, 0.95 - HIP, 0), leather, Vector3(1.03, 1, 0.84))
	p(hips, B(0.08, 0.055, 0.02), Vector3(0, 0.95 - HIP, 0.168), brass)
	for ang in [-120.0, -70.0, -35.0, 35.0, 70.0, 130.0, 180.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.2, 0.93 - HIP, cos(deg_to_rad(ang)) * 0.165)
		p(hips, B(0.07, 0.085, 0.05), bp, pouch, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	for s in [-1, 1]:
		p(hips, B(0.13, 0.14, 0.03), Vector3(s * 0.1, 0.84 - HIP, 0.165), steel, Vector3.ONE, Vector3(-8, 0, 0))   # tassets
		p(hips, B(0.03, 0.14, 0.13), Vector3(s * 0.2, 0.84 - HIP, 0.02), steel_d, Vector3.ONE, Vector3(0, 0, s * 8))
	# ---- legs: suit, steel thigh plates, big knee plates, steel shins, armoured boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.105, 0.45), Vector3(0, 0.72 - HIP, 0), suit)
		p(hip, B(0.13, 0.2, 0.06), Vector3(0, 0.7 - HIP, 0.07), steel_d)            # thigh plate
		p(hip, Y(0.108, 0.108, 0.03), Vector3(0, 0.62 - HIP, 0), leather)           # thigh strap
		p(hip, B(0.055, 0.12, 0.1), Vector3(s * 0.115, 0.66 - HIP, 0.01), pouch)    # leg pouch
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.088), Vector3(0, 0, 0.005), suit)
		p(knee, S(0.09), Vector3(0, 0.01, 0.07), steel, Vector3(1.05, 1.15, 0.6))   # knee plate
		p(knee, B(0.06, 0.04, 0.02), Vector3(0, 0.01, 0.13), steel_l)
		p(knee, C(0.08, 0.34), Vector3(0, 0.36 - KNEE, 0), suit)
		p(knee, B(0.13, 0.26, 0.06), Vector3(0, 0.27 - KNEE, 0.07), steel)          # shin plate
		p(knee, B(0.13, 0.22, 0.04), Vector3(0, 0.27 - KNEE, -0.06), steel_d)
		p(knee, Y(0.084, 0.088, 0.14), Vector3(0, 0.1 - KNEE, 0), leather_d)        # boot
		p(knee, B(0.13, 0.05, 0.29), Vector3(0, 0.02 - KNEE, 0.045), suit_d)
		p(knee, S(0.078), Vector3(0, 0.07 - KNEE, 0.11), steel_d, Vector3(0.95, 0.65, 1.05))
		p(knee, S(0.082), Vector3(0, 0.085 - KNEE, 0.02), leather_d, Vector3(0.95, 0.85, 1.4))
		legs.append([hip, knee])

	# ---- upper body: steel breastplate in segments, harness, pouches ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.06 - o, 0), suit, Vector3(1.1, 1.15, 0.82))
	p(torso, S(0.225), Vector3(0, 1.26 - o, 0), steel, Vector3(1.2, 1.0, 0.75))
	p(torso, B(0.3, 0.2, 0.06), Vector3(0, 1.3 - o, 0.14), steel_l)   # chest plate
	p(torso, B(0.04, 0.2, 0.065), Vector3(0, 1.3 - o, 0.145), steel)
	for k in 3:   # abdomen plates
		p(torso, B(0.26 - k * 0.02, 0.05, 0.05), Vector3(0, 1.15 - k * 0.055 - o, 0.15 - k * 0.005), steel if k % 2 == 0 else steel_d)
	p(torso, B(0.34, 0.34, 0.06), Vector3(0, 1.25 - o, -0.13), steel_d)   # back plate
	for k in 3:
		p(torso, B(0.3, 0.012, 0.064), Vector3(0, 1.15 + k * 0.08 - o, -0.135), steel)
	# gorget (neck guard)
	p(torso, Y(0.1, 0.13, 0.08), Vector3(0, 1.47 - o, 0), steel_d)
	# harness: crossed straps with buckles, pouches across the chest
	for s in [-1, 1]:
		p(torso, B(0.05, 0.42, 0.012), Vector3(s * 0.07, 1.27 - o, 0.18), leather, Vector3.ONE, Vector3(0, 0, -s * 28))
		p(torso, B(0.05, 0.42, 0.012), Vector3(s * 0.07, 1.27 - o, -0.17), leather, Vector3.ONE, Vector3(0, 0, s * 28))
	p(torso, B(0.36, 0.045, 0.012), Vector3(0, 1.2 - o, 0.182), leather_d)
	for i in 4:
		p(torso, B(0.07, 0.09, 0.05), Vector3(-0.12 + i * 0.08, 1.2 - o, 0.2), pouch)
		p(torso, B(0.072, 0.025, 0.054), Vector3(-0.12 + i * 0.08, 1.24 - o, 0.202), leather_d)
	p(torso, B(0.04, 0.04, 0.012), Vector3(0, 1.31 - o, 0.19), brass)

	# ---- cape: torn red cloth over the left shoulder and down the back, gold crest ----
	p(torso, S(0.16), Vector3(-0.2, 1.42 - o, -0.02), red, Vector3(0.9, 0.5, 1.0))
	for k in 6:   # back panel hanging down, in strips with torn ends
		var x := -0.24 + k * 0.075
		var ln: float = 0.85 + [0.0, 0.12, -0.06, 0.15, -0.1, 0.05][k]
		p(torso, B(0.08, ln, 0.03), Vector3(x, 1.42 - ln / 2.0 - o, -0.19 - k * 0.004), red if k % 2 == 0 else red_d, Vector3.ONE, Vector3(-6, 0, 0))
	# side part hanging from the left shoulder, torn at the bottom
	p(torso, B(0.012, 0.62, 0.2), Vector3(-0.33, 1.12 - o, -0.06), red, Vector3.ONE, Vector3(0, 0, -4))
	p(torso, B(0.012, 0.5, 0.12), Vector3(-0.335, 1.16 - o, 0.08), red_d, Vector3.ONE, Vector3(0, 0, -4))
	# crest on the cape at the shoulder: gold shield with a darker mark
	p(torso, B(0.09, 0.1, 0.012), Vector3(-0.26, 1.36 - o, 0.12), gold, Vector3.ONE, Vector3(0, -30, 0))
	p(torso, B(0.04, 0.05, 0.014), Vector3(-0.26, 1.36 - o, 0.122), brass, Vector3.ONE, Vector3(0, -30, 45))

	# ---- arms: right = plate armour + rifle, left = mechanical with gold joints and a chain ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.28, 1.37 - o, 0))
		# big layered pauldron
		p(sh, S(0.13), Vector3(s * 0.03, 0.02, 0), steel, Vector3(1.05, 0.9, 1.05))
		p(sh, S(0.13), Vector3(s * 0.05, -0.05, 0), steel_d, Vector3(1.0, 0.6, 1.0))
		p(sh, S(0.12), Vector3(s * 0.07, -0.11, 0), steel, Vector3(0.9, 0.5, 0.95))
		p(sh, C(0.072, 0.3), Vector3(0, -0.16, 0), suit)
		if s > 0:
			p(sh, Y(0.07, 0.065, 0.16), Vector3(0, -0.2, 0), steel_d)   # upper arm plate
		else:   # mechanical upper arm: pistons and gold rings
			p(sh, Y(0.055, 0.05, 0.22), Vector3(0, -0.17, 0), steel_d)
			p(sh, Y(0.016, 0.016, 0.22), Vector3(0, -0.17, 0.055), steel_l)
			p(sh, Y(0.06, 0.06, 0.02), Vector3(0, -0.08, 0), gold)
		p(sh, S(0.066), Vector3(0, -0.3, 0), gold if s < 0 else steel_l)   # elbow
		var el := node(sh, Vector3(0, -0.3, 0))
		if s > 0:   # armoured forearm, gauntlet, rifle
			p(el, Y(0.062, 0.055, 0.22), Vector3(0, -0.12, 0), steel)
			p(el, B(0.1, 0.08, 0.11), Vector3(0, -0.3, 0.01), steel_d)
			p(el, B(0.11, 0.03, 0.04), Vector3(0, -0.34, 0.05), steel_l)
			p(el, B(0.05, 0.4, 0.075), Vector3(-0.02, -0.46, 0.04), gunm)
			p(el, B(0.04, 0.08, 0.09), Vector3(-0.02, -0.36, 0.1), gunm)
			p(el, B(0.03, 0.1, 0.05), Vector3(-0.02, -0.4, -0.04), gunm)
			p(el, Y(0.012, 0.012, 0.14), Vector3(-0.02, -0.72, 0.04), gunm)
		else:   # mechanical forearm with glowing gold joints, gold knuckles, chain to a winch
			p(el, Y(0.055, 0.05, 0.2), Vector3(0, -0.12, 0), steel_d)
			for k in 3:
				p(el, Y(0.059, 0.059, 0.016), Vector3(0, -0.05 - k * 0.07, 0), gold)
			p(el, B(0.012, 0.15, 0.03), Vector3(-0.055, -0.13, 0), glow)
			p(el, Y(0.05, 0.05, 0.03), Vector3(0, -0.24, 0), brass)
			p(el, B(0.1, 0.09, 0.1), Vector3(0, -0.3, 0.005), steel)
			for k in 4:
				p(el, S(0.018), Vector3(-0.036 + k * 0.024, -0.35, 0.045), gold)
			p(el, S(0.012), Vector3(0.05, -0.24, 0.0), glow)   # sparks at the wrist
			# chain hanging down to a winch spool with rope and a hook
			for k in 8:
				p(el, Y(0.012, 0.012, 0.035), Vector3(0.0, -0.36 - k * 0.04, -0.03), steel_l, Vector3.ONE, Vector3(0, k * 90, 0))
			var w := Vector3(0.0, -0.72, -0.03)
			p(el, Y(0.06, 0.06, 0.08), w, steel_d, Vector3.ONE, Vector3(0, 0, 90))
			p(el, Y(0.05, 0.05, 0.085), w, rope, Vector3.ONE, Vector3(0, 0, 90))
			p(el, B(0.02, 0.06, 0.012), w + Vector3(0, -0.08, 0), steel)
			p(el, B(0.07, 0.015, 0.015), w + Vector3(0, -0.11, 0), steel)   # hook
		arms.append([sh, el])

	# ---- helmet: closed knight helm with a glowing visor slit and round ear discs ----
	var head := node(torso, Vector3(0, 1.665 - o, 0.005))
	p(head, S(0.148), Vector3(0, 0.0, 0), steel, Vector3(0.98, 1.15, 1.06))
	p(head, B(0.2, 0.14, 0.1), Vector3(0, -0.07, 0.08), steel_d, Vector3.ONE, Vector3(10, 0, 0))   # face guard
	p(head, B(0.24, 0.03, 0.1), Vector3(0, 0.02, 0.1), steel_d)
	p(head, B(0.2, 0.014, 0.02), Vector3(0, 0.0, 0.155), glow)   # visor slit
	p(head, B(0.03, 0.2, 0.03), Vector3(0, 0.07, 0.11), steel_l, Vector3.ONE, Vector3(-30, 0, 0))   # ridge
	p(head, B(0.014, 0.05, 0.16), Vector3(0, 0.165, -0.01), steel_l)   # crest on top
	for s in [-1, 1]:
		p(head, Y(0.05, 0.05, 0.03), Vector3(s * 0.15, 0.0, 0.0), steel_d, Vector3.ONE, Vector3(0, 0, 90))
		p(head, Y(0.025, 0.025, 0.034), Vector3(s * 0.152, 0.0, 0.0), glow, Vector3.ONE, Vector3(0, 0, 90))
		for k in 3:   # breathing holes on the cheeks
			p(head, B(0.012, 0.005, 0.01), Vector3(s * 0.06, -0.1 + k * 0.02, 0.14), suit_d)
