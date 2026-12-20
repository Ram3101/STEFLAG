extends "res://scripts/kai_model.gd"
## MIA 3D model (from the person's concept sheet): white + teal cropped jacket, black crop top,
## dark teal cargo pants with harness and medic pouches, white/teal high-tops,
## long wavy brown hair in a high ponytail (person: keep this hairstyle). Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Mia"


func _build() -> void:
	var skin_c := Color(0.9, 0.72, 0.6)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.13), 0.6)
	var hair_c := Color(0.32, 0.2, 0.12)
	var hairc := _mat(hair_c, 0.55)
	var hair_l := _mat(hair_c.lightened(0.12), 0.55)
	var pants := _mat(Color(0.09, 0.2, 0.22), 0.85)
	var pants_d := _mat(Color(0.06, 0.14, 0.16), 0.85)
	var teal := _mat(Color(0.05, 0.42, 0.42), 0.6)
	var mint := _mat(Color(0.45, 0.95, 0.75), 0.3)
	var glow := _mat(Color(0.5, 1.0, 0.85), 0.2)
	glow.emission_enabled = true
	glow.emission = Color(0.35, 1.0, 0.75)
	var white := _mat(Color(0.95, 0.96, 0.95), 0.5)
	var white_d := _mat(Color(0.82, 0.84, 0.84), 0.5)
	var crop := _mat(Color(0.06, 0.07, 0.08), 0.6)
	var olive := _mat(Color(0.3, 0.31, 0.2), 0.75)
	var olive_d := _mat(Color(0.22, 0.23, 0.15), 0.75)
	var strap := _mat(Color(0.85, 0.87, 0.87), 0.5)
	var buckle := _mat(Color(0.4, 0.42, 0.42), 0.4, 0.5)
	var glove := _mat(Color(0.08, 0.09, 0.1), 0.6)
	var sole := _mat(Color(0.97, 0.97, 0.97), 0.4)
	var iris := _mat(Color(0.36, 0.22, 0.12), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.74, 0.47, 0.46), 0.45)
	var eyew := _mat(Color(0.98, 0.98, 0.98), 0.3)
	var gunm := _mat(Color(0.14, 0.15, 0.16), 0.45, 0.4)
	const HIP := 0.9
	const KNEE := 0.5

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.165), Vector3(0, -0.02, 0), pants, Vector3(1.05, 0.62, 0.8))
	# olive belt with medic pouches + buckle
	p(hips, Y(0.17, 0.17, 0.045), Vector3(0, 0.93 - HIP, 0), olive, Vector3(1.05, 1, 0.84))
	p(hips, B(0.06, 0.04, 0.02), Vector3(0, 0.93 - HIP, 0.145), buckle)
	for ang in [-110.0, -60.0, 60.0, 110.0, 180.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.175, 0.92 - HIP, cos(deg_to_rad(ang)) * 0.15)
		p(hips, B(0.075, 0.08, 0.045), bp, olive_d, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	p(hips, B(0.03, 0.008, 0.004), Vector3(0, 0.925 - HIP, -0.18), mint)   # cross on back pouch
	p(hips, B(0.008, 0.03, 0.004), Vector3(0, 0.925 - HIP, -0.18), mint)

	# ---- legs: cargo pants, harness, knee pads, cuffs, high-tops ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, 0, 0))
		p(hip, C(0.092, 0.44), Vector3(0, 0.7 - HIP, 0), pants)
		p(hip, B(0.008, 0.36, 0.01), Vector3(s * 0.09, 0.66 - HIP, 0.0), white_d)          # side stripe
		p(hip, Y(0.097, 0.097, 0.03), Vector3(0, 0.78 - HIP, 0), strap)                       # thigh harness
		p(hip, B(0.012, 0.16, 0.008), Vector3(s * 0.03, 0.85 - HIP, 0.09), strap, Vector3.ONE, Vector3(0, 0, s * 15))
		p(hip, B(0.045, 0.14, 0.1), Vector3(s * 0.1, 0.66 - HIP, 0.01), pants_d)              # cargo pocket
		p(hip, B(0.03, 0.008, 0.004), Vector3(s * 0.124, 0.68 - HIP, 0.01), mint, Vector3.ONE, Vector3(0, 90, 0))
		p(hip, B(0.008, 0.03, 0.004), Vector3(s * 0.124, 0.68 - HIP, 0.01), mint, Vector3.ONE, Vector3(0, 90, 0))
		p(hip, B(0.02, 0.2, 0.006), Vector3(s * 0.11, 0.55 - HIP, 0.05), mint)                # hanging ribbon
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.078), Vector3(0, 0, 0.005), pants)
		p(knee, S(0.06), Vector3(0, 0.01, 0.06), white, Vector3(1.0, 1.1, 0.45))            # hex knee pad
		p(knee, C(0.072, 0.34), Vector3(0, 0.33 - KNEE, 0), pants)
		p(knee, B(0.008, 0.26, 0.01), Vector3(s * 0.072, 0.33 - KNEE, 0), white_d)
		p(knee, Y(0.08, 0.072, 0.07), Vector3(0, 0.2 - KNEE, 0), pants_d)                     # cuff
		p(knee, Y(0.05, 0.05, 0.05), Vector3(0, 0.15 - KNEE, 0), crop)                        # sock
		p(knee, Y(0.068, 0.072, 0.11), Vector3(0, 0.09 - KNEE, 0.01), white)                  # high-top
		p(knee, Y(0.07, 0.072, 0.03), Vector3(0, 0.135 - KNEE, 0.01), teal)
		p(knee, B(0.12, 0.035, 0.25), Vector3(0, 0.018 - KNEE, 0.04), sole)
		p(knee, S(0.065), Vector3(0, 0.06 - KNEE, 0.1), white, Vector3(0.95, 0.65, 1.1))
		p(knee, B(0.006, 0.03, 0.1), Vector3(s * 0.06, 0.06 - KNEE, 0.06), teal)
		p(knee, B(0.122, 0.01, 0.252), Vector3(0, 0.038 - KNEE, 0.04), teal)
		legs.append([hip, knee])

	# ---- upper body: bare waist, black crop top, white cropped jacket, backpack ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, Y(0.13, 0.15, 0.12), Vector3(0, 1.0 - o, 0), skin, Vector3(1, 1, 0.78))       # midriff
	p(torso, S(0.17), Vector3(0, 1.2 - o, 0), crop, Vector3(1.0, 0.95, 0.72))
	p(torso, B(0.1, 0.006, 0.004), Vector3(-0.04, 1.22 - o, 0.122), mint, Vector3.ONE, Vector3(0, 0, -35))
	p(torso, B(0.1, 0.006, 0.004), Vector3(0.04, 1.22 - o, 0.122), mint, Vector3.ONE, Vector3(0, 0, 35))
	# jacket: back + sides, open at the front
	p(torso, S(0.19), Vector3(0, 1.25 - o, -0.02), white, Vector3(1.12, 0.88, 0.72))
	for s in [-1, 1]:
		p(torso, B(0.1, 0.24, 0.05), Vector3(s * 0.13, 1.24 - o, 0.095), white, Vector3.ONE, Vector3(0, s * -18, 0))
		p(torso, B(0.02, 0.24, 0.052), Vector3(s * 0.085, 1.24 - o, 0.115), teal, Vector3.ONE, Vector3(0, s * -18, 0))  # zip edge
		p(torso, B(0.06, 0.012, 0.006), Vector3(s * 0.15, 1.2 - o, 0.125), mint, Vector3.ONE, Vector3(0, s * -18, s * 30))
		p(torso, B(0.025, 0.36, 0.012), Vector3(s * 0.1, 1.27 - o, 0.12), olive_d, Vector3.ONE, Vector3(0, 0, s * 4))   # strap
	p(torso, Y(0.2, 0.2, 0.04), Vector3(0, 1.12 - o, -0.01), teal, Vector3(1.05, 1, 0.75))   # ribbed hem
	p(torso, Y(0.1, 0.12, 0.09), Vector3(0, 1.42 - o, -0.01), white)                          # high collar
	p(torso, Y(0.102, 0.122, 0.03), Vector3(0, 1.45 - o, -0.01), teal)
	p(torso, Y(0.058, 0.064, 0.1), Vector3(0, 1.47 - o, 0.01), crop)                          # turtleneck
	# backpack with mint cross
	p(torso, B(0.26, 0.28, 0.11), Vector3(0, 1.22 - o, -0.19), pants_d)
	p(torso, B(0.22, 0.1, 0.03), Vector3(0, 1.14 - o, -0.25), pants)
	p(torso, B(0.06, 0.018, 0.006), Vector3(0, 1.27 - o, -0.247), glow)
	p(torso, B(0.018, 0.06, 0.006), Vector3(0, 1.27 - o, -0.247), glow)
	for s in [-1, 1]:
		p(torso, B(0.03, 0.2, 0.02), Vector3(s * 0.08, 1.22 - o, -0.25), olive)

	# ---- arms: white sleeves with mint band, teal cuffs, fingerless gloves; right hand gun ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.225, 1.36 - o, 0))
		p(sh, S(0.075), Vector3(0, 0, 0), white, Vector3(1.1, 0.9, 1.0))
		p(sh, C(0.068, 0.32), Vector3(0, -0.14, 0), white)
		p(sh, Y(0.07, 0.07, 0.05), Vector3(0, -0.12, 0), mint)
		p(sh, B(0.012, 0.05, 0.05), Vector3(s * 0.07, -0.05, 0), teal)
		p(sh, S(0.064), Vector3(0, -0.28, 0), white)
		var el := node(sh, Vector3(0, -0.28, 0))
		p(el, C(0.06, 0.16), Vector3(0, -0.06, 0), white)
		p(el, Y(0.058, 0.058, 0.06), Vector3(0, -0.15, 0), teal)                              # ribbed cuff
		p(el, Y(0.038, 0.044, 0.07), Vector3(0, -0.21, 0), skin)
		p(el, S(0.044), Vector3(0, -0.27, 0), glove, Vector3(0.7, 1.15, 1.0))
		p(el, C(0.026, 0.08), Vector3(0, -0.32, 0.005), skin, Vector3(0.7, 1, 1.2))           # fingers
		if s < 0:   # glowing bracelet
			p(el, Y(0.045, 0.045, 0.02), Vector3(0, -0.225, 0), glow)
		else:       # gun
			p(el, B(0.045, 0.32, 0.065), Vector3(-0.02, -0.38, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.075), Vector3(-0.02, -0.31, 0.075), gunm)
			p(el, Y(0.011, 0.011, 0.11), Vector3(-0.02, -0.58, 0.03), gunm)
			p(el, B(0.048, 0.03, 0.068), Vector3(-0.02, -0.46, 0.03), mint)
		arms.append([sh, el])

	# ---- head: face, earpiece; long wavy hair in a high ponytail ----
	var head := node(torso, Vector3(0, 1.64 - o, 0.005))
	p(head, S(0.125), Vector3(0, -0.005, 0), skin, Vector3(0.92, 1.12, 0.98))
	var ez := 0.112
	for s in [-1, 1]:
		p(head, S(0.026), Vector3(s * 0.116, -0.005, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.043, 0.005, ez))
		p(eye, S(0.024), Vector3.ZERO, eyew, Vector3(1.2, 0.82, 0.45))
		p(eye, S(0.0145), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.007), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.006, 0.016), eyew)
		p(eye, B(0.05, 0.006, 0.012), Vector3(s * 0.004, 0.017, 0.006), black, Vector3.ONE, Vector3(0, 0, s * -10))   # lashes
		p(head, C(0.006, 0.05), Vector3(s * 0.045, 0.047, ez + 0.002), hairc, Vector3.ONE, Vector3(0, 0, s * 82))   # soft brow
	p(head, S(0.016), Vector3(0, -0.03, ez + 0.01), skin_dark, Vector3(0.8, 1.1, 1.0))   # nose
	p(head, C(0.007, 0.034), Vector3(0, -0.07, ez - 0.008), lip, Vector3(1, 1, 0.7), Vector3(0, 0, 90))
	p(head, S(0.014), Vector3(0.122, -0.01, 0.01), black)                                 # earpiece + mic
	p(head, Y(0.003, 0.003, 0.08), Vector3(0.112, -0.045, 0.05), black, Vector3.ONE, Vector3(-55, 0, -15))
	# hair: cap swept back from a center part, smooth waves framing the face
	p(head, S(0.134), Vector3(0, 0.032, -0.02), hairc, Vector3(0.97, 0.95, 1.04))
	for s in [-1, 1]:
		p(head, S(0.06), Vector3(s * 0.05, 0.085, 0.06), hairc, Vector3(1.1, 0.6, 1.0), Vector3(30, 0, s * 18))   # swept front
		var lock := [Vector3(s * 0.1, 0.07, 0.06), Vector3(s * 0.112, -0.02, 0.05), Vector3(s * 0.1, -0.1, 0.045),
				Vector3(s * 0.112, -0.17, 0.03), Vector3(s * 0.098, -0.22, 0.01)]
		for i in lock.size() - 1:   # wavy lock framing the face, down to the jaw
			_strand(head, lock[i], lock[i + 1], 0.024 - i * 0.003, hairc)
		var back := [Vector3(s * 0.11, 0.02, -0.04), Vector3(s * 0.12, -0.08, -0.05), Vector3(s * 0.105, -0.17, -0.06)]
		for i in back.size() - 1:
			_strand(head, back[i], back[i + 1], 0.03, hairc)
	# high ponytail: teal tie on the crown, puff, then a long wavy tail down the back
	p(head, Y(0.032, 0.032, 0.03), Vector3(0, 0.15, -0.09), teal, Vector3.ONE, Vector3(-50, 0, 0))
	var tail := [Vector3(0, 0.16, -0.1), Vector3(0, 0.19, -0.14), Vector3(0.01, 0.14, -0.19), Vector3(-0.012, 0.05, -0.2),
			Vector3(0.015, -0.05, -0.2), Vector3(-0.015, -0.15, -0.215), Vector3(0.015, -0.25, -0.25),
			Vector3(-0.01, -0.34, -0.27), Vector3(0.02, -0.42, -0.28), Vector3(0.0, -0.47, -0.28)]
	var rad := [0.045, 0.055, 0.056, 0.054, 0.05, 0.046, 0.042, 0.036, 0.028]
	for i in tail.size() - 1:
		_strand(head, tail[i], tail[i + 1], rad[i], hairc)
		if i > 1:   # lighter wave highlights
			_strand(head, tail[i] + Vector3(0.025, 0, -0.012), tail[i + 1] + Vector3(-0.02, 0, -0.012), rad[i] * 0.55, hair_l)


## A smooth piece of hair from a to b (a capsule turned to point along the line).
func _strand(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var mi := p(parent, C(r, d.length() + r * 2.0), (a + b) / 2.0, m)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
