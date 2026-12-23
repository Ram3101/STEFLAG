extends "res://scripts/kai_model.gd"
## ANNIE 3D model (from the person's concept sheet "Shadow Shinobi"): black face mask, navy scarf with
## long tails, quilted navy crop vest over a black bodysuit, black arm sleeves, wrapped wrists,
## fingerless gloves, katana on the back, kunai holsters and pouches on the belt, black joggers,
## wrapped shins, black sneakers. Hair (person: keep it): black, a high messy ponytail with wild
## locks, side bangs framing the face. Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Annie"


func _build() -> void:
	var skin_c := Color(0.9, 0.75, 0.64)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.13), 0.6)
	var hairc := _mat(Color(0.05, 0.05, 0.07), 0.45)
	var hair_l := _mat(Color(0.1, 0.1, 0.14), 0.45)
	var black := _mat(Color(0.07, 0.07, 0.09), 0.7)
	var black_d := _mat(Color(0.04, 0.04, 0.05), 0.7)
	var navy := _mat(Color(0.12, 0.15, 0.25), 0.6)
	var navy_d := _mat(Color(0.08, 0.1, 0.17), 0.7)
	var scarf := _mat(Color(0.13, 0.17, 0.3), 0.8)
	scarf.cull_mode = BaseMaterial3D.CULL_DISABLED
	var wrap := _mat(Color(0.3, 0.3, 0.27), 0.85)
	var olive := _mat(Color(0.25, 0.26, 0.2), 0.8)
	var steel := _mat(Color(0.75, 0.77, 0.8), 0.25, 0.8)
	var gold := _mat(Color(0.6, 0.48, 0.22), 0.35, 0.7)
	var sheath := _mat(Color(0.12, 0.09, 0.08), 0.5)
	var sole := _mat(Color(0.55, 0.55, 0.58), 0.7)
	var pouch := _mat(Color(0.16, 0.16, 0.15), 0.8)
	var iris := _mat(Color(0.35, 0.22, 0.12), 0.3)
	var ink := _mat(Color(0.02, 0.02, 0.03), 0.3)
	var eyew := _mat(Color(0.98, 0.98, 0.98), 0.3)
	var gunm := _mat(Color(0.12, 0.12, 0.14), 0.45, 0.4)
	const HIP := 0.9
	const KNEE := 0.5

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.165), Vector3(0, -0.02, 0), black, Vector3(1.05, 0.62, 0.8))
	# belt with pouches, and kunai in a holster on the right
	p(hips, Y(0.172, 0.172, 0.045), Vector3(0, 0.93 - HIP, 0), black_d, Vector3(1.05, 1, 0.84))
	p(hips, B(0.05, 0.04, 0.02), Vector3(0, 0.93 - HIP, 0.147), steel)
	for ang in [-110.0, 110.0, 160.0, -160.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.178, 0.91 - HIP, cos(deg_to_rad(ang)) * 0.15)
		p(hips, B(0.07, 0.09, 0.05), bp, pouch, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))
	for k in 3:   # kunai hanging at the front left of the belt
		var kx := -0.07 - k * 0.035
		p(hips, B(0.014, 0.05, 0.01), Vector3(kx, 0.87 - HIP, 0.15), black_d)
		p(hips, Y(0.0, 0.018, 0.08), Vector3(kx, 0.8 - HIP, 0.15), steel, Vector3(1, 1, 0.35), Vector3(180, 0, 0))
		p(hips, Y(0.008, 0.008, 0.01), Vector3(kx, 0.9 - HIP, 0.15), steel, Vector3.ONE, Vector3(90, 0, 0))   # ring

	# ---- legs: black joggers, thigh strap with kunai, wrapped shins, sneakers ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, 0, 0))
		p(hip, C(0.098, 0.44), Vector3(0, 0.7 - HIP, 0), black)
		p(hip, Y(0.102, 0.102, 0.03), Vector3(0, 0.7 - HIP, 0), olive)                       # thigh strap
		if s > 0:
			p(hip, B(0.05, 0.14, 0.05), Vector3(0.1, 0.66 - HIP, 0.02), pouch)              # kunai holster
			for k in 2:
				p(hip, Y(0.0, 0.016, 0.07), Vector3(0.1 + k * 0.02 - 0.01, 0.56 - HIP, 0.03), steel, Vector3(1, 1, 0.35), Vector3(180, 0, 0))
		else:
			p(hip, B(0.045, 0.12, 0.09), Vector3(-0.1, 0.68 - HIP, 0.0), pouch)             # thigh pouch
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.082), Vector3(0, 0, 0.005), black)
		p(knee, C(0.08, 0.3), Vector3(0, 0.33 - KNEE, 0), black, Vector3(1.05, 1, 1.05))   # baggy jogger
		for k in 4:   # wrapped shins (olive bands)
			p(knee, Y(0.066, 0.066, 0.03), Vector3(0, (0.14 + k * 0.04) - KNEE, 0), olive if k % 2 == 0 else wrap, Vector3.ONE, Vector3(0, 0, 6 if k % 2 == 0 else -6))
		# black sneakers with grey soles and a strap
		p(knee, Y(0.062, 0.068, 0.08), Vector3(0, 0.07 - KNEE, 0.005), black_d)
		p(knee, B(0.13, 0.035, 0.27), Vector3(0, 0.017 - KNEE, 0.04), sole)
		p(knee, S(0.068), Vector3(0, 0.05 - KNEE, 0.09), black_d, Vector3(0.95, 0.6, 1.15))
		p(knee, B(0.12, 0.02, 0.05), Vector3(0, 0.075 - KNEE, 0.1), navy_d)
		legs.append([hip, knee])

	# ---- upper body: black bodysuit, quilted navy crop vest, scarf with long tails, katana ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, Y(0.13, 0.15, 0.12), Vector3(0, 1.0 - o, 0), black, Vector3(1, 1, 0.78))        # bodysuit waist
	p(torso, S(0.165), Vector3(0, 1.2 - o, 0), black, Vector3(1.0, 0.95, 0.72))
	for s in [-1, 1]:   # vest halves, quilted lines, open zip in the middle
		p(torso, B(0.13, 0.22, 0.06), Vector3(s * 0.09, 1.26 - o, 0.092), navy, Vector3.ONE, Vector3(0, s * -12, 0))
		for k in 3:
			p(torso, B(0.12, 0.006, 0.062), Vector3(s * 0.09, 1.19 + k * 0.06 - o, 0.095), navy_d, Vector3.ONE, Vector3(0, s * -12, 0))
		p(torso, B(0.06, 0.18, 0.08), Vector3(s * 0.16, 1.32 - o, -0.01), navy)              # vest shoulders
		p(torso, B(0.012, 0.22, 0.012), Vector3(s * 0.035, 1.26 - o, 0.125), steel)           # zipper
	p(torso, B(0.3, 0.24, 0.07), Vector3(0, 1.25 - o, -0.1), navy)
	# scarf around the neck and two long torn tails blowing out to the sides
	p(torso, Y(0.1, 0.14, 0.11), Vector3(0, 1.45 - o, 0.0), scarf)
	p(torso, S(0.12), Vector3(0, 1.41 - o, 0.04), scarf, Vector3(1.25, 0.6, 1.05))
	for t in 2:   # two tails from the back of the neck, blowing out to the left
		var x0 := -0.04 - t * 0.05
		p(torso, B(0.075, 0.2, 0.012), Vector3(x0 - 0.04, 1.33 - o, -0.15 - t * 0.02), scarf, Vector3.ONE, Vector3(-12, 0, -25 - t * 10))
		p(torso, B(0.06, 0.2, 0.012), Vector3(x0 - 0.15 - t * 0.04, 1.18 - o, -0.18 - t * 0.02), scarf, Vector3.ONE, Vector3(-15, 0, -50 - t * 12))
		p(torso, B(0.045, 0.14, 0.012), Vector3(x0 - 0.28 - t * 0.07, 1.08 - o, -0.2 - t * 0.02), scarf, Vector3.ONE, Vector3(-15, 0, -70 - t * 10))
	# katana across the back: dark sheath, wrapped handle over the right shoulder, gold guard
	var kat := node(torso, Vector3(0, 1.2 - o, -0.14))
	kat.rotation_degrees = Vector3(0, 0, -35)
	p(kat, C(0.022, 0.7), Vector3(0, -0.06, 0), sheath)
	p(kat, Y(0.04, 0.04, 0.012), Vector3(0, 0.3, 0), gold)
	p(kat, C(0.017, 0.2), Vector3(0, 0.41, 0), black_d)
	for k in 4:
		p(kat, B(0.036, 0.01, 0.036), Vector3(0, 0.34 + k * 0.04, 0), gold, Vector3.ONE, Vector3(0, 45, 0))
	p(torso, B(0.04, 0.4, 0.015), Vector3(0.02, 1.22 - o, -0.125), olive, Vector3.ONE, Vector3(0, 0, 35))   # sheath strap

	# ---- arms: black sleeves with a skin gap, wrapped wrists, fingerless gloves; kunai + gun ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.215, 1.36 - o, 0))
		p(sh, S(0.07), Vector3(0, 0, 0), black, Vector3(1.05, 0.9, 1.0))
		p(sh, C(0.062, 0.14), Vector3(0, -0.06, 0), black)                                  # short sleeve
		p(sh, C(0.058, 0.08), Vector3(0, -0.16, 0), skin)                                    # bare band
		p(sh, C(0.06, 0.12), Vector3(0, -0.25, 0), black)                                    # arm sleeve
		var el := node(sh, Vector3(0, -0.28, 0))
		p(el, C(0.055, 0.16), Vector3(0, -0.07, 0), black)
		for k in 3:   # wrapped wrist
			p(el, Y(0.052, 0.052, 0.03), Vector3(0, -0.13 - k * 0.035, 0), wrap if k % 2 == 0 else olive, Vector3.ONE, Vector3(0, 0, 8))
		p(el, S(0.045), Vector3(0, -0.25, 0), black_d, Vector3(0.75, 1.15, 1.0))             # glove
		p(el, C(0.022, 0.06), Vector3(0, -0.31, 0.005), skin, Vector3(0.7, 1, 1.2))          # fingers
		if s < 0:   # kunai in the free hand
			p(el, B(0.014, 0.06, 0.012), Vector3(0, -0.3, 0.04), black_d)
			p(el, Y(0.0, 0.022, 0.12), Vector3(0, -0.4, 0.04), steel, Vector3(1, 1, 0.3), Vector3(180, 0, 0))
			p(el, Y(0.012, 0.012, 0.008), Vector3(0, -0.26, 0.04), steel, Vector3.ONE, Vector3(90, 0, 0))
		else:
			p(el, B(0.045, 0.32, 0.065), Vector3(-0.02, -0.38, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.075), Vector3(-0.02, -0.31, 0.075), gunm)
			p(el, Y(0.011, 0.011, 0.11), Vector3(-0.02, -0.58, 0.03), gunm)
			p(el, B(0.048, 0.03, 0.068), Vector3(-0.02, -0.46, 0.03), navy)
		arms.append([sh, el])

	# ---- head: brown eyes over a black face mask; hair = high messy ponytail + side bangs ----
	var head := node(torso, Vector3(0, 1.64 - o, 0.005))
	p(head, S(0.125), Vector3(0, -0.005, 0), skin, Vector3(0.9, 1.12, 0.98))
	var ez := 0.112
	for s in [-1, 1]:
		p(head, S(0.026), Vector3(s * 0.114, -0.005, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.043, 0.01, ez))
		p(eye, S(0.023), Vector3.ZERO, eyew, Vector3(1.25, 0.66, 0.45))
		p(eye, S(0.014), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.0068), Vector3(0, -0.001, 0.0135), ink, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.005, 0.016), eyew)
		p(eye, B(0.054, 0.009, 0.012), Vector3(s * 0.004, 0.014, 0.006), ink, Vector3.ONE, Vector3(0, 0, s * -14))   # sharp liner
		p(head, C(0.006, 0.05), Vector3(s * 0.045, 0.048, ez + 0.002), hairc, Vector3.ONE, Vector3(0, 0, s * 72))     # brow
	# black cloth mask over the nose and mouth, up to just under the eyes
	p(head, S(0.122), Vector3(0, -0.055, 0.012), black_d, Vector3(0.94, 0.6, 1.0))
	p(head, S(0.05), Vector3(0, -0.035, 0.105), black_d, Vector3(1.0, 0.8, 0.6))           # nose bump
	p(head, Y(0.118, 0.118, 0.012), Vector3(0, -0.012, 0.0), black_d, Vector3(0.95, 1, 1.0))
	# hair cap, swept back
	p(head, S(0.134), Vector3(0, 0.03, -0.02), hairc, Vector3(0.98, 0.95, 1.04))
	for s in [-1, 1]:
		# side bangs framing the face, down past the cheeks
		var bang := [Vector3(s * 0.05, 0.12, 0.09), Vector3(s * 0.1, 0.06, 0.085), Vector3(s * 0.118, -0.03, 0.07), Vector3(s * 0.112, -0.12, 0.05)]
		for i in bang.size() - 1:
			_strand(head, bang[i], bang[i + 1], 0.022 - i * 0.004, hairc)
		_strand(head, Vector3(s * 0.01, 0.135, 0.09), Vector3(s * 0.07, 0.105, 0.105), 0.016, hair_l)   # swept fringe above the brows
	# high messy ponytail tied at the top back of the head
	var tie := Vector3(0, 0.12, -0.1)
	p(head, S(0.05), tie, hairc, Vector3(1.1, 0.9, 1.0))
	p(head, Y(0.03, 0.03, 0.025), tie + Vector3(0, -0.01, -0.025), navy_d, Vector3.ONE, Vector3(70, 0, 0))
	# a thick bundle: up out of the tie, then falling down the back
	p(head, S(0.06), tie + Vector3(0, 0.06, -0.06), hairc, Vector3(1.1, 1.0, 1.2))
	for j in 5:
		var side := (j - 2) * 0.03
		var lock := [tie + Vector3(side * 0.5, 0.03, -0.02), tie + Vector3(side, 0.09, -0.08), tie + Vector3(side * 1.4, 0.04, -0.15),
				tie + Vector3(side * 1.6, -0.08, -0.19), tie + Vector3(side * 1.8, -0.2, -0.18), tie + Vector3(side * 2.4 + 0.01 * (j % 2), -0.3, -0.15)]
		for i in lock.size() - 1:
			_strand(head, lock[i], lock[i + 1], 0.045 - i * 0.007, hair_l if (i + j) % 4 == 1 else hairc)
	# the full core of the ponytail, so it reads as one thick tail
	var core := [tie + Vector3(0, 0.05, -0.04), tie + Vector3(0, 0.08, -0.1), tie + Vector3(0, 0.02, -0.16), tie + Vector3(0, -0.1, -0.19), tie + Vector3(0, -0.22, -0.17)]
	for i in core.size() - 1:
		_strand(head, core[i], core[i + 1], 0.062 - i * 0.008, hairc)
	# messy flicks out of the bundle
	for f in [[Vector3(0.05, 0.1, -0.1), Vector3(0.13, 0.13, -0.16)], [Vector3(-0.05, 0.08, -0.12), Vector3(-0.14, 0.06, -0.2)],
			[Vector3(0.04, -0.05, -0.18), Vector3(0.13, -0.12, -0.22)], [Vector3(-0.04, -0.12, -0.18), Vector3(-0.12, -0.2, -0.22)]]:
		_strand(head, tie + f[0], tie + f[1], 0.016, hairc)


## A smooth piece of hair from a to b (a capsule turned to point along the line).
func _strand(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var mi := p(parent, C(r, d.length() + r * 2.0), (a + b) / 2.0, m)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
