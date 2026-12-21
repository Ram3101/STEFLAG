extends "res://scripts/kai_model.gd"
## NAYAR 3D model (from the person's concept sheet): messy wavy brown hair with side bangs
## and a ponytail (person: keep this hairstyle), green eyes, leaf mark on the cheek, dark green
## suit, brown leather chest armor and pads, belt with glowing green vials, and a left arm made of
## wood with glowing green veins and leaves. Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Nayar"


func _build() -> void:
	var skin_c := Color(0.88, 0.69, 0.56)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.13), 0.6)
	var hair_c := Color(0.38, 0.24, 0.14)
	var hairc := _mat(hair_c, 0.55)
	var hair_l := _mat(hair_c.lightened(0.07), 0.55)
	var hair_d := _mat(hair_c.darkened(0.2), 0.55)
	var suit := _mat(Color(0.14, 0.26, 0.17), 0.8)
	var suit_d := _mat(Color(0.09, 0.18, 0.12), 0.8)
	var leather := _mat(Color(0.42, 0.28, 0.17), 0.65)
	var leather_d := _mat(Color(0.3, 0.2, 0.12), 0.7)
	var olive := _mat(Color(0.3, 0.32, 0.2), 0.75)
	var wood := _mat(Color(0.4, 0.27, 0.16), 0.85)
	var wood_d := _mat(Color(0.27, 0.18, 0.1), 0.85)
	var glow := _mat(Color(0.3, 0.85, 0.2), 0.2)
	glow.emission_enabled = true
	glow.emission = Color(0.2, 0.7, 0.1)
	glow.emission_energy_multiplier = 0.6
	var leaf := _mat(Color(0.35, 0.75, 0.2), 0.5)
	var glass := _mat(Color(0.4, 1.0, 0.35), 0.2)
	glass.emission_enabled = true
	glass.emission = Color(0.25, 0.8, 0.15)
	var metal := _mat(Color(0.5, 0.52, 0.5), 0.35, 0.6)
	var boot := _mat(Color(0.3, 0.22, 0.14), 0.7)
	var sole := _mat(Color(0.15, 0.11, 0.08), 0.7)
	var glove := _mat(Color(0.1, 0.1, 0.1), 0.6)
	var iris := _mat(Color(0.22, 0.6, 0.3), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.72, 0.45, 0.42), 0.45)
	var eyew := _mat(Color(0.98, 0.98, 0.98), 0.3)
	var gunm := _mat(Color(0.16, 0.16, 0.16), 0.45, 0.4)
	const HIP := 0.9
	const KNEE := 0.5

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.165), Vector3(0, -0.02, 0), suit, Vector3(1.05, 0.62, 0.8))
	# belt: buckle, pouches, two glowing green vials, a hanging seed pod
	p(hips, Y(0.17, 0.17, 0.045), Vector3(0, 0.93 - HIP, 0), olive, Vector3(1.05, 1, 0.84))
	p(hips, B(0.06, 0.04, 0.02), Vector3(0, 0.93 - HIP, 0.145), metal)
	for ang in [-100.0, 100.0, 160.0, -160.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.175, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.15)
		p(hips, B(0.075, 0.08, 0.045), bp, olive, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	for k in 2:
		p(hips, C(0.018, 0.08), Vector3(-0.06 - k * 0.04, 0.92 - HIP, 0.15), glass)
		p(hips, Y(0.019, 0.019, 0.015), Vector3(-0.06 - k * 0.04, 0.965 - HIP, 0.15), metal)
	p(hips, S(0.025), Vector3(0.07, 0.86 - HIP, 0.15), olive, Vector3(0.9, 1.3, 0.9))

	# ---- legs: green pants, straps, leather knee pads, tall laced boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, 0, 0))
		p(hip, C(0.092, 0.44), Vector3(0, 0.7 - HIP, 0), suit)
		p(hip, Y(0.097, 0.097, 0.03), Vector3(0, 0.78 - HIP, 0), olive)    # thigh straps
		p(hip, Y(0.095, 0.095, 0.025), Vector3(0, 0.66 - HIP, 0), olive)
		p(hip, B(0.045, 0.14, 0.1), Vector3(s * 0.1, 0.67 - HIP, 0.01), suit_d)   # cargo pocket
		if s > 0:   # holster
			p(hip, B(0.05, 0.16, 0.08), Vector3(0.12, 0.74 - HIP, 0.0), olive)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.078), Vector3(0, 0, 0.005), suit)
		p(knee, S(0.064), Vector3(0, 0.0, 0.055), leather, Vector3(1.0, 1.2, 0.55))   # knee pad
		p(knee, C(0.072, 0.34), Vector3(0, 0.33 - KNEE, 0), suit)
		p(knee, Y(0.078, 0.082, 0.27), Vector3(0, 0.15 - KNEE, 0), boot)               # tall boot
		for k in 4:   # laces
			p(knee, B(0.05, 0.006, 0.01), Vector3(0, 0.08 + k * 0.05 - KNEE, 0.08), leaf, Vector3.ONE, Vector3(0, 0, 25 if k % 2 else -25))
		p(knee, B(0.12, 0.04, 0.26), Vector3(0, 0.02 - KNEE, 0.04), sole)
		p(knee, S(0.068), Vector3(0, 0.065 - KNEE, 0.1), boot, Vector3(0.95, 0.65, 1.05))
		legs.append([hip, knee])

	# ---- upper body: green suit, brown leather chest armor, harness, knife ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, Y(0.13, 0.15, 0.12), Vector3(0, 1.0 - o, 0), suit, Vector3(1, 1, 0.78))
	p(torso, S(0.17), Vector3(0, 1.2 - o, 0), suit, Vector3(1.05, 1.0, 0.74))
	p(torso, S(0.19), Vector3(0, 1.27 - o, -0.01), suit, Vector3(1.1, 0.8, 0.72))
	p(torso, S(0.17), Vector3(0, 1.25 - o, 0.02), leather, Vector3(1.0, 0.62, 0.78))   # leather chest armor
	p(torso, B(0.22, 0.012, 0.03), Vector3(0, 1.28 - o, 0.14), leather_d)
	for s in [-1, 1]:
		p(torso, B(0.03, 0.42, 0.014), Vector3(s * 0.11, 1.22 - o, 0.12), olive, Vector3.ONE, Vector3(0, 0, s * 6))   # harness
	p(torso, B(0.2, 0.08, 0.04), Vector3(0, 1.1 - o, 0.12), leather_d)   # under-bust plate
	p(torso, B(0.22, 0.024, 0.015), Vector3(0, 1.17 - o, 0.135), olive)
	# knife on the chest strap
	p(torso, B(0.025, 0.11, 0.012), Vector3(-0.05, 1.33 - o, 0.155), black, Vector3.ONE, Vector3(0, 0, 40))
	p(torso, B(0.02, 0.07, 0.006), Vector3(-0.1, 1.38 - o, 0.16), metal, Vector3.ONE, Vector3(0, 0, 40))
	# leather back plate
	p(torso, B(0.26, 0.3, 0.05), Vector3(0, 1.24 - o, -0.15), leather)
	p(torso, B(0.22, 0.02, 0.055), Vector3(0, 1.16 - o, -0.15), leather_d)
	p(torso, Y(0.06, 0.068, 0.1), Vector3(0, 1.46 - o, 0.0), suit)   # high collar

	# ---- arms: right = green sleeve + leather bracer + glove (holds the rifle);
	# left = wooden arm with glowing green veins and leaves ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.225, 1.36 - o, 0))
		var el: Node3D
		if s > 0:
			p(sh, S(0.075), Vector3(0, 0, 0), suit, Vector3(1.1, 0.9, 1.0))
			p(sh, C(0.068, 0.2), Vector3(0, -0.07, 0), suit)
			p(sh, Y(0.07, 0.07, 0.04), Vector3(0, -0.15, 0), olive)   # rolled sleeve
			p(sh, C(0.06, 0.18), Vector3(0, -0.22, 0), skin)
			p(sh, S(0.06), Vector3(0, -0.28, 0), skin)
			el = node(sh, Vector3(0, -0.28, 0))
			p(el, C(0.056, 0.16), Vector3(0, -0.06, 0), skin)
			p(el, Y(0.062, 0.056, 0.13), Vector3(0, -0.14, 0), leather)   # bracer
			p(el, S(0.044), Vector3(0, -0.27, 0), glove, Vector3(0.7, 1.15, 1.0))
			p(el, C(0.026, 0.08), Vector3(0, -0.32, 0.005), skin, Vector3(0.7, 1, 1.2))
			# rifle with wooden stock and green glowing lines
			p(el, B(0.045, 0.34, 0.065), Vector3(-0.02, -0.39, 0.03), gunm)
			p(el, B(0.035, 0.1, 0.075), Vector3(-0.02, -0.28, 0.075), wood)
			p(el, Y(0.011, 0.011, 0.13), Vector3(-0.02, -0.62, 0.03), gunm)
			p(el, B(0.048, 0.2, 0.01), Vector3(-0.02, -0.42, 0.065), glow)
		else:
			p(sh, S(0.08), Vector3(0, 0, 0), wood, Vector3(1.1, 0.95, 1.0))
			p(sh, C(0.07, 0.32), Vector3(0, -0.14, 0), wood)
			p(sh, S(0.066), Vector3(0, -0.28, 0), wood_d)
			el = node(sh, Vector3(0, -0.28, 0))
			p(el, C(0.062, 0.24), Vector3(0, -0.1, 0), wood)
			p(el, S(0.05), Vector3(0, -0.26, 0), wood_d, Vector3(0.8, 1.1, 1.0))
			for f in 3:   # long wooden fingers
				p(el, C(0.014, 0.1), Vector3(-0.02 + f * 0.02, -0.33, 0.01), wood_d)
			# glowing veins twisting down the arm
			for k in 6:
				var ang := k * 1.3
				p(sh, B(0.012, 0.09, 0.012), Vector3(cos(ang) * 0.07, -0.04 - k * 0.045, sin(ang) * 0.07), glow, Vector3.ONE, Vector3(0, -rad_to_deg(ang), 35))
				p(el, B(0.012, 0.08, 0.012), Vector3(cos(ang + 0.6) * 0.063, -0.02 - k * 0.035, sin(ang + 0.6) * 0.063), glow, Vector3.ONE, Vector3(0, -rad_to_deg(ang), 35))
			# leaves sprouting from the shoulder and arm
			for k in 5:
				var lp := Vector3(-0.05 - (k % 2) * 0.03, 0.06 - k * 0.07, 0.02 * (k % 3 - 1))
				p(sh, S(0.03), lp, leaf, Vector3(0.45, 1.0, 0.18), Vector3(20 * (k % 3 - 1), 30 * k, -40))
			p(sh, S(0.035), Vector3(0.0, 0.09, 0.0), leaf, Vector3(0.45, 1.0, 0.18), Vector3(0, 0, 15))
			p(sh, S(0.03), Vector3(0.04, 0.08, -0.02), leaf, Vector3(0.45, 1.0, 0.18), Vector3(0, 60, -20))
		arms.append([sh, el])

	# ---- head: green eyes, leaf mark on the left cheek; messy wavy hair, side bangs, ponytail ----
	var head := node(torso, Vector3(0, 1.64 - o, 0.005))
	p(head, S(0.125), Vector3(0, -0.005, 0), skin, Vector3(0.92, 1.12, 0.98))
	var ez := 0.112
	for s in [-1, 1]:
		p(head, S(0.026), Vector3(s * 0.116, -0.005, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.043, 0.005, ez))
		p(eye, S(0.024), Vector3.ZERO, eyew, Vector3(1.2, 0.8, 0.45))
		p(eye, S(0.0145), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.007), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.006, 0.016), eyew)
		p(eye, B(0.05, 0.006, 0.012), Vector3(s * 0.004, 0.017, 0.006), black, Vector3.ONE, Vector3(0, 0, s * -10))   # lashes
		p(head, C(0.006, 0.05), Vector3(s * 0.045, 0.045, ez + 0.002), hair_d, Vector3.ONE, Vector3(0, 0, s * 78))   # brows
	p(head, S(0.016), Vector3(0, -0.03, ez + 0.01), skin_dark, Vector3(0.8, 1.1, 1.0))   # nose
	p(head, C(0.007, 0.034), Vector3(0, -0.07, ez - 0.008), lip, Vector3(1, 1, 0.7), Vector3(0, 0, 90))
	# leaf mark on her left cheek
	p(head, S(0.012), Vector3(-0.075, -0.03, 0.09), leaf, Vector3(0.5, 1.2, 0.2), Vector3(0, -35, 30))
	p(head, S(0.009), Vector3(-0.09, -0.015, 0.082), leaf, Vector3(0.5, 1.2, 0.2), Vector3(0, -40, -20))
	# ---- hair (person's picture): soft wavy brown hair parted on one side, bangs swept across
	# the forehead, smooth waves falling past the cheeks to the jaw, and a ponytail at the back.
	# Built from a few big smooth shapes so it reads as one soft mass of hair. ----
	p(head, S(0.138), Vector3(0, 0.03, -0.016), hairc, Vector3(1.0, 0.97, 1.06))       # base
	p(head, S(0.11), Vector3(-0.02, 0.085, 0.01), hairc, Vector3(1.22, 0.6, 1.2))       # top volume
	# bangs: one smooth sweep from the side part across the forehead
	p(head, S(0.09), Vector3(-0.015, 0.085, 0.07), hairc, Vector3(1.35, 0.5, 0.7), Vector3(-10, 0, 16))
	p(head, S(0.05), Vector3(-0.085, 0.035, 0.088), hairc, Vector3(0.75, 1.2, 0.6), Vector3(0, 10, 28))
	p(head, S(0.045), Vector3(0.075, 0.07, 0.085), hair_l, Vector3(0.9, 0.7, 0.6), Vector3(0, -10, -25))
	# side waves: a smooth curtain on each side down to the jaw, flicking out at the ends
	for s2 in [-1, 1]:
		p(head, S(0.08), Vector3(s2 * 0.112, -0.03, 0.005), hairc, Vector3(0.42, 1.75, 1.2))
		p(head, S(0.05), Vector3(s2 * 0.105, -0.02, 0.07), hairc, Vector3(0.45, 1.7, 0.7), Vector3(0, 0, s2 * 6))   # front wave
		p(head, S(0.034), Vector3(s2 * 0.122, -0.15, 0.02), hair_l, Vector3(0.5, 0.75, 1.6), Vector3(0, 0, s2 * -25))  # soft flick at the jaw
	# the back: smooth, gathered into the ponytail
	p(head, S(0.11), Vector3(0, -0.035, -0.06), hairc, Vector3(1.12, 1.0, 0.95))
	p(head, Y(0.026, 0.026, 0.028), Vector3(0, -0.005, -0.15), suit_d, Vector3.ONE, Vector3(-75, 0, 0))   # tie
	var tail := [Vector3(0, -0.005, -0.16), Vector3(0.0, -0.06, -0.2), Vector3(-0.008, -0.14, -0.205),
			Vector3(0.006, -0.22, -0.195), Vector3(0.0, -0.29, -0.185)]
	var tr := [0.034, 0.036, 0.031, 0.022]
	for i in tail.size() - 1:
		_strand(head, tail[i], tail[i + 1], tr[i], hairc)
		p(head, S(tr[i]), tail[i + 1], hairc)   # smooth joints
	p(head, S(0.04), Vector3(0.0, -0.06, -0.2), hair_l, Vector3(0.8, 1.0, 0.7))   # a little wave in the tail


## A smooth lock of hair through the points, thick at the root and thin at the tip.
func _hair_curve(parent: Node3D, pts: Array, r0: float, r1: float, m: Material) -> void:
	for i in pts.size() - 1:
		var r := lerpf(r0, r1, float(i) / maxf(1.0, pts.size() - 2))
		_strand(parent, pts[i], pts[i + 1], r, m)


## A smooth piece of hair from a to b (a capsule turned to point along the line).
func _strand(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var mi := p(parent, C(r, d.length() + r * 2.0), (a + b) / 2.0, m)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
