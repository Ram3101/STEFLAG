extends "res://scripts/kiff_model.gd"
## VEX 3D model, from the person's concept sheet: messy black hair with a teal streak
## (person: keep this hairstyle), cyan visor and headphones, dark hoodie with grey sleeves and
## teal lines, olive plate carrier with pouches, radio backpack with two antennas, a hand radio
## on a teal cable, wrist screen, glowing teal belt device and cells, black cargo pants with
## olive straps, knee pads, black combat boots. Same joints as Kai.


func _init() -> void:
	super()
	name = "Vex"


func _build() -> void:
	var skin_c := Color(0.86, 0.68, 0.56)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.15), 0.6)
	var hairc := _mat(Color(0.08, 0.08, 0.1), 0.5)
	var hair_l := _mat(Color(0.14, 0.14, 0.17), 0.5)
	var teal_h := _mat(Color(0.2, 0.5, 0.52), 0.5)      # teal streak in the hair
	var hood := _mat(Color(0.13, 0.15, 0.19), 0.85)      # dark navy hoodie
	var hood_d := _mat(Color(0.09, 0.1, 0.13), 0.85)
	var sleeve := _mat(Color(0.42, 0.44, 0.47), 0.7)      # grey sleeves
	var pants := _mat(Color(0.1, 0.11, 0.13), 0.9)
	var olive := _mat(Color(0.24, 0.27, 0.2), 0.85)
	var olive_d := _mat(Color(0.17, 0.19, 0.14), 0.85)
	var buckle := _mat(Color(0.2, 0.2, 0.2), 0.4, 0.5)
	var boot := _mat(Color(0.14, 0.14, 0.15), 0.65)
	var boot_d := _mat(Color(0.07, 0.07, 0.08), 0.7)
	var pad := _mat(Color(0.2, 0.21, 0.22), 0.5, 0.2)
	var glove := _mat(Color(0.1, 0.1, 0.11), 0.6)
	var dev := _mat(Color(0.2, 0.22, 0.25), 0.4, 0.5)    # radios, screens
	var cell := _mat(Color(0.5, 0.48, 0.4), 0.4, 0.6)
	var teal := StandardMaterial3D.new()
	teal.albedo_color = Color(0.1, 0.7, 0.72)
	teal.emission_enabled = true
	teal.emission = Color(0.0, 0.45, 0.48)
	teal.emission_energy_multiplier = 1.0
	var visor := StandardMaterial3D.new()
	visor.albedo_color = Color(0.35, 0.95, 1.0, 0.75)
	visor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	visor.emission_enabled = true
	visor.emission = Color(0.1, 0.7, 0.8)
	visor.emission_energy_multiplier = 0.8
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.25, 0.3, 0.32), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.66, 0.46, 0.4), 0.5)
	var gunm := _mat(Color(0.14, 0.14, 0.16), 0.45, 0.4)
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.185), Vector3(0, -0.02, 0), pants, Vector3(1.04, 0.62, 0.8))
	p(hips, Y(0.188, 0.188, 0.05), Vector3(0, 0.95 - HIP, 0), olive_d, Vector3(1.03, 1, 0.83))   # belt
	p(hips, B(0.08, 0.05, 0.02), Vector3(0, 0.95 - HIP, 0.155), buckle)
	# glowing round device on the belt (left) and battery cells (right)
	p(hips, Y(0.05, 0.05, 0.03), Vector3(-0.11, 0.93 - HIP, 0.15), dev, Vector3.ONE, Vector3(90, 0, 0))
	p(hips, Y(0.032, 0.032, 0.034), Vector3(-0.11, 0.93 - HIP, 0.152), teal, Vector3.ONE, Vector3(90, 0, 0))
	for k in 2:
		var cp := Vector3(0.1 + k * 0.045, 0.93 - HIP, 0.15)
		p(hips, Y(0.018, 0.018, 0.08), cp, cell)
		p(hips, B(0.012, 0.03, 0.004), cp + Vector3(0, 0, 0.018), teal)
	for ang in [-110.0, 150.0, 210.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.19, 0.93 - HIP, cos(deg_to_rad(ang)) * 0.155)
		p(hips, B(0.075, 0.085, 0.05), bp, olive, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))

	# ---- legs ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.11, 0, 0))
		p(hip, C(0.1, 0.45), Vector3(0, 0.72 - HIP, 0), pants)
		p(hip, B(0.045, 0.14, 0.11), Vector3(s * 0.1, 0.64 - HIP, 0.01), hood_d)   # cargo pocket
		p(hip, Y(0.104, 0.104, 0.028), Vector3(0, 0.6 - HIP, 0), olive_d)          # thigh straps
		p(hip, Y(0.102, 0.102, 0.024), Vector3(0, 0.74 - HIP, 0), olive_d)
		p(hip, B(0.06, 0.16, 0.09), Vector3(s * 0.115, 0.66 - HIP, 0.02), olive)   # thigh pouch
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.084), Vector3(0, 0, 0.005), pants)
		p(knee, S(0.078), Vector3(0, 0.0, 0.06), pad, Vector3(1.0, 1.15, 0.6))   # knee pad
		p(knee, C(0.076, 0.34), Vector3(0, 0.36 - KNEE, 0), pants)
		p(knee, Y(0.078, 0.082, 0.24), Vector3(0, 0.2 - KNEE, 0), boot)          # tall boots
		for k in 4:
			p(knee, B(0.06, 0.006, 0.01), Vector3(0, 0.13 + k * 0.045 - KNEE, 0.079), boot_d)
		p(knee, B(0.125, 0.045, 0.28), Vector3(0, 0.02 - KNEE, 0.045), boot_d)
		p(knee, S(0.075), Vector3(0, 0.07 - KNEE, 0.11), boot, Vector3(0.95, 0.65, 1.05))
		p(knee, S(0.08), Vector3(0, 0.085 - KNEE, 0.02), boot, Vector3(0.95, 0.85, 1.45))
		legs.append([hip, knee])

	# ---- upper body: hoodie + olive plate carrier ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.17), Vector3(0, 1.06 - o, 0), hood, Vector3(1.06, 1.15, 0.8))
	p(torso, S(0.205), Vector3(0, 1.26 - o, 0), hood, Vector3(1.14, 1.0, 0.72))
	p(torso, B(0.012, 0.2, 0.006), Vector3(0, 1.0 - o, 0.135), teal)          # teal zip line
	p(torso, Y(0.2, 0.2, 0.34), Vector3(0, 1.21 - o, 0), olive, Vector3(1.03, 1, 0.8))
	p(torso, B(0.34, 0.33, 0.06), Vector3(0, 1.24 - o, 0.125), olive)
	p(torso, B(0.34, 0.33, 0.06), Vector3(0, 1.24 - o, -0.125), olive)
	for s in [-1, 1]:
		p(torso, B(0.07, 0.045, 0.27), Vector3(s * 0.12, 1.43 - o, 0), olive_d)
	p(torso, B(0.07, 0.04, 0.006), Vector3(0, 1.34 - o, 0.157), teal)        # triangle badge
	for i in 3:
		p(torso, B(0.085, 0.12, 0.05), Vector3(-0.1 + i * 0.1, 1.12 - o, 0.17), olive)
		p(torso, B(0.088, 0.03, 0.054), Vector3(-0.1 + i * 0.1, 1.18 - o, 0.172), olive_d)
	p(torso, B(0.04, 0.06, 0.03), Vector3(0.11, 1.33 - o, 0.16), dev)         # chest radio
	p(torso, B(0.02, 0.02, 0.004), Vector3(0.11, 1.34 - o, 0.176), teal)
	# hood folded at the neck
	p(torso, S(0.11), Vector3(0, 1.46 - o, -0.05), hood, Vector3(1.4, 0.6, 1.1))
	p(torso, Y(0.07, 0.078, 0.08), Vector3(0, 1.48 - o, 0.0), hood_d)
	p(torso, Y(0.062, 0.068, 0.1), Vector3(0, 1.51 - o, 0), skin)
	for s in [-1, 1]:
		p(torso, B(0.008, 0.14, 0.006), Vector3(s * 0.04, 1.42 - o, 0.1), teal)   # teal hoodie lines
	# radio backpack with two antennas
	var pack := node(torso, Vector3(0, 1.26 - o, -0.19))
	p(pack, B(0.3, 0.34, 0.12), Vector3.ZERO, dev)
	p(pack, B(0.26, 0.12, 0.02), Vector3(0, 0.05, -0.065), olive_d)
	p(pack, B(0.14, 0.02, 0.006), Vector3(0, 0.06, -0.078), teal)
	p(pack, B(0.08, 0.1, 0.06), Vector3(-0.17, -0.05, 0), olive)
	p(pack, Y(0.006, 0.01, 0.42), Vector3(0.1, 0.38, 0), black)
	p(pack, Y(0.005, 0.008, 0.3), Vector3(0.05, 0.32, 0), black)

	# ---- arms (pivot at the shoulder, elbow below); right hand holds the gun, left the radio ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.25, 1.37 - o, 0))
		p(sh, S(0.084), Vector3(s * -0.01, 0, 0), sleeve, Vector3(1.1, 0.95, 1.0))
		p(sh, C(0.074, 0.34), Vector3(0, -0.15, 0), sleeve)
		p(sh, B(0.012, 0.18, 0.006), Vector3(s * 0.072, -0.14, 0), teal)        # teal stripe
		p(sh, B(0.06, 0.08, 0.03), Vector3(s * 0.06, -0.08, 0.02), hood_d)      # sleeve pocket
		p(sh, S(0.068), Vector3(0, -0.3, 0), sleeve)
		var el := node(sh, Vector3(0, -0.3, 0))
		p(el, C(0.064, 0.2), Vector3(0, -0.08, 0), sleeve)
		p(el, Y(0.066, 0.062, 0.05), Vector3(0, -0.17, 0), hood_d)              # cuff
		p(el, S(0.047), Vector3(0, -0.25, 0), glove, Vector3(0.75, 1.15, 1.0))  # fingerless glove
		p(el, C(0.028, 0.06), Vector3(0, -0.3, 0.005), skin, Vector3(0.7, 1, 1.2))
		if s > 0:   # wrist screen + gun
			p(el, B(0.03, 0.08, 0.06), Vector3(0.06, -0.12, 0.0), dev)
			p(el, B(0.005, 0.06, 0.045), Vector3(0.077, -0.12, 0.0), teal)
			p(el, B(0.05, 0.34, 0.07), Vector3(-0.02, -0.4, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.08), Vector3(-0.02, -0.33, 0.08), gunm)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.62, 0.03), gunm)
			p(el, B(0.052, 0.03, 0.072), Vector3(-0.02, -0.48, 0.03), teal)
		else:       # hand radio
			p(el, B(0.05, 0.12, 0.035), Vector3(0, -0.32, 0.04), dev)
			p(el, B(0.035, 0.04, 0.004), Vector3(0, -0.3, 0.059), teal)
			p(el, Y(0.004, 0.006, 0.09), Vector3(0.015, -0.21, 0.04), black)
		arms.append([sh, el])
	# teal cable from the backpack to the left hand
	var start := Vector3(-0.15, 1.18 - o, -0.2)
	var prev := start
	var mid := Vector3(-0.3, 1.0 - o, -0.05)
	var end := Vector3(-0.29, 0.86 - o, 0.06)
	for k in range(1, 7):
		var t := k / 6.0
		var q := start.lerp(mid, t).lerp(mid.lerp(end, t), t)
		_cable(torso, prev, q, 0.01, teal)
		prev = q

	# ---- head: calm face, cyan visor, headphones ----
	var head := node(torso, Vector3(0, 1.675 - o, 0.005))
	p(head, S(0.133), Vector3(0, -0.002, 0), skin, Vector3(0.94, 1.15, 1.0))
	var ez := 0.12
	for s in [-1, 1]:
		var eye := node(head, Vector3(s * 0.045, 0.012, ez))
		p(eye, S(0.021), Vector3.ZERO, white, Vector3(1.2, 0.65, 0.45))
		p(eye, S(0.013), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.006), Vector3(0, -0.001, 0.013), black, Vector3(1, 1, 0.4))
		p(head, C(0.009, 0.06), Vector3(s * 0.048, 0.045, ez + 0.004), hairc, Vector3.ONE, Vector3(0, 0, s * 98))
		# headphones
		p(head, Y(0.045, 0.045, 0.035), Vector3(s * 0.13, 0.0, -0.005), dev, Vector3.ONE, Vector3(0, 0, 90))
		p(head, Y(0.028, 0.028, 0.006), Vector3(s * 0.15, 0.0, -0.005), teal, Vector3.ONE, Vector3(0, 0, 90))
	p(head, S(0.022), Vector3(0, -0.026, ez + 0.012), skin_dark, Vector3(0.85, 1.15, 1.0))
	p(head, C(0.007, 0.042), Vector3(0, -0.076, ez - 0.002), lip, Vector3.ONE, Vector3(0, 0, 90))
	# visor across the eyes
	p(head, B(0.23, 0.045, 0.02), Vector3(0, 0.012, 0.128), visor)
	for s in [-1, 1]:
		p(head, B(0.02, 0.03, 0.11), Vector3(s * 0.12, 0.012, 0.075), dev)
	# hair: messy black, thick on top, locks over the forehead, a teal streak on the right side
	p(head, S(0.14), Vector3(0, 0.03, -0.014), hairc, Vector3(0.98, 0.9, 1.03))
	p(head, S(0.13), Vector3(0, 0.085, 0.0), hairc, Vector3(1.02, 0.66, 1.06))
	p(head, S(0.1), Vector3(-0.01, 0.13, 0.02), hair_l, Vector3(1.1, 0.55, 1.0))
	var locks := [
		[Vector3(-0.06, 0.12, 0.085), Vector3(-0.15, -0.55, 0.75), 0.11, 0.036],
		[Vector3(-0.015, 0.13, 0.09), Vector3(0.05, -0.6, 0.75), 0.12, 0.038],
		[Vector3(0.035, 0.12, 0.09), Vector3(0.35, -0.55, 0.6), 0.1, 0.034],
		[Vector3(0.085, 0.1, 0.075), Vector3(0.6, -0.65, 0.35), 0.09, 0.032],
		[Vector3(-0.09, 0.1, 0.07), Vector3(-0.6, -0.6, 0.4), 0.08, 0.03],
		[Vector3(-0.04, 0.15, 0.03), Vector3(-0.35, 0.5, 0.8), 0.085, 0.046],
		[Vector3(0.02, 0.155, 0.01), Vector3(0.3, 0.55, 0.75), 0.085, 0.048],
		[Vector3(0.07, 0.14, 0.0), Vector3(0.85, 0.4, 0.3), 0.07, 0.042],
		[Vector3(-0.09, 0.13, -0.01), Vector3(-0.9, 0.35, 0.1), 0.07, 0.042],
		[Vector3(-0.03, 0.15, -0.06), Vector3(-0.35, 0.45, -0.85), 0.075, 0.045],
		[Vector3(0.04, 0.145, -0.07), Vector3(0.35, 0.4, -0.85), 0.075, 0.045],
		[Vector3(0.0, 0.05, -0.12), Vector3(0.0, -0.6, -0.8), 0.07, 0.035],
		[Vector3(-0.1, 0.06, -0.06), Vector3(-0.6, -0.5, -0.6), 0.06, 0.03],
		[Vector3(0.1, 0.06, -0.06), Vector3(0.6, -0.5, -0.6), 0.06, 0.03],
		[Vector3(-0.115, 0.05, 0.03), Vector3(-0.4, -0.85, 0.3), 0.06, 0.026],
		[Vector3(0.115, 0.07, 0.04), Vector3(0.5, -0.8, 0.35), 0.075, 0.03],
	]
	var cols := [hairc, hair_l, hairc, teal_h, hairc, hair_l, hairc, hairc, hairc, hair_l, hairc, hairc, hairc, hairc, hairc, teal_h]
	for i in locks.size():
		_lock(head, locks[i][0], locks[i][1], locks[i][2] * 1.4, locks[i][3] * 1.2, cols[i])


## A cable piece from a to b inside parent.
func _cable(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var rot := Quaternion(Vector3.UP, d.normalized()).get_euler() * (180.0 / PI)
	p(parent, Y(r, r, d.length() + r), (a + b) * 0.5, m, Vector3.ONE, rot)


## A soft lock of hair: a flattened cone that starts inside the hair cap.
func _lock(parent: Node3D, base: Vector3, dir: Vector3, length: float, r: float, m: Material) -> void:
	var d := dir.normalized()
	var start := base - d * r * 0.3
	var mi := p(parent, Y(r * 0.15, r, length), start + d * length * 0.5, m, Vector3(1.0, 1.0, 0.6))
	mi.basis = Basis(Quaternion(Vector3.UP, d)) * Basis.from_scale(Vector3(1.0, 1.0, 0.6))
