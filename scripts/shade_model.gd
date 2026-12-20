extends "res://scripts/kai_model.gd"
## SHADE 3D model (from the person's concept sheet): torn dark purple cape and scarf, black tactical vest
## over a purple top, bare waist, purple arm wraps, fingerless gloves with purple glow, black cargo pants
## with purple straps, knee pads, black combat boots. Hair (person: keep it): long wavy dark purple hair,
## a messy top bun, two thin braids at the front. Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Shade"


func _build() -> void:
	var skin_c := Color(0.88, 0.72, 0.62)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.13), 0.6)
	var hair_c := Color(0.17, 0.1, 0.24)
	var hairc := _mat(hair_c, 0.5)
	var hair_l := _mat(Color(0.27, 0.15, 0.38), 0.5)
	var black := _mat(Color(0.06, 0.06, 0.07), 0.7)
	var black_d := _mat(Color(0.035, 0.035, 0.04), 0.7)
	var vest := _mat(Color(0.1, 0.1, 0.11), 0.55)
	var purple := _mat(Color(0.38, 0.2, 0.58), 0.6)
	var purple_d := _mat(Color(0.22, 0.13, 0.34), 0.7)
	var cape := _mat(Color(0.18, 0.12, 0.27), 0.8)
	cape.cull_mode = BaseMaterial3D.CULL_DISABLED
	var glow := _mat(Color(0.75, 0.45, 1.0), 0.2)
	glow.emission_enabled = true
	glow.emission = Color(0.65, 0.3, 1.0)
	glow.emission_energy_multiplier = 2.0
	var buckle := _mat(Color(0.45, 0.45, 0.47), 0.35, 0.6)
	var pouch := _mat(Color(0.25, 0.22, 0.18), 0.8)
	var iris := _mat(Color(0.33, 0.22, 0.4), 0.3)
	var ink := _mat(Color(0.02, 0.02, 0.03), 0.3)
	var lip := _mat(Color(0.6, 0.38, 0.42), 0.45)
	var eyew := _mat(Color(0.98, 0.98, 0.98), 0.3)
	var gunm := _mat(Color(0.12, 0.12, 0.14), 0.45, 0.4)
	const HIP := 0.9
	const KNEE := 0.5

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.165), Vector3(0, -0.02, 0), black, Vector3(1.05, 0.62, 0.8))
	# belt with pouches and a hanging kunai charm
	p(hips, Y(0.172, 0.172, 0.04), Vector3(0, 0.93 - HIP, 0), black_d, Vector3(1.05, 1, 0.84))
	p(hips, B(0.06, 0.04, 0.02), Vector3(0, 0.93 - HIP, 0.147), buckle)
	for ang in [-120.0, -65.0, 65.0, 180.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.178, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.15)
		p(hips, B(0.07, 0.08, 0.045), bp, pouch, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	p(hips, Y(0.003, 0.003, 0.1), Vector3(0.09, 0.86 - HIP, 0.15), buckle)
	p(hips, B(0.025, 0.06, 0.008), Vector3(0.09, 0.79 - HIP, 0.15), purple, Vector3.ONE, Vector3(0, 0, 45))

	# ---- legs: black cargo pants, purple straps, knee pads, combat boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, 0, 0))
		p(hip, C(0.094, 0.44), Vector3(0, 0.7 - HIP, 0), black)
		for yy in [0.78, 0.66]:
			p(hip, Y(0.099, 0.099, 0.022), Vector3(0, yy - HIP, 0), purple)              # purple thigh straps
		p(hip, B(0.045, 0.14, 0.1), Vector3(s * 0.1, 0.68 - HIP, 0.01), black_d)          # cargo pocket
		if s > 0:   # knife holster
			p(hip, B(0.04, 0.16, 0.05), Vector3(0.11, 0.6 - HIP, -0.03), pouch)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.078), Vector3(0, 0, 0.005), black)
		p(knee, S(0.062), Vector3(0, 0.01, 0.062), vest, Vector3(1.0, 1.05, 0.45))      # knee pad
		p(knee, C(0.074, 0.34), Vector3(0, 0.33 - KNEE, 0), black)
		p(knee, Y(0.08, 0.08, 0.02), Vector3(0, 0.3 - KNEE, 0), purple)
		# tall laced combat boots
		p(knee, Y(0.074, 0.08, 0.2), Vector3(0, 0.12 - KNEE, 0.005), black_d)
		p(knee, Y(0.081, 0.081, 0.02), Vector3(0, 0.215 - KNEE, 0.005), purple)
		for k in 4:
			p(knee, B(0.06, 0.008, 0.008), Vector3(0, (0.08 + k * 0.035) - KNEE, 0.078), purple, Vector3.ONE, Vector3(0, 0, 20 if k % 2 == 0 else -20))
		p(knee, B(0.125, 0.04, 0.26), Vector3(0, 0.02 - KNEE, 0.04), ink)
		p(knee, S(0.068), Vector3(0, 0.06 - KNEE, 0.1), black_d, Vector3(0.95, 0.7, 1.1))
		legs.append([hip, knee])

	# ---- upper body: bare waist, purple top, black vest, torn scarf and cape ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, Y(0.13, 0.15, 0.12), Vector3(0, 1.0 - o, 0), skin, Vector3(1, 1, 0.78))       # midriff
	p(torso, S(0.17), Vector3(0, 1.2 - o, 0), purple_d, Vector3(1.0, 0.95, 0.72))           # purple top
	p(torso, B(0.06, 0.14, 0.01), Vector3(0, 1.2 - o, 0.125), purple)
	# vest: plates front and back, open in the middle
	for s in [-1, 1]:
		p(torso, B(0.12, 0.26, 0.06), Vector3(s * 0.1, 1.23 - o, 0.095), vest, Vector3.ONE, Vector3(0, s * -12, 0))
		p(torso, B(0.07, 0.07, 0.04), Vector3(s * 0.1, 1.17 - o, 0.135), black_d)          # chest pouches
		p(torso, B(0.05, 0.012, 0.042), Vector3(s * 0.1, 1.2 - o, 0.137), buckle)
		p(torso, B(0.05, 0.16, 0.08), Vector3(s * 0.17, 1.34 - o, 0.0), vest)              # shoulder straps
	p(torso, B(0.3, 0.28, 0.07), Vector3(0, 1.23 - o, -0.1), vest)
	p(torso, B(0.1, 0.02, 0.03), Vector3(0, 1.17 - o, 0.14), buckle)                        # center clip
	# scarf around the neck and a hood on the back
	p(torso, Y(0.11, 0.15, 0.1), Vector3(0, 1.44 - o, 0.0), cape)
	p(torso, S(0.12), Vector3(0, 1.4 - o, 0.05), cape, Vector3(1.2, 0.6, 1.0))
	p(torso, S(0.13), Vector3(0, 1.48 - o, -0.1), cape, Vector3(1.05, 0.8, 0.7))
	# torn cape: overlapping panels from the shoulders, ragged at the bottom
	for i in 7:
		var x := -0.24 + i * 0.08
		var ln := 0.55 + 0.12 * float((i * 37) % 5) / 4.0
		var panel := p(torso, B(0.1, ln, 0.012), Vector3(x * 1.15, 1.42 - o - ln / 2.0, -0.17 - absf(x) * 0.2), cape, Vector3.ONE, Vector3(-8, x * 40.0, 0))
		panel.rotation_degrees.z = x * 18.0
		p(torso, B(0.04, 0.08, 0.012), Vector3(x * 1.15 + 0.03, 1.42 - o - ln - 0.02, -0.18 - absf(x) * 0.2), cape, Vector3.ONE, Vector3(-8, 0, 25))

	# ---- arms: bare upper arm, purple wraps, fingerless gloves, purple glow; right hand gun ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.215, 1.36 - o, 0))
		p(sh, S(0.072), Vector3(0, 0, 0), skin, Vector3(1.05, 0.9, 1.0))
		p(sh, C(0.062, 0.3), Vector3(0, -0.14, 0), skin)
		p(sh, Y(0.066, 0.066, 0.06), Vector3(0, -0.12, 0), purple)                         # upper arm wrap
		p(sh, S(0.058), Vector3(0, -0.28, 0), skin)
		var el := node(sh, Vector3(0, -0.28, 0))
		p(el, C(0.055, 0.16), Vector3(0, -0.07, 0), skin)
		for k in 3:   # forearm wraps
			p(el, Y(0.058, 0.058, 0.035), Vector3(0, -0.06 - k * 0.045, 0), purple if k % 2 == 0 else purple_d, Vector3.ONE, Vector3(0, 0, 8))
		p(el, S(0.045), Vector3(0, -0.25, 0), black, Vector3(0.75, 1.15, 1.0))            # glove
		p(el, C(0.024, 0.07), Vector3(0, -0.31, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s < 0:   # shadow magic around the free hand
			for k in 3:
				p(el, S(0.03 - k * 0.006), Vector3(-0.04 + k * 0.03, -0.27 - k * 0.04, 0.03), glow)
		else:
			p(el, B(0.045, 0.32, 0.065), Vector3(-0.02, -0.38, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.075), Vector3(-0.02, -0.31, 0.075), gunm)
			p(el, Y(0.011, 0.011, 0.11), Vector3(-0.02, -0.58, 0.03), gunm)
			p(el, B(0.048, 0.03, 0.068), Vector3(-0.02, -0.46, 0.03), purple)
		arms.append([sh, el])

	# ---- head: face, cheek mark; hair = messy top bun + long wavy purple hair + 2 front braids ----
	var head := node(torso, Vector3(0, 1.64 - o, 0.005))
	p(head, S(0.125), Vector3(0, -0.005, 0), skin, Vector3(0.9, 1.12, 0.98))
	var ez := 0.112
	for s in [-1, 1]:
		p(head, S(0.026), Vector3(s * 0.114, -0.005, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.043, 0.005, ez))
		p(eye, S(0.023), Vector3.ZERO, eyew, Vector3(1.25, 0.72, 0.45))
		p(eye, S(0.014), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.0068), Vector3(0, -0.001, 0.0135), ink, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.006, 0.016), eyew)
		p(eye, B(0.052, 0.008, 0.012), Vector3(s * 0.004, 0.015, 0.006), ink, Vector3.ONE, Vector3(0, 0, s * -12))   # dark liner
		p(head, C(0.006, 0.05), Vector3(s * 0.045, 0.045, ez + 0.002), hairc, Vector3.ONE, Vector3(0, 0, s * 75))     # sharp brow
	p(head, S(0.015), Vector3(0, -0.03, ez + 0.01), skin_dark, Vector3(0.8, 1.1, 1.0))   # nose
	p(head, C(0.007, 0.032), Vector3(0, -0.07, ez - 0.008), lip, Vector3(1, 1, 0.7), Vector3(0, 0, 90))
	for k in 2:   # purple marks on the left cheek
		p(head, B(0.04, 0.005, 0.004), Vector3(-0.07, -0.03 - k * 0.018, ez - 0.012), purple, Vector3.ONE, Vector3(0, -30, -20))
	p(head, S(0.008), Vector3(0.118, -0.01, 0.0), buckle)                                 # earring
	# hair cap, center part
	p(head, S(0.134), Vector3(0, 0.03, -0.02), hairc, Vector3(0.98, 0.95, 1.04))
	for s in [-1, 1]:
		p(head, S(0.062), Vector3(s * 0.052, 0.08, 0.06), hairc, Vector3(1.1, 0.6, 1.0), Vector3(30, 0, s * 20))
		# loose wavy locks over the shoulders and down the back
		for j in 3:
			var z0 := 0.02 - j * 0.06
			var lock := [Vector3(s * (0.1 + j * 0.01), 0.05, z0), Vector3(s * (0.125 + j * 0.015), -0.08, z0 - 0.02),
					Vector3(s * (0.11 + j * 0.02), -0.2, z0 - 0.04), Vector3(s * (0.135 + j * 0.02), -0.32, z0 - 0.07),
					Vector3(s * (0.12 + j * 0.02), -0.44, z0 - 0.09)]
			for i in lock.size() - 1:
				_strand(head, lock[i], lock[i + 1], 0.03 - i * 0.004, hairc if (i + j) % 3 != 2 else hair_l)
		# thin braid in front of each ear
		var br := [Vector3(s * 0.098, 0.03, 0.07), Vector3(s * 0.105, -0.06, 0.075), Vector3(s * 0.1, -0.15, 0.07), Vector3(s * 0.095, -0.24, 0.06)]
		for i in br.size() - 1:
			var a: Vector3 = br[i]
			var b: Vector3 = br[i + 1]
			for k in 3:
				p(head, S(0.016), a.lerp(b, (k + 0.5) / 3.0), hairc if k % 2 == 0 else hair_l, Vector3(1, 1.3, 1))
		p(head, Y(0.012, 0.012, 0.012), br[3] + Vector3(0, -0.01, 0), purple)
	# back curtain of long hair
	for k in 5:
		var x := -0.08 + k * 0.04
		var lock := [Vector3(x, 0.08, -0.11), Vector3(x * 1.2, -0.06, -0.15), Vector3(x * 1.1, -0.2, -0.16),
				Vector3(x * 1.3, -0.34, -0.17), Vector3(x * 1.2, -0.46, -0.16)]
		for i in lock.size() - 1:
			_strand(head, lock[i], lock[i + 1], 0.032 - i * 0.004, hair_l if (k + i) % 4 == 1 else hairc)
	# messy top bun
	p(head, S(0.06), Vector3(0, 0.16, -0.04), hairc, Vector3(1.05, 0.85, 1.0))
	p(head, S(0.04), Vector3(0.03, 0.19, -0.02), hair_l, Vector3(1.0, 0.8, 1.0), Vector3(0, 0, 30))
	p(head, Y(0.04, 0.045, 0.02), Vector3(0, 0.12, -0.04), purple_d)
	for s in [-1, 1]:   # loose strands out of the bun
		_strand(head, Vector3(s * 0.03, 0.2, -0.05), Vector3(s * 0.08, 0.17, -0.08), 0.01, hairc)


## A smooth piece of hair from a to b (a capsule turned to point along the line).
func _strand(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var mi := p(parent, C(r, d.length() + r * 2.0), (a + b) / 2.0, m)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
