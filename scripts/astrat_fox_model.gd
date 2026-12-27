extends "res://scripts/kiff_model.gd"
## ASTRAT in KITSUNE form (X), from the person's creature sheet: a big white fox on four legs with
## red markings on the face and body, red legs, red ear tips, gold eyes, five fluffy tails with red
## tips, a twisted red and white rope collar with tassels and a gold fox bell, small flames at the paws.
## hips = back (hind legs), torso = shoulders (front legs, head); its own four-leg animation.

var body_h := 0.62


func _init() -> void:
	super()
	name = "AstratFox"


func _build() -> void:
	var fur := _mat(Color(0.95, 0.94, 0.92), 1.0)
	var fur_s := _mat(Color(0.86, 0.85, 0.84), 1.0)
	var red := _mat(Color(0.8, 0.22, 0.1), 0.95)
	var red_d := _mat(Color(0.5, 0.12, 0.07), 0.95)
	var rope_w := _mat(Color(0.93, 0.9, 0.84), 0.8)
	var gold := _mat(Color(0.82, 0.62, 0.25), 0.3, 0.7)
	var nose := _mat(Color(0.06, 0.06, 0.07), 0.3)
	var mouth := _mat(Color(0.5, 0.12, 0.12), 0.6)
	var tooth := _mat(Color(0.97, 0.95, 0.9), 0.3)
	var claw := _mat(Color(0.25, 0.12, 0.08), 0.4)
	var eye := _glow_mat(Color(1.0, 0.75, 0.1))
	eye.emission_energy_multiplier = 0.7
	var flame := _glow_mat(Color(1.0, 0.65, 0.15), 0.7)
	var H := body_h
	const L := 0.42   # half length of the body

	# ---- back half: hips, hind legs, five tails ----
	hips = node(self, Vector3(0, H, -L * 0.5))
	p(hips, S(0.17), Vector3(0, 0.02, -0.08), fur, Vector3(1.0, 0.95, 1.25))
	for s in [-1, 1]:   # red flame markings on the haunch
		p(hips, B(0.012, 0.16, 0.05), Vector3(s * 0.168, 0.04, -0.06), red, Vector3.ONE, Vector3(30, 0, 0))
		p(hips, B(0.012, 0.1, 0.03), Vector3(s * 0.165, 0.0, 0.03), red, Vector3.ONE, Vector3(-30, 0, 0))
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.1, -0.02, -0.1))
		p(hip, S(0.1), Vector3(0, -0.08, 0.0), fur, Vector3(0.85, 1.5, 1.1))          # thigh
		var knee := node(hip, Vector3(0, -0.22, 0))
		p(knee, S(0.055), Vector3.ZERO, fur)
		p(knee, C(0.045, 0.3), Vector3(0, -0.17, 0.0), red)                         # red lower leg
		p(knee, S(0.05), Vector3(0, -0.36, 0.04), red_d, Vector3(1, 0.55, 1.4))       # paw
		for k in 3:
			p(knee, Y(0.0, 0.01, 0.03), Vector3(-0.02 + k * 0.02, -0.37, 0.1), claw, Vector3.ONE, Vector3(90, 0, 0))
		p(knee, S(0.04), Vector3(s * 0.035, -0.32, 0.0), flame, Vector3(0.8, 1.6, 0.8))
		legs.append([hip, knee])
	# five tails rising and fanning out behind, white with red tips
	for t in 5:
		var side := (t - 2) / 2.0            # -1 .. 1
		var up := 1.0 - absf(side) * 0.45    # middle tails stand higher
		var prev := Vector3(0, 0.08, -0.24)
		for k in 8:
			var f := k / 7.0
			var q := Vector3(side * (0.04 + f * 0.24), 0.08 + up * sin(f * 2.2) * 0.42 + f * 0.05, -0.24 - f * 0.3 - f * f * 0.12)
			var tm: Material = fur if k < 6 else (red if k < 7 else red_d)
			var rr := 0.035 + 0.035 * sin(minf(f * 1.6, 1.0) * PI * 0.5) - (0.035 * maxf(f - 0.7, 0.0) / 0.3)
			p(hips, S(rr), q, tm, Vector3(1, 1.15, 1))
			prev = q
		var dir := (prev - Vector3(side * 0.3, 0.3, -0.5)).normalized()
		_spike(hips, prev, Vector3(side * 0.6, 0.3, -1.0), 0.07, 0.02, red_d)
	# ---- front half: chest, front legs, collar, head ----
	torso = node(self, Vector3(0, H, L * 0.5))
	p(torso, S(0.15), Vector3(0, 0.0, -L * 0.5), fur, Vector3(1.0, 0.95, 1.7))   # middle of the body
	p(torso, S(0.17), Vector3(0, 0.03, 0.02), fur, Vector3(1.0, 1.05, 1.05))
	p(torso, S(0.13), Vector3(0, -0.05, 0.12), fur, Vector3(0.95, 1.1, 0.8))                   # fluffy chest
	for k in 3:
		p(torso, S(0.05), Vector3(-0.05 + k * 0.05, -0.12, 0.17), fur, Vector3(1, 1.4, 0.8))
	for s in [-1, 1]:   # red markings on the shoulders and along the back
		p(torso, B(0.012, 0.14, 0.04), Vector3(s * 0.168, 0.03, 0.0), red, Vector3.ONE, Vector3(-25, 0, 0))
		p(torso, B(0.012, 0.08, 0.03), Vector3(s * 0.15, 0.08, -0.1), red, Vector3.ONE, Vector3(60, 0, 0))
	p(torso, B(0.04, 0.012, 0.2), Vector3(0, 0.17, -0.2), red)
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.1, -0.06, 0.06))
		p(sh, C(0.06, 0.24), Vector3(0, -0.1, 0), fur)
		var el := node(sh, Vector3(0, -0.2, 0))
		p(el, S(0.045), Vector3.ZERO, fur)
		p(el, C(0.042, 0.3), Vector3(0, -0.15, 0), red)
		p(el, S(0.05), Vector3(0, -0.33, 0.04), red_d, Vector3(1, 0.55, 1.4))
		for k in 3:
			p(el, Y(0.0, 0.01, 0.03), Vector3(-0.02 + k * 0.02, -0.34, 0.1), claw, Vector3.ONE, Vector3(90, 0, 0))
		p(el, S(0.04), Vector3(s * 0.035, -0.29, 0.0), flame, Vector3(0.8, 1.6, 0.8))
		arms.append([sh, el])
	# twisted red and white rope collar with tassels and a gold fox bell
	for k in 16:
		var an := k * TAU / 16.0
		p(torso, S(0.024), Vector3(cos(an) * 0.13, 0.14 + sin(an) * 0.04, 0.1 + sin(an) * 0.08), red if k % 2 else rope_w)
	for s in [-1, 1]:
		p(torso, Y(0.01, 0.018, 0.06), Vector3(s * 0.07, 0.07, 0.2), red)
		p(torso, S(0.013), Vector3(s * 0.07, 0.105, 0.2), gold)
	p(torso, S(0.03), Vector3(0, 0.08, 0.2), gold, Vector3(1, 1, 0.7))
	p(torso, B(0.018, 0.012, 0.01), Vector3(0, 0.08, 0.222), red_d)
	# head: pointed snout, gold eyes, red markings, big ears with red tips
	var head := node(torso, Vector3(0, 0.25, 0.17))
	head.scale = Vector3.ONE * 1.2
	p(head, S(0.11), Vector3(0, 0, 0), fur, Vector3(1.05, 0.95, 1.0))
	for s in [-1, 1]:
		_spike(head, Vector3(s * 0.09, -0.04, -0.01), Vector3(s * 0.9, -0.4, -0.3), 0.08, 0.04, fur)   # cheek fur
	p(head, S(0.06), Vector3(0, -0.03, 0.12), fur, Vector3(0.8, 0.7, 1.7))        # snout
	p(head, S(0.045), Vector3(0, -0.065, 0.13), fur_s, Vector3(0.75, 0.45, 1.6))  # lower jaw
	p(head, B(0.05, 0.015, 0.09), Vector3(0, -0.055, 0.15), mouth)
	for s in [-1, 1]:
		p(head, Y(0.0, 0.006, 0.02), Vector3(s * 0.015, -0.05, 0.19), tooth, Vector3.ONE, Vector3(180, 0, 0))
	p(head, S(0.02), Vector3(0, -0.015, 0.22), nose, Vector3(1.2, 0.85, 1.0))
	for s in [-1, 1]:
		p(head, S(0.022), Vector3(s * 0.05, 0.02, 0.085), eye, Vector3(1.4, 0.7, 0.6))
		p(head, B(0.05, 0.01, 0.01), Vector3(s * 0.06, 0.04, 0.09), red, Vector3.ONE, Vector3(0, 0, s * -25))   # red eye lines
		p(head, B(0.04, 0.008, 0.01), Vector3(s * 0.07, 0.0, 0.085), red, Vector3.ONE, Vector3(0, 0, s * 20))
		var ear := node(head, Vector3(s * 0.06, 0.08, -0.02), Vector3(-8, 0, s * -18))
		var em := CylinderMesh.new()
		em.top_radius = 0.0
		em.bottom_radius = 0.05
		em.height = 0.14
		em.radial_segments = 4
		p(ear, em, Vector3(0, 0.06, 0), fur, Vector3(1, 1, 0.45))
		var tipm := CylinderMesh.new()
		tipm.top_radius = 0.0
		tipm.bottom_radius = 0.026
		tipm.height = 0.06
		tipm.radial_segments = 4
		p(ear, tipm, Vector3(0, 0.11, 0), red_d, Vector3(1, 1, 0.5))
	p(head, B(0.012, 0.06, 0.01), Vector3(0, 0.08, 0.08), red, Vector3.ONE, Vector3(-30, 0, 0))   # mark on the forehead
	for s in [-1, 1]:
		p(head, B(0.01, 0.05, 0.01), Vector3(s * 0.025, 0.075, 0.078), red, Vector3.ONE, Vector3(-30, 0, s * 25))


## Four-leg trot: diagonal legs move together, the head bobs a little.
func animate(dt: float, speed: float, dashing: bool, crouch := false) -> void:
	var run := speed > 7.5 or dashing
	var moving := speed > 0.8 or dashing
	if moving:
		phase += dt * (16.0 if run else 11.0)
	else:
		phase += dt * 2.0
	var sw := sin(phase) if moving else 0.0
	var a := (40.0 if run else 26.0) if moving else 0.0
	var tgt := {"fl": sw * a, "fr": -sw * a, "hl": -sw * a, "hr": sw * a,
		"bob": (absf(sw) * 0.04 if moving else sin(phase) * 0.006) - (0.15 if crouch else 0.0)}
	var blend := minf(1.0, dt * 14.0)
	for key in tgt:
		cur[key] = lerpf(cur.get(key, 0.0), tgt[key], blend)
	hips.position.y = body_h + cur.bob
	torso.position.y = body_h + cur.bob * 0.8
	legs[0][0].rotation_degrees.x = cur.hl
	legs[1][0].rotation_degrees.x = cur.hr
	legs[0][1].rotation_degrees.x = maxf(0.0, -cur.hl) * 0.8
	legs[1][1].rotation_degrees.x = maxf(0.0, -cur.hr) * 0.8
	arms[0][0].rotation_degrees.x = cur.fl
	arms[1][0].rotation_degrees.x = cur.fr
	arms[0][1].rotation_degrees.x = -maxf(0.0, cur.fl) * 0.9
	arms[1][1].rotation_degrees.x = -maxf(0.0, cur.fr) * 0.9
