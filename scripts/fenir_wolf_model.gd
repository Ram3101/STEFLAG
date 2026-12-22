extends "res://scripts/kiff_model.gd"
## FENIR in APEX WOLF form, from the person's concept sheet: a big grey werewolf with heavy
## muscles, shaggy mane, wolf head with glowing red eyes and bared teeth, long claws, a bushy
## tail, torn olive cargo pants with a belt, pouches and knee pads, bare wolf feet.
## Same joints as Kai (so the same walk / run animation works); view3d draws it bigger.


func _init() -> void:
	super()
	name = "FenirWolf"


func _build() -> void:
	var fur := _mat(Color(0.42, 0.42, 0.44), 1.0)
	var fur_l := _mat(Color(0.6, 0.6, 0.61), 1.0)
	var fur_d := _mat(Color(0.28, 0.28, 0.3), 1.0)
	var skin := _mat(Color(0.5, 0.49, 0.5), 0.85)   # short fur on the muscles
	var pants := _mat(Color(0.25, 0.26, 0.19), 0.85)
	var olive := _mat(Color(0.32, 0.31, 0.21), 0.8)
	var strap := _mat(Color(0.26, 0.24, 0.17), 0.65)
	var metal := _mat(Color(0.55, 0.56, 0.58), 0.35, 0.7)
	var pad := _mat(Color(0.16, 0.16, 0.14), 0.5)
	var claw := _mat(Color(0.12, 0.11, 0.11), 0.3)
	var nose := _mat(Color(0.06, 0.06, 0.07), 0.3)
	var mouth := _mat(Color(0.45, 0.1, 0.12), 0.6)
	var tooth := _mat(Color(0.95, 0.93, 0.85), 0.3)
	var scar := _mat(Color(0.6, 0.2, 0.2), 0.7)
	var eye := _glow_mat(Color(1.0, 0.2, 0.02))
	eye.emission_energy_multiplier = 0.6
	const HIP := 1.0
	const KNEE := 0.58

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.22), Vector3(0, -0.02, 0), pants, Vector3(1.05, 0.62, 0.8))
	p(hips, Y(0.23, 0.23, 0.055), Vector3(0, 1.02 - HIP, 0), olive, Vector3(1.05, 1, 0.86))
	p(hips, B(0.07, 0.055, 0.02), Vector3(0, 1.02 - HIP, 0.2), metal)
	for s in [-1, 1]:
		p(hips, B(0.09, 0.14, 0.06), Vector3(s * 0.22, 0.92 - HIP, 0.04), olive, Vector3.ONE, Vector3(0, s * 70, 0))
	# bushy tail
	var tail := node(hips, Vector3(0, -0.02, -0.19), Vector3(55, 0, 0))
	for k in 6:
		var tm: Material = fur if k < 4 else fur_l
		p(tail, S(0.075 + k * 0.012 - (0.035 * maxf(k - 3, 0))), Vector3(0, -k * 0.09, -k * 0.03), tm, Vector3(1.0, 1.5, 1.0))
	# ---- legs: torn cargo pants to below the knee, then fur and wolf feet with claws ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.135, 0, 0))
		p(hip, C(0.125, 0.48), Vector3(0, 0.78 - HIP, 0), pants)
		p(hip, B(0.08, 0.14, 0.1), Vector3(s * 0.13, 0.74 - HIP, 0.01), olive)   # leg pouch
		p(hip, Y(0.13, 0.13, 0.03), Vector3(0, 0.7 - HIP, 0), strap)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.1), Vector3(0, 0, 0.005), pants)
		p(knee, S(0.085), Vector3(0, 0.0, 0.07), pad, Vector3(1.1, 1.15, 0.7))
		for k in 5:   # torn cloth edge
			p(knee, B(0.05, 0.07, 0.03), Vector3(sin(k * 1.3) * 0.08, -0.1, cos(k * 1.3) * 0.08), pants, Vector3.ONE, Vector3(0, k * 72, 10))
		p(knee, C(0.085, 0.58), Vector3(0, 0.3 - KNEE, -0.02), fur)
		for k in 3:
			p(knee, S(0.06), Vector3(0, -0.12 - k * 0.07, -0.06), fur_d, Vector3(1, 1.3, 0.8))
		p(knee, B(0.15, 0.06, 0.25), Vector3(0, 0.03 - KNEE, 0.06), fur)   # big wolf foot
		for k in 4:
			p(knee, Y(0.0, 0.016, 0.06), Vector3(-0.055 + k * 0.037, 0.02 - KNEE, 0.2), claw, Vector3.ONE, Vector3(90, 0, 0))
		legs.append([hip, knee])

	# ---- upper body: huge chest, mane over the shoulders, scars ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.22), Vector3(0, 1.17 - o, 0), skin, Vector3(1.05, 1.15, 0.78))
	p(torso, S(0.3), Vector3(0, 1.42 - o, 0.0), skin, Vector3(1.2, 0.95, 0.75))
	for s in [-1, 1]:   # pecs and abs
		p(torso, S(0.13), Vector3(s * 0.11, 1.47 - o, 0.15), fur_l, Vector3(1.1, 0.75, 0.5))
		for k in 3:
			p(torso, S(0.055), Vector3(s * 0.055, 1.28 - k * 0.08 - o, 0.17), skin, Vector3(1, 0.8, 0.5))
	p(torso, B(0.008, 0.12, 0.01), Vector3(-0.15, 1.52 - o, 0.2), scar, Vector3.ONE, Vector3(0, 0, 40))
	p(torso, B(0.008, 0.1, 0.01), Vector3(-0.12, 1.5 - o, 0.205), scar, Vector3.ONE, Vector3(0, 0, 40))
	# shaggy mane: many fur tufts around the neck, shoulders and down the back
	for i in 22:
		var a := TAU * i / 22.0
		var mp := Vector3(sin(a) * 0.26, 1.62 - o + (0.05 if cos(a) < 0 else 0.0), cos(a) * 0.2 - 0.03)
		_spike(torso, mp, Vector3(sin(a) * 0.6, -0.7, cos(a) * 0.4 - 0.3), 0.15, 0.05, [fur, fur_l, fur_d][i % 3])
	for k in 6:
		_spike(torso, Vector3(0, 1.55 - k * 0.08 - o, -0.2), Vector3(0, -0.8, -0.5), 0.15, 0.07, [fur, fur_d][k % 2])

	# ---- arms: thick, furry, long clawed hands ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.37, 1.5 - o, 0))
		p(sh, S(0.14), Vector3(0, 0, 0), skin, Vector3(1.1, 1.0, 1.0))
		_spike(sh, Vector3(s * 0.06, 0.06, 0), Vector3(s * 0.8, -0.4, 0), 0.12, 0.06, fur)
		p(sh, C(0.11, 0.36), Vector3(0, -0.17, 0), skin)
		p(sh, S(0.1), Vector3(0, -0.33, 0), skin)
		var el := node(sh, Vector3(0, -0.33, 0))
		p(el, C(0.095, 0.3), Vector3(0, -0.13, 0), skin)
		for k in 3:   # fur on the forearm
			_spike(el, Vector3(s * 0.06, -0.05 - k * 0.07, -0.03), Vector3(s * 0.6, -0.6, -0.3), 0.09, 0.04, fur_d)
		p(el, S(0.075), Vector3(0, -0.31, 0.01), skin, Vector3(1.0, 1.2, 0.7))   # hand
		for k in 4:   # long black claws
			p(el, Y(0.0, 0.014, 0.11), Vector3(-0.04 + k * 0.027, -0.42, 0.03), claw, Vector3.ONE, Vector3(-12, 0, 0))
		arms.append([sh, el])

	# ---- wolf head: long snout, black nose, bared teeth, glowing red eyes, tall ears ----
	var head := node(torso, Vector3(0, 1.86 - o, 0.08))
	head.scale = Vector3.ONE * 1.25
	p(head, S(0.15), Vector3(0, 0, 0), fur, Vector3(1.0, 1.0, 1.05))
	p(head, S(0.1), Vector3(0, -0.04, 0.17), fur, Vector3(0.8, 0.72, 1.6))       # snout
	p(head, S(0.07), Vector3(0, -0.08, 0.2), fur_l, Vector3(0.9, 0.5, 1.7))     # lower jaw
	p(head, S(0.033), Vector3(0, -0.01, 0.33), nose, Vector3(1.2, 0.85, 1.0))
	p(head, B(0.1, 0.025, 0.16), Vector3(0, -0.062, 0.23), mouth)                  # open mouth
	for s in [-1, 1]:
		for k in 3:   # teeth, top and bottom
			p(head, Y(0.0, 0.009, 0.03), Vector3(s * (0.02 + k * 0.014), -0.05, 0.29 - k * 0.03), tooth, Vector3.ONE, Vector3(180, 0, 0))
			p(head, Y(0.0, 0.008, 0.025), Vector3(s * (0.02 + k * 0.014), -0.072, 0.285 - k * 0.03), tooth)
		p(head, S(0.03), Vector3(s * 0.062, 0.035, 0.125), eye, Vector3(1.3, 0.75, 0.6))   # glowing eyes
		p(head, B(0.06, 0.015, 0.02), Vector3(s * 0.06, 0.06, 0.125), fur_d, Vector3.ONE, Vector3(0, 0, s * -20))   # angry brow
		var ear := p(head, Y(0.0, 0.05, 0.15), Vector3(s * 0.09, 0.17, -0.02), fur, Vector3(1, 1, 0.5), Vector3(-10, 0, s * -15))
		p(head, Y(0.0, 0.03, 0.1), Vector3(s * 0.09, 0.16, 0.0), _mat(Color(0.5, 0.4, 0.4), 0.9), Vector3(1, 1, 0.3), Vector3(-10, 0, s * -15))
		_spike(head, Vector3(s * 0.12, -0.03, 0.02), Vector3(s * 0.9, -0.3, -0.3), 0.1, 0.045, fur_l)   # cheek fur
	for k in 4:   # fur on top of the head
		_spike(head, Vector3(-0.05 + k * 0.033, 0.12, -0.02), Vector3(0, 0.3, -0.95), 0.12, 0.04, fur_d)
