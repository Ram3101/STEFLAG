extends "res://scripts/kai_model.gd"
## REX 3D model (from the person's concept sheet): long orange hair with a half-up bun
## (person: keep this hairstyle), stubble, bronze shoulder armor, dark chest plate, cream cape
## with red trim, red sash with ammo belts, brown cargo pants, lace-up boots. Same joints as Kai.


func _init() -> void:
	super()
	name = "Rex"


## A smooth piece of hair from a to b (a capsule turned to point along the line).
func _strand(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var mi := p(parent, C(r, d.length() + r * 2.0), (a + b) / 2.0, m)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))


func _build() -> void:
	var skin_c := Color(0.88, 0.66, 0.52)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.14), 0.6)
	var stubble := _mat(skin_c.lerp(Color(0.6, 0.3, 0.12), 0.45), 0.8)
	var hair_c := Color(0.85, 0.38, 0.12)
	var hairc := _mat(hair_c, 0.55)
	var hair_l := _mat(hair_c.lightened(0.15), 0.55)
	var hair_d := _mat(hair_c.darkened(0.2), 0.55)
	var pants := _mat(Color(0.24, 0.19, 0.14), 0.85)
	var pants_d := _mat(Color(0.17, 0.13, 0.1), 0.85)
	var leather := _mat(Color(0.33, 0.22, 0.14), 0.7)
	var leather_d := _mat(Color(0.22, 0.15, 0.1), 0.7)
	var bronze := _mat(Color(0.62, 0.45, 0.22), 0.4, 0.6)
	var bronze_d := _mat(Color(0.42, 0.3, 0.15), 0.45, 0.5)
	var plate := _mat(Color(0.14, 0.14, 0.15), 0.5, 0.3)
	var cream := _mat(Color(0.93, 0.89, 0.78), 0.8)
	var red := _mat(Color(0.62, 0.14, 0.12), 0.7)
	var olive := _mat(Color(0.3, 0.32, 0.2), 0.75)
	var brass := _mat(Color(0.8, 0.62, 0.25), 0.35, 0.7)
	var black := _mat(Color(0.04, 0.04, 0.05), 0.4)
	var glove := _mat(Color(0.12, 0.1, 0.09), 0.6)
	var gem := _mat(Color(1.0, 0.65, 0.15), 0.2)
	gem.emission_enabled = true
	gem.emission = Color(1.0, 0.55, 0.1)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.3, 0.42, 0.35), 0.3)
	var lip := _mat(Color(0.66, 0.42, 0.36), 0.5)
	var gunm := _mat(Color(0.12, 0.12, 0.13), 0.45, 0.4)
	const HIP := 0.95
	const KNEE := 0.54

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), pants, Vector3(1.05, 0.62, 0.8))
	# red sash, belt, ammo belt, olive pouches
	p(hips, Y(0.198, 0.19, 0.08), Vector3(0, 1.0 - HIP, 0), red, Vector3(1.03, 1, 0.84))
	p(hips, B(0.1, 0.12, 0.02), Vector3(0.1, 0.93 - HIP, 0.16), red, Vector3.ONE, Vector3(0, 0, 12))
	p(hips, Y(0.2, 0.2, 0.035), Vector3(0, 0.95 - HIP, 0), leather_d, Vector3(1.04, 1, 0.85))
	p(hips, B(0.07, 0.045, 0.02), Vector3(0, 0.95 - HIP, 0.165), brass)
	for i in 9:   # bullets on the ammo belt (front, slanted)
		p(hips, Y(0.008, 0.008, 0.045), Vector3(-0.15 + i * 0.03, 0.9 - HIP + i * 0.006, 0.165), brass)
	for ang in [-70.0, 50.0, 80.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.19, 0.95 - HIP, cos(deg_to_rad(ang)) * 0.16)
		p(hips, B(0.07, 0.08, 0.05), bp, olive, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))

	# ---- legs ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.1, 0.44), Vector3(0, 0.74 - HIP, 0), pants)
		p(hip, Y(0.104, 0.104, 0.025), Vector3(0, 0.8 - HIP, 0), leather_d)   # thigh straps
		p(hip, Y(0.102, 0.102, 0.025), Vector3(0, 0.7 - HIP, 0), leather_d)
		p(hip, B(0.05, 0.15, 0.1), Vector3(s * 0.1, 0.7 - HIP, 0.0), pants_d)  # cargo pocket
		if s > 0:   # holster
			p(hip, B(0.05, 0.18, 0.09), Vector3(0.12, 0.76 - HIP, 0.02), leather)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.082), Vector3(0, 0, 0.005), pants)
		p(knee, S(0.068), Vector3(0, 0.0, 0.06), leather_d, Vector3(1.0, 1.15, 0.6))   # knee pad
		p(knee, C(0.078, 0.3), Vector3(0, 0.4 - KNEE, 0), pants)
		p(knee, Y(0.08, 0.084, 0.24), Vector3(0, 0.19 - KNEE, 0), leather)              # tall boot
		for k in 3:   # cross-strapped wraps
			p(knee, Y(0.085, 0.085, 0.015), Vector3(0, 0.24 + k * 0.045 - KNEE, 0), leather_d, Vector3.ONE, Vector3(12 if k % 2 else -12, 0, 0))
		p(knee, B(0.12, 0.045, 0.27), Vector3(0, 0.022 - KNEE, 0.045), leather_d)
		p(knee, S(0.072), Vector3(0, 0.075 - KNEE, 0.11), leather, Vector3(0.95, 0.65, 1.05))
		for k in 3:
			p(knee, B(0.07, 0.006, 0.01), Vector3(0, 0.12 + k * 0.035 - KNEE, 0.085), black)
		legs.append([hip, knee])

	# ---- upper body: dark shirt, chest armor, bronze plates, cape ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.1 - o, 0), plate, Vector3(1.08, 1.15, 0.8))
	p(torso, S(0.22), Vector3(0, 1.3 - o, 0), plate, Vector3(1.18, 1.0, 0.72))
	p(torso, B(0.32, 0.16, 0.06), Vector3(0, 1.32 - o, 0.12), bronze, Vector3.ONE, Vector3(-6, 0, 0))   # upper chest plate
	for i in 2:   # ab plates
		for s in [-1, 1]:
			p(torso, B(0.11, 0.06, 0.04), Vector3(s * 0.065, 1.18 - i * 0.07 - o, 0.135), plate)
	p(torso, B(0.04, 0.42, 0.012), Vector3(0, 1.22 - o, 0.155), leather_d, Vector3.ONE, Vector3(0, 0, 38))   # cross strap
	p(torso, Y(0.07, 0.08, 0.08), Vector3(0, 1.5 - o, 0), skin)
	# cape: wraps the shoulders like a scarf, hangs down the back and over the left side
	p(torso, Y(0.17, 0.25, 0.1), Vector3(0, 1.47 - o, -0.01), cream, Vector3(1.0, 1, 0.82))
	p(torso, Y(0.172, 0.252, 0.015), Vector3(0, 1.425 - o, -0.01), red, Vector3(1.0, 1, 0.83))
	p(torso, B(0.36, 0.6, 0.02), Vector3(0, 1.15 - o, -0.19), cream, Vector3.ONE, Vector3(8, 0, 0))
	p(torso, B(0.362, 0.03, 0.022), Vector3(0, 0.88 - o, -0.15), red, Vector3.ONE, Vector3(8, 0, 0))
	p(torso, B(0.02, 0.5, 0.18), Vector3(-0.3, 1.15 - o, -0.03), cream, Vector3.ONE, Vector3(0, 0, -4))
	p(torso, Y(0.035, 0.035, 0.015), Vector3(-0.16, 1.42 - o, 0.16), bronze, Vector3.ONE, Vector3(80, 0, 0))   # brooch

	# ---- arms: bare, black arm bands, bronze pauldrons and bracers (glowing gem) ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.27, 1.38 - o, 0))
		p(sh, S(0.09), Vector3(0, 0, 0), skin, Vector3(1.1, 0.95, 1.0))
		p(sh, S(0.105), Vector3(s * 0.02, 0.02, 0), bronze, Vector3(1.05, 0.75, 1.1))   # pauldron
		p(sh, S(0.1), Vector3(s * 0.035, -0.035, 0), bronze_d, Vector3(1.0, 0.55, 1.05))
		p(sh, C(0.082, 0.32), Vector3(0, -0.15, 0), skin)
		p(sh, Y(0.084, 0.084, 0.04), Vector3(0, -0.13, 0), black)
		p(sh, S(0.07), Vector3(0, -0.29, 0), skin)
		var el := node(sh, Vector3(0, -0.29, 0))
		p(el, C(0.068, 0.22), Vector3(0, -0.09, 0), skin)
		p(el, Y(0.07, 0.062, 0.14), Vector3(0, -0.15, 0), bronze)   # bracer
		p(el, S(0.018), Vector3(s * 0.06, -0.15, 0.02), gem)
		p(el, S(0.048), Vector3(0, -0.27, 0), glove, Vector3(0.7, 1.15, 1.0))
		p(el, C(0.03, 0.08), Vector3(0, -0.33, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s > 0:   # rifle with bronze parts
			p(el, B(0.05, 0.36, 0.07), Vector3(-0.02, -0.4, 0.03), gunm)
			p(el, B(0.03, 0.07, 0.08), Vector3(-0.02, -0.32, 0.08), bronze)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.63, 0.03), gunm)
			p(el, B(0.052, 0.03, 0.072), Vector3(-0.02, -0.5, 0.03), bronze)
		arms.append([sh, el])

	# ---- head: green eyes, stubble, long orange hair with a half-up bun ----
	var head := node(torso, Vector3(0, 1.69 - o, 0.005))
	p(head, S(0.135), Vector3(0, -0.002, 0), skin, Vector3(0.95, 1.14, 1.0))
	p(head, S(0.12), Vector3(0, -0.055, 0.02), stubble, Vector3(0.98, 0.72, 0.98))   # beard stubble
	p(head, S(0.13), Vector3(0, 0.0, 0.0), skin, Vector3(0.94, 0.9, 1.0))             # cheeks over it
	var ez := 0.122
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.128, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.047, 0.01, ez))
		p(eye, S(0.023), Vector3.ZERO, white, Vector3(1.15, 0.75, 0.45))
		p(eye, S(0.014), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.007), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.006, 0.016), white)
		p(head, C(0.009, 0.06), Vector3(s * 0.05, 0.045, ez + 0.004), hair_d, Vector3.ONE, Vector3(0, 0, s * 98))   # brows
	p(head, S(0.022), Vector3(0, -0.028, ez + 0.012), skin_dark, Vector3(0.9, 1.1, 1.0))
	p(head, C(0.007, 0.04), Vector3(0, -0.078, ez - 0.004), lip, Vector3.ONE, Vector3(0, 0, 90))
	p(head, C(0.012, 0.07), Vector3(0, -0.06, ez - 0.006), stubble, Vector3(1, 1, 0.6), Vector3(0, 0, 90))   # mustache shadow
	# hair: swept back from the forehead, bun on top, long waves past the shoulders
	p(head, S(0.142), Vector3(0, 0.04, -0.03), hairc, Vector3(0.98, 0.92, 1.04))
	for s in [-1, 1]:
		p(head, S(0.06), Vector3(s * 0.06, 0.09, 0.07), hairc, Vector3(1.1, 0.6, 1.0), Vector3(30, 0, s * 18))
	p(head, Y(0.03, 0.03, 0.025), Vector3(0, 0.16, -0.04), leather_d)   # tie
	p(head, S(0.058), Vector3(0, 0.205, -0.04), hairc, Vector3(1.0, 0.85, 1.0))    # top bun
	p(head, S(0.035), Vector3(0.02, 0.25, -0.05), hair_l, Vector3(1, 0.8, 1))
	for s in [-1, 1]:
		var side := [Vector3(s * 0.12, 0.06, 0.03), Vector3(s * 0.135, -0.05, 0.01), Vector3(s * 0.14, -0.16, -0.01),
				Vector3(s * 0.15, -0.27, -0.03), Vector3(s * 0.14, -0.34, -0.05)]
		for i in side.size() - 1:   # long locks down to the shoulders
			_strand(head, side[i], side[i + 1], 0.034 - i * 0.004, hairc if i % 2 == 0 else hair_l)
	for k in 5:   # long hair down the back
		var x := -0.1 + k * 0.05
		var back := [Vector3(x, 0.08, -0.12), Vector3(x * 1.1, -0.05, -0.15), Vector3(x * 1.15, -0.18, -0.17),
				Vector3(x * 1.1 + 0.01 * sin(k), -0.3, -0.18), Vector3(x, -0.38, -0.18)]
		for i in back.size() - 1:
			_strand(head, back[i], back[i + 1], 0.034 - i * 0.004, hairc if (i + k) % 2 == 0 else hair_d)
