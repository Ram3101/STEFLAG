extends "res://scripts/kai_model.gd"
## KIFF 3D model (from the person's concept sheet): messy blond hair, short faded sides
## (person: keep this hairstyle), white scarf, navy suit with teal lines, harness, glowing
## water tank with hoses on the back, glowing arm bracers, knee pads, tall boots. Same joints as Kai.


func _init() -> void:
	super()
	name = "Kiff"


## A smooth piece from a to b (a capsule turned to point along the line).
func _strand(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var mi := p(parent, C(r, d.length() + r * 2.0), (a + b) / 2.0, m)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))


func _glow_mat(c: Color, alpha := 1.0) -> StandardMaterial3D:
	var m := _mat(Color(c.r, c.g, c.b, alpha), 0.15)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 1.4
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _build() -> void:
	var skin_c := Color(0.93, 0.74, 0.6)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.14), 0.6)
	var hair_c := Color(0.93, 0.8, 0.5)
	var hairc := _mat(hair_c, 0.55)
	var hair_l := _mat(hair_c.lightened(0.25), 0.55)
	var hair_d := _mat(hair_c.darkened(0.25), 0.55)
	var fade := _mat(skin_c.lerp(hair_c.darkened(0.3), 0.55), 0.8)   # short faded sides
	var navy := _mat(Color(0.13, 0.17, 0.3), 0.6)
	var navy_d := _mat(Color(0.09, 0.11, 0.2), 0.65)
	var teal := _mat(Color(0.2, 0.6, 0.78), 0.45)
	var pants := _mat(Color(0.14, 0.16, 0.24), 0.85)
	var strap := _mat(Color(0.12, 0.13, 0.15), 0.6)
	var pouch := _mat(Color(0.17, 0.2, 0.2), 0.75)
	var metal := _mat(Color(0.55, 0.6, 0.65), 0.35, 0.7)
	var boot := _mat(Color(0.2, 0.24, 0.3), 0.6)
	var glove := _mat(Color(0.08, 0.09, 0.11), 0.6)
	var scarf := _mat(Color(0.95, 0.96, 0.95), 0.8)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.25, 0.62, 0.72), 0.3)
	var black := _mat(Color(0.04, 0.04, 0.05), 0.4)
	var lip := _mat(Color(0.75, 0.5, 0.45), 0.5)
	var water := _glow_mat(Color(0.1, 0.55, 0.85))
	water.emission_energy_multiplier = 0.6
	var tank := _mat(Color(0.75, 0.92, 1.0, 0.35), 0.1)
	tank.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var gunm := _mat(Color(0.12, 0.12, 0.13), 0.45, 0.4)
	const HIP := 0.95
	const KNEE := 0.54

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), pants, Vector3(1.05, 0.62, 0.8))
	# belt with teal strap, buckle and pouches
	p(hips, Y(0.2, 0.2, 0.04), Vector3(0, 0.96 - HIP, 0), strap, Vector3(1.04, 1, 0.85))
	p(hips, Y(0.202, 0.202, 0.015), Vector3(0, 0.96 - HIP, 0), teal, Vector3(1.04, 1, 0.86))
	p(hips, B(0.06, 0.04, 0.02), Vector3(0, 0.96 - HIP, 0.17), metal)
	for ang in [-60.0, 60.0, 110.0, -110.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.2, 0.93 - HIP, cos(deg_to_rad(ang)) * 0.16)
		p(hips, B(0.07, 0.08, 0.05), bp, pouch, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))

	# ---- legs: dark pants, teal harness straps, knee pads, thigh pouches, tall boots ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.1, 0.44), Vector3(0, 0.74 - HIP, 0), pants)
		p(hip, Y(0.104, 0.104, 0.03), Vector3(0, 0.8 - HIP, 0), teal)   # harness leg loop
		p(hip, B(0.03, 0.2, 0.012), Vector3(s * -0.04, 0.86 - HIP, 0.1), teal, Vector3.ONE, Vector3(0, 0, s * 20))
		p(hip, B(0.06, 0.14, 0.09), Vector3(s * 0.105, 0.72 - HIP, 0.0), pouch)   # thigh pouch
		if s > 0:   # baton on the right leg
			p(hip, Y(0.014, 0.014, 0.3), Vector3(0.14, 0.62 - HIP, -0.02), black)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.082), Vector3(0, 0, 0.005), pants)
		p(knee, S(0.07), Vector3(0, 0.0, 0.06), navy, Vector3(1.0, 1.15, 0.6))   # knee pad
		p(knee, S(0.05), Vector3(0, 0.0, 0.085), teal, Vector3(1.0, 1.1, 0.4))
		p(knee, C(0.078, 0.3), Vector3(0, 0.4 - KNEE, 0), pants)
		p(knee, Y(0.082, 0.086, 0.26), Vector3(0, 0.18 - KNEE, 0), boot)          # tall boot
		for k in 3:   # boot straps
			p(knee, Y(0.087, 0.087, 0.018), Vector3(0, 0.15 + k * 0.07 - KNEE, 0), strap)
		p(knee, B(0.12, 0.05, 0.27), Vector3(0, 0.025 - KNEE, 0.045), strap)
		p(knee, S(0.072), Vector3(0, 0.075 - KNEE, 0.11), boot, Vector3(0.95, 0.65, 1.05))
		legs.append([hip, knee])

	# ---- upper body: navy suit with teal panels, harness, white scarf, water tank ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.1 - o, 0), navy, Vector3(1.08, 1.15, 0.8))
	p(torso, S(0.22), Vector3(0, 1.3 - o, 0), navy, Vector3(1.18, 1.0, 0.72))
	for s in [-1, 1]:   # chest plates with teal edges
		p(torso, B(0.13, 0.12, 0.04), Vector3(s * 0.075, 1.32 - o, 0.13), navy_d, Vector3.ONE, Vector3(-6, 0, s * -6))
		p(torso, B(0.13, 0.015, 0.045), Vector3(s * 0.075, 1.255 - o, 0.132), teal, Vector3.ONE, Vector3(-6, 0, s * -6))
		p(torso, B(0.035, 0.34, 0.012), Vector3(s * 0.15, 1.2 - o, 0.13), teal, Vector3.ONE, Vector3(0, 0, s * 8))   # side lines
		p(torso, B(0.04, 0.46, 0.014), Vector3(s * 0.09, 1.25 - o, 0.155), strap)   # harness straps
	for i in 2:   # ab panels
		p(torso, B(0.16, 0.06, 0.03), Vector3(0, 1.17 - i * 0.075 - o, 0.14), navy_d)
	p(torso, B(0.2, 0.03, 0.02), Vector3(0, 1.22 - o, 0.16), strap)   # chest strap
	p(torso, B(0.04, 0.03, 0.025), Vector3(0, 1.22 - o, 0.17), metal)
	p(torso, Y(0.07, 0.08, 0.08), Vector3(0, 1.5 - o, 0), skin)
	# white scarf around the neck, a knot hanging in front
	p(torso, Y(0.11, 0.15, 0.1), Vector3(0, 1.49 - o, 0.0), scarf, Vector3(1.05, 1, 1))
	p(torso, B(0.14, 0.12, 0.03), Vector3(0, 1.4 - o, 0.13), scarf, Vector3.ONE, Vector3(-15, 0, 0))
	p(torso, B(0.08, 0.06, 0.03), Vector3(0.03, 1.33 - o, 0.15), scarf, Vector3.ONE, Vector3(-10, 0, 25))
	# water tank on the back, with two glowing hoses
	p(torso, B(0.3, 0.38, 0.05), Vector3(0, 1.22 - o, -0.16), strap)   # back plate
	var tp := Vector3(0, 1.25 - o, -0.27)
	p(torso, C(0.1, 0.42), tp, tank)
	p(torso, C(0.075, 0.34), tp, water)
	p(torso, Y(0.07, 0.09, 0.04), tp + Vector3(0, 0.2, 0), metal)
	p(torso, Y(0.09, 0.07, 0.04), tp + Vector3(0, -0.2, 0), metal)
	for s in [-1, 1]:
		var hose := [tp + Vector3(s * 0.04, 0.22, 0), tp + Vector3(s * 0.14, 0.27, 0.0), tp + Vector3(s * 0.2, 0.15, 0.06),
				tp + Vector3(s * 0.22, -0.02, 0.12), tp + Vector3(s * 0.2, -0.12, 0.2)]
		for i in hose.size() - 1:
			_strand(torso, hose[i], hose[i + 1], 0.016, water)

	# ---- arms: short navy sleeves with teal pads, glowing bracers, fingerless gloves ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.27, 1.38 - o, 0))
		p(sh, S(0.095), Vector3(0, 0, 0), navy, Vector3(1.1, 0.95, 1.0))
		p(sh, S(0.08), Vector3(s * 0.035, -0.02, 0), teal, Vector3(0.6, 0.7, 0.9))   # shoulder pad
		p(sh, C(0.086, 0.2), Vector3(0, -0.08, 0), navy)
		p(sh, C(0.078, 0.2), Vector3(0, -0.2, 0), skin)
		p(sh, S(0.07), Vector3(0, -0.29, 0), skin)
		var el := node(sh, Vector3(0, -0.29, 0))
		p(el, C(0.066, 0.22), Vector3(0, -0.09, 0), skin)
		p(el, Y(0.072, 0.064, 0.15), Vector3(0, -0.15, 0), navy_d)   # bracer
		p(el, Y(0.074, 0.066, 0.02), Vector3(0, -0.1, 0), water)
		p(el, S(0.022), Vector3(s * 0.065, -0.15, 0.01), water)
		p(el, S(0.05), Vector3(0, -0.27, 0), glove, Vector3(0.72, 1.15, 1.0))
		p(el, C(0.03, 0.07), Vector3(0, -0.33, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s > 0:   # rifle
			p(el, B(0.05, 0.36, 0.07), Vector3(-0.02, -0.4, 0.03), gunm)
			p(el, B(0.03, 0.07, 0.08), Vector3(-0.02, -0.32, 0.08), teal)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.63, 0.03), gunm)
		arms.append([sh, el])

	# ---- head: teal eyes, smile, earpiece, messy blond hair with short faded sides ----
	var head := node(torso, Vector3(0, 1.69 - o, 0.005))
	p(head, S(0.135), Vector3(0, -0.002, 0), skin, Vector3(0.95, 1.14, 1.0))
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
	p(head, C(0.008, 0.05), Vector3(0, -0.075, ez - 0.004), lip, Vector3.ONE, Vector3(0, 0, 90))   # smile
	for s in [-1, 1]:
		p(head, S(0.008), Vector3(s * 0.026, -0.07, ez - 0.006), lip)
	# earpiece with a small mic on the right
	p(head, S(0.025), Vector3(0.132, -0.005, 0.0), black)
	_strand(head, Vector3(0.135, -0.02, 0.01), Vector3(0.09, -0.08, 0.1), 0.006, black)
	# hair: faded sides and back, messy spiky blond top swept up and a little to his left
	p(head, S(0.14), Vector3(0, 0.025, -0.012), fade, Vector3(0.99, 0.88, 1.02))
	p(head, S(0.135), Vector3(0, 0.075, 0.0), hairc, Vector3(0.98, 0.62, 1.04))
	p(head, S(0.1), Vector3(-0.01, 0.12, 0.04), hairc, Vector3(1.1, 0.6, 1.0))
	# soft spikes: [where it starts, which way it points, length, thickness]
	var spikes := [
		[Vector3(-0.06, 0.11, 0.09), Vector3(-0.35, 0.6, 0.75), 0.11, 0.04],
		[Vector3(-0.015, 0.12, 0.1), Vector3(-0.1, 0.75, 0.65), 0.12, 0.042],
		[Vector3(0.035, 0.12, 0.09), Vector3(0.2, 0.75, 0.6), 0.11, 0.04],
		[Vector3(0.08, 0.1, 0.06), Vector3(0.55, 0.6, 0.5), 0.09, 0.035],
		[Vector3(-0.08, 0.12, 0.02), Vector3(-0.5, 0.8, 0.2), 0.1, 0.04],
		[Vector3(-0.025, 0.15, 0.03), Vector3(-0.15, 1.0, 0.3), 0.1, 0.045],
		[Vector3(0.035, 0.15, 0.02), Vector3(0.25, 1.0, 0.2), 0.1, 0.045],
		[Vector3(0.09, 0.12, -0.01), Vector3(0.65, 0.7, 0.0), 0.08, 0.035],
		[Vector3(-0.07, 0.12, -0.06), Vector3(-0.45, 0.75, -0.45), 0.08, 0.036],
		[Vector3(0.0, 0.14, -0.06), Vector3(0.0, 0.8, -0.6), 0.08, 0.04],
		[Vector3(0.07, 0.12, -0.06), Vector3(0.45, 0.7, -0.5), 0.08, 0.036],
		[Vector3(-0.1, 0.09, 0.05), Vector3(-0.8, 0.4, 0.45), 0.07, 0.03],
	]
	var cols := [hairc, hair_l, hairc, hair_d]
	for i in spikes.size():
		_spike(head, spikes[i][0], spikes[i][1], spikes[i][2], spikes[i][3], cols[i % 4])
	# a lock falling over the forehead
	_spike(head, Vector3(0.0, 0.1, 0.12), Vector3(0.35, -0.6, 0.7), 0.07, 0.022, hair_l)


## A soft cone of hair from base, pointing along dir (thick at the root, thin at the tip).
func _spike(parent: Node3D, base: Vector3, dir: Vector3, length: float, r: float, m: Material) -> void:
	var d := dir.normalized()
	var mi := p(parent, Y(r * 0.12, r, length), base + d * length * 0.5, m)
	mi.basis = Basis(Quaternion(Vector3.UP, d))
	p(parent, S(r), base, m)
