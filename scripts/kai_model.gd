extends Node3D
## KAI 3D model (from the person's concept art): white strap hoodie, black cargo joggers,
## chunky sneakers, taper fade. Built from simple shapes, with walk / run / dash animation.
## Faces +Z, 1.8 m tall; view3d.gd scales and turns it to fit the game.

var hips: Node3D
var torso: Node3D
var legs := []    # [hip, knee] for left and right
var arms := []    # [shoulder, elbow] for left and right
var phase := 0.0
var cur := {}     # smoothed joint angles

static var _mats := {}


func _init() -> void:
	name = "Kai"
	_build()


func _mat(c: Color, rough := 0.75, metal := 0.0) -> StandardMaterial3D:
	var key := "%s%s%s" % [c, rough, metal]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		m.metallic = metal
		_mats[key] = m
	return _mats[key]


func p(parent: Node3D, mesh: Mesh, pos: Vector3, m: Material, sc := Vector3.ONE, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.scale = sc
	mi.rotation_degrees = rot
	mi.material_override = m
	parent.add_child(mi)
	return mi


func node(parent: Node3D, pos: Vector3, rot := Vector3.ZERO) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	g.rotation_degrees = rot
	parent.add_child(g)
	return g


func S(r: float) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 20; s.rings = 10; return s
func C(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new(); c.radius = r; c.height = h; c.radial_segments = 16; c.rings = 4; return c
func Y(rt: float, rb: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new(); c.top_radius = rt; c.bottom_radius = rb; c.height = h; c.radial_segments = 16; return c
func B(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new(); b.size = Vector3(x, y, z); return b


func _build() -> void:
	var skin_c := Color(0.7, 0.49, 0.35)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.15), 0.6)
	var hairc := _mat(Color(0.05, 0.05, 0.06), 0.55)
	var hoodie := _mat(Color(0.76, 0.77, 0.79), 0.95)
	var hoodie_d := _mat(Color(0.6, 0.62, 0.65), 0.95)
	var strap := _mat(Color(0.55, 0.57, 0.61), 0.6)
	var buckle := _mat(Color(0.55, 0.57, 0.6), 0.35, 0.6)
	var cyan := _mat(Color(0.3, 0.88, 0.95), 0.4)
	var orange := _mat(Color(1.0, 0.68, 0.3), 0.5)
	var black_cloth := _mat(Color(0.1, 0.1, 0.11), 0.9)
	var pants := _mat(Color(0.13, 0.13, 0.14), 0.9)
	var pants_d := _mat(Color(0.07, 0.07, 0.08), 0.9)
	var shoe := _mat(Color(0.3, 0.31, 0.34), 0.6)
	var shoe_w := _mat(Color(0.72, 0.73, 0.75), 0.6)
	var sole := _mat(Color(0.8, 0.8, 0.82), 0.8)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.25, 0.15, 0.08), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.55, 0.33, 0.28), 0.5)
	var gunm := _mat(Color(0.14, 0.14, 0.16), 0.45, 0.4)
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.18), Vector3(0, -0.02, 0), pants, Vector3(1.0, 0.62, 0.8))

	# ---- legs (pivot at the hip, knee joint below) ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.105, 0, 0))
		p(hip, C(0.095, 0.44), Vector3(0, 0.72 - HIP, 0), pants)
		p(hip, B(0.04, 0.15, 0.12), Vector3(s * 0.095, 0.6 - HIP, 0), pants_d)       # cargo pocket
		p(hip, B(0.046, 0.04, 0.125), Vector3(s * 0.098, 0.665 - HIP, 0), pants)
		p(hip, B(0.012, 0.2, 0.022), Vector3(s * 0.118, 0.54 - HIP, 0.045), black_cloth)
		p(hip, B(0.016, 0.03, 0.03), Vector3(s * 0.12, 0.62 - HIP, 0.045), buckle)
		if s > 0:
			p(hip, Y(0.098, 0.098, 0.03), Vector3(0, 0.82 - HIP, 0), black_cloth)
			p(hip, B(0.03, 0.03, 0.012), Vector3(0, 0.82 - HIP, 0.098), cyan)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.08), Vector3(0, 0, 0.005), pants)
		p(knee, C(0.075, 0.36), Vector3(0, 0.38 - KNEE, 0), pants)
		if s < 0:
			p(knee, B(0.01, 0.16, 0.012), Vector3(-0.04, 0.4 - KNEE, 0.06), cyan)
		p(knee, Y(0.062, 0.066, 0.06), Vector3(0, 0.22 - KNEE, 0), pants_d)
		p(knee, B(0.13, 0.045, 0.29), Vector3(0, 0.022 - KNEE, 0.04), sole)
		p(knee, B(0.132, 0.012, 0.22), Vector3(0, 0.03 - KNEE, 0.05), cyan)
		p(knee, S(0.072), Vector3(0, 0.075 - KNEE, 0.1), shoe_w, Vector3(0.95, 0.65, 1.05))
		p(knee, S(0.078), Vector3(0, 0.09 - KNEE, 0.02), shoe, Vector3(0.95, 0.85, 1.45))
		p(knee, B(0.15, 0.035, 0.07), Vector3(0, 0.12 - KNEE, 0.06), shoe_w, Vector3.ONE, Vector3(-25, 0, 0))
		p(knee, Y(0.066, 0.072, 0.07), Vector3(0, 0.16 - KNEE, -0.005), shoe)
		p(knee, B(0.06, 0.07, 0.03), Vector3(0, 0.18 - KNEE, 0.05), shoe_w, Vector3.ONE, Vector3(-15, 0, 0))
		legs.append([hip, knee])

	# ---- upper body (leans from the hips) ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.17), Vector3(0, 1.06 - o, 0), hoodie, Vector3(1.06, 1.15, 0.8))
	p(torso, S(0.205), Vector3(0, 1.26 - o, 0), hoodie, Vector3(1.16, 1.0, 0.7))
	p(torso, Y(0.178, 0.18, 0.07), Vector3(0, 0.93 - o, 0), hoodie_d, Vector3(1, 1, 0.82))
	p(torso, B(0.25, 0.12, 0.025), Vector3(0, 1.03 - o, 0.128), hoodie, Vector3.ONE, Vector3(-6, 0, 0))
	p(torso, B(0.255, 0.008, 0.03), Vector3(0, 1.09 - o, 0.13), hoodie_d)
	p(torso, Y(0.064, 0.072, 0.09), Vector3(0, 1.47 - o, 0.005), black_cloth)
	p(torso, S(0.12), Vector3(0, 1.4 - o, -0.1), hoodie, Vector3(1.35, 0.85, 0.7))
	p(torso, Y(0.1, 0.12, 0.05), Vector3(0, 1.45 - o, -0.02), hoodie_d, Vector3(1.05, 1, 0.9))
	for s in [-1, 1]:
		p(torso, Y(0.005, 0.005, 0.15), Vector3(s * 0.035, 1.36 - o, 0.15), strap)
		p(torso, Y(0.008, 0.008, 0.025), Vector3(s * 0.035, 1.27 - o, 0.152), buckle)
		p(torso, B(0.032, 0.24, 0.012), Vector3(s * 0.105, 1.3 - o, 0.138), strap, Vector3.ONE, Vector3(-18, 0, s * -10))
		p(torso, B(0.032, 0.3, 0.012), Vector3(s * 0.085, 1.26 - o, -0.138), strap, Vector3.ONE, Vector3(18, 0, s * 18))
		p(torso, B(0.034, 0.012, 0.22), Vector3(s * 0.13, 1.445 - o, 0.0), strap)
		p(torso, B(0.008, 0.05, 0.006), Vector3(s * 0.07, 1.33 - o, 0.146), cyan, Vector3.ONE, Vector3(0, 0, s * 20))
		p(torso, B(0.006, 0.04, 0.006), Vector3(s * 0.15, 1.12 - o, 0.1), orange, Vector3.ONE, Vector3(0, s * 40, s * -25))
		p(torso, B(0.006, 0.05, 0.006), Vector3(s * 0.05, 1.3 - o, -0.148), cyan, Vector3.ONE, Vector3(0, 0, s * -20))
	p(torso, B(0.19, 0.03, 0.012), Vector3(0, 1.2 - o, 0.146), strap)
	p(torso, B(0.045, 0.04, 0.016), Vector3(0, 1.2 - o, 0.152), buckle)
	p(torso, B(0.12, 0.1, 0.012), Vector3(0, 1.2 - o, -0.148), strap)
	p(torso, Y(0.06, 0.066, 0.1), Vector3(0, 1.5 - o, 0), skin)

	# ---- arms (pivot at the shoulder, elbow below); right hand holds the gun ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.245, 1.37 - o, 0))
		p(sh, S(0.082), Vector3(s * -0.01, 0, 0), hoodie, Vector3(1.1, 0.9, 1.0))
		p(sh, C(0.078, 0.34), Vector3(0, -0.15, 0), hoodie)
		p(sh, B(0.022, 0.09, 0.08), Vector3(s * 0.078, -0.14, 0), hoodie_d)
		p(sh, B(0.026, 0.025, 0.084), Vector3(s * 0.08, -0.1, 0), hoodie)
		p(sh, B(0.006, 0.07, 0.008), Vector3(s * 0.06, -0.2, -0.05), orange)
		p(sh, S(0.072), Vector3(0, -0.3, 0), hoodie)
		var el := node(sh, Vector3(0, -0.3, 0))
		p(el, C(0.07, 0.24), Vector3(0, -0.1, 0), hoodie)
		p(el, Y(0.05, 0.056, 0.06), Vector3(0, -0.22, 0), hoodie_d)
		p(el, Y(0.034, 0.036, 0.05), Vector3(0, -0.26, 0), skin)
		p(el, S(0.045), Vector3(0, -0.31, 0), skin, Vector3(0.6, 1.1, 1.0))
		p(el, C(0.028, 0.09), Vector3(0, -0.37, 0.005), skin, Vector3(0.65, 1, 1.2))
		p(el, C(0.014, 0.06), Vector3(s * -0.012, -0.31, 0.04), skin, Vector3.ONE, Vector3(30, 0, s * 15))
		if s > 0:   # compact gun along the forearm, pointing out of the hand
			p(el, B(0.05, 0.34, 0.07), Vector3(-0.02, -0.4, 0.03), gunm)
			p(el, B(0.03, 0.06, 0.08), Vector3(-0.02, -0.33, 0.08), gunm)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.62, 0.03), gunm)
			p(el, B(0.052, 0.03, 0.072), Vector3(-0.02, -0.48, 0.03), cyan)
		arms.append([sh, el])

	# ---- head ----
	var head := node(torso, Vector3(0, 1.665 - o, 0.005))
	p(head, S(0.135), Vector3(0, -0.002, 0), skin, Vector3(0.96, 1.14, 1.0))
	var ez := 0.122
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.128, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.047, 0.01, ez))
		p(eye, S(0.024), Vector3.ZERO, white, Vector3(1.15, 0.8, 0.45))
		p(eye, S(0.0145), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.007), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, S(0.0035), Vector3(s * -0.004, 0.006, 0.016), white)
		p(eye, B(0.052, 0.007, 0.012), Vector3(0, 0.018, 0.006), black, Vector3.ONE, Vector3(0, 0, s * -4))
		p(head, C(0.01, 0.062), Vector3(s * 0.05, 0.048, ez + 0.004), hairc, Vector3.ONE, Vector3(0, 0, s * 84))
	p(head, Y(0.006, 0.006, 0.008), Vector3(-0.142, -0.02, 0.0), _mat(Color(0.85, 0.85, 0.88), 0.2, 0.9), Vector3.ONE, Vector3(0, 0, 90))
	p(head, S(0.024), Vector3(0, -0.028, ez + 0.012), skin_dark, Vector3(0.9, 1.1, 1.0))
	p(head, C(0.008, 0.042), Vector3(0, -0.077, ez - 0.004), lip, Vector3.ONE, Vector3(0, 0, 90))
	p(head, C(0.006, 0.024), Vector3(0.025, -0.072, ez - 0.008), lip, Vector3.ONE, Vector3(0, 25, -66))
	p(head, C(0.006, 0.018), Vector3(-0.024, -0.076, ez - 0.008), lip, Vector3.ONE, Vector3(0, -25, 80))
	# taper fade: skin at the bottom, darker going up, messy textured top
	var hc: Color = hairc.albedo_color
	var bands := [[0.45, 0.1368, -0.02, -0.032, 1.03], [0.6, 0.1374, 0.0, -0.022, 0.99],
			[0.75, 0.1384, 0.025, -0.026, 0.92], [0.88, 0.1394, 0.048, -0.028, 0.85]]
	for b in bands:
		p(head, S(b[1]), Vector3(0, b[2], b[3]), _mat(skin_c.lerp(hc, b[0]), 0.9), Vector3(0.975, b[4], 1.0))
	p(head, S(0.138), Vector3(0, 0.075, -0.012), hairc, Vector3(0.97, 0.75, 1.03))
	var tufts := [Vector3(0.0, 0.14, 0.085), Vector3(-0.055, 0.13, 0.07), Vector3(0.055, 0.13, 0.065),
			Vector3(-0.03, 0.16, 0.03), Vector3(0.035, 0.16, 0.025), Vector3(0, 0.165, -0.03),
			Vector3(-0.065, 0.14, -0.01), Vector3(0.07, 0.14, -0.015), Vector3(0.0, 0.15, -0.08),
			Vector3(-0.04, 0.155, -0.06), Vector3(0.045, 0.155, -0.06)]
	var rots := [12, 40, -18, 70, 5, -30, 55, 20, -45, 80, 33]
	for i in tufts.size():
		p(head, S(0.042), tufts[i], hairc, Vector3(1.2, 0.7, 1.2), Vector3(rots[i] * 0.3, rots[i], -rots[i] * 0.25))
	for i in 4:
		p(head, S(0.03), Vector3(-0.05 + i * 0.033, 0.105, 0.105), hairc, Vector3(1.1, 0.8, 0.7), Vector3(0, 0, [20, -15, 25, -20][i]))


## Call every frame. speed = metres per second on the ground, dashing = the DASH ability is on.
func animate(dt: float, speed: float, dashing: bool, crouch := false) -> void:
	var run := speed > 7.5        # running (Shift) is ~10 m/s, walking ~6
	var moving := speed > 0.8
	var freq := 0.0
	var tgt := {}
	if dashing:
		tgt = {"lean": 32.0, "legL": -55.0, "legR": 50.0, "kneeL": 15.0, "kneeR": 70.0,
				"armL": 75.0, "elbowL": -20.0, "bob": -0.06}
	elif moving:
		freq = 15.0 if run else 10.0
		phase += dt * freq
		var sw := sin(phase)
		var a := 48.0 if run else 28.0
		var k := 75.0 if run else 40.0
		tgt = {"lean": 14.0 if run else 4.0,
				"legL": -sw * a, "legR": sw * a,
				"kneeL": k * maxf(0.0, sin(phase - 1.4)), "kneeR": k * maxf(0.0, -sin(phase - 1.4)),
				"armL": sw * (45.0 if run else 22.0), "elbowL": -70.0 if run else -15.0,
				"bob": absf(sw) * (0.06 if run else 0.03)}
	else:
		phase += dt * 2.0
		tgt = {"lean": 0.0, "legL": 0.0, "legR": 0.0, "kneeL": 0.0, "kneeR": 0.0,
				"armL": 4.0, "elbowL": -8.0, "bob": sin(phase) * 0.006}
	if crouch and not dashing:
		# bend down: thighs forward, knees bent, hips lower, smaller steps
		tgt.legL = tgt.legL * 0.4 - 50.0
		tgt.legR = tgt.legR * 0.4 - 50.0
		tgt.kneeL = 90.0
		tgt.kneeR = 90.0
		tgt.lean = 18.0
		tgt.bob = -0.24
	var blend := minf(1.0, dt * (25.0 if dashing else 14.0))
	for key in tgt:
		cur[key] = lerpf(cur.get(key, 0.0), tgt[key], blend)
	hips.position.y = 0.92 + cur.bob
	torso.rotation_degrees.x = cur.lean
	legs[0][0].rotation_degrees.x = cur.legL
	legs[1][0].rotation_degrees.x = cur.legR
	legs[0][1].rotation_degrees.x = cur.kneeL
	legs[1][1].rotation_degrees.x = cur.kneeR
	arms[0][0].rotation_degrees = Vector3(cur.armL, 0, -8)
	arms[0][1].rotation_degrees.x = cur.elbowL
	# right arm keeps the gun up and pointing forward (minus the body lean)
	arms[1][0].rotation_degrees = Vector3(-78.0 - cur.lean, 0, 6)
	arms[1][1].rotation_degrees.x = -12.0
