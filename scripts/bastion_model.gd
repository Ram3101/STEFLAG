extends "res://scripts/kai_model.gd"
## BASTION, Snatcher with robot arms (from the person's concept sheet): short dark hair and stubble,
## heavy grey mech arms with orange glow, olive plate carrier with pouches, power pack and hoses
## on the back, battery cells on the belt, black cargo pants, knee pads, brown boots.
## Same joints and animation as Kai.


func _init() -> void:
	super()
	name = "Bastion"


func _build() -> void:
	var skin_c := Color(0.8, 0.6, 0.47)
	var skin := _mat(skin_c, 0.6)
	var skin_dark := _mat(skin_c.darkened(0.15), 0.6)
	var stub := _mat(skin_c.lerp(Color(0.3, 0.22, 0.17), 0.3), 0.9)
	var hairc := _mat(Color(0.2, 0.14, 0.1), 0.55)
	var cloth := _mat(Color(0.12, 0.12, 0.11), 0.9)        # black shirt + pants
	var cloth_d := _mat(Color(0.08, 0.08, 0.075), 0.9)
	var olive := _mat(Color(0.25, 0.28, 0.19), 0.85)       # plate carrier
	var olive_d := _mat(Color(0.18, 0.2, 0.14), 0.85)
	var strap := _mat(Color(0.2, 0.21, 0.16), 0.8)
	var buckle := _mat(Color(0.2, 0.2, 0.2), 0.4, 0.5)
	var boot := _mat(Color(0.24, 0.19, 0.14), 0.7)
	var boot_d := _mat(Color(0.12, 0.1, 0.08), 0.7)
	var metal := _mat(Color(0.5, 0.52, 0.54), 0.35, 0.75)  # robot arms
	var metal_d := _mat(Color(0.3, 0.31, 0.33), 0.4, 0.7)
	var metal_l := _mat(Color(0.62, 0.63, 0.64), 0.3, 0.8)
	var hose := _mat(Color(0.22, 0.17, 0.13), 0.5, 0.3)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.5, 0.08)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.38, 0.04)
	glow.emission_energy_multiplier = 1.3
	var cell := _mat(Color(0.55, 0.5, 0.42), 0.4, 0.6)
	var white := _mat(Color(0.97, 0.97, 0.97), 0.3)
	var iris := _mat(Color(0.3, 0.24, 0.18), 0.3)
	var black := _mat(Color(0.03, 0.03, 0.04), 0.3)
	var lip := _mat(Color(0.58, 0.4, 0.34), 0.5)
	var gunm := _mat(Color(0.14, 0.14, 0.16), 0.45, 0.4)
	const HIP := 0.92
	const KNEE := 0.52

	hips = node(self, Vector3(0, HIP, 0))
	p(hips, S(0.19), Vector3(0, -0.02, 0), cloth, Vector3(1.04, 0.62, 0.8))
	# belt, buckle, pouches, battery cells
	p(hips, Y(0.192, 0.192, 0.05), Vector3(0, 0.95 - HIP, 0), strap, Vector3(1.03, 1, 0.83))
	p(hips, B(0.08, 0.05, 0.02), Vector3(0, 0.95 - HIP, 0.16), buckle)
	for k in 3:   # glowing battery cells on the front-right of the belt
		var cp := Vector3(0.07 + k * 0.045, 0.93 - HIP, 0.155)
		p(hips, Y(0.018, 0.018, 0.08), cp, cell)
		p(hips, Y(0.019, 0.019, 0.012), cp + Vector3(0, 0.035, 0), metal_d)
		p(hips, B(0.012, 0.02, 0.004), cp + Vector3(0, 0, 0.018), glow)
	for ang in [-115.0, -60.0, 140.0, 220.0]:
		var bp := Vector3(sin(deg_to_rad(ang)) * 0.19, 0.93 - HIP, cos(deg_to_rad(ang)) * 0.155)
		p(hips, B(0.075, 0.085, 0.05), bp, olive, Vector3.ONE, Vector3(0, rad_to_deg(atan2(bp.x, bp.z)), 0))

	# ---- legs ----
	for s in [-1, 1]:
		var hip := node(hips, Vector3(s * 0.115, 0, 0))
		p(hip, C(0.102, 0.45), Vector3(0, 0.72 - HIP, 0), cloth)
		p(hip, B(0.045, 0.15, 0.12), Vector3(s * 0.1, 0.64 - HIP, 0.01), cloth_d)   # cargo pocket
		p(hip, Y(0.106, 0.106, 0.03), Vector3(0, 0.62 - HIP, 0), strap)              # thigh straps
		p(hip, Y(0.104, 0.104, 0.025), Vector3(0, 0.74 - HIP, 0), strap)
		if s > 0:   # holster
			p(hip, B(0.065, 0.2, 0.1), Vector3(0.11, 0.67 - HIP, 0.02), olive_d)
		else:       # thigh pouch
			p(hip, B(0.055, 0.14, 0.1), Vector3(-0.11, 0.66 - HIP, 0.01), olive)
		var knee := node(hip, Vector3(0, KNEE - HIP, 0))
		p(knee, S(0.085), Vector3(0, 0, 0.005), cloth)
		p(knee, S(0.078), Vector3(0, 0.0, 0.06), metal_d, Vector3(1.0, 1.15, 0.6))   # knee pad
		p(knee, Y(0.088, 0.088, 0.025), Vector3(0, 0.07, 0.0), strap)
		p(knee, C(0.078, 0.34), Vector3(0, 0.36 - KNEE, 0), cloth)
		# tall laced boots
		p(knee, Y(0.078, 0.082, 0.24), Vector3(0, 0.2 - KNEE, 0), boot)
		for k in 4:
			p(knee, B(0.06, 0.006, 0.01), Vector3(0, 0.13 + k * 0.045 - KNEE, 0.079), boot_d)
		p(knee, B(0.125, 0.045, 0.28), Vector3(0, 0.02 - KNEE, 0.045), boot_d)
		p(knee, S(0.075), Vector3(0, 0.07 - KNEE, 0.11), boot, Vector3(0.95, 0.65, 1.05))
		p(knee, S(0.08), Vector3(0, 0.085 - KNEE, 0.02), boot, Vector3(0.95, 0.85, 1.45))
		legs.append([hip, knee])

	# ---- upper body: black shirt + olive plate carrier ----
	torso = node(hips, Vector3.ZERO)
	var o := HIP
	p(torso, S(0.18), Vector3(0, 1.06 - o, 0), cloth, Vector3(1.08, 1.15, 0.8))
	p(torso, S(0.22), Vector3(0, 1.26 - o, 0), cloth, Vector3(1.18, 1.0, 0.72))
	p(torso, Y(0.072, 0.082, 0.08), Vector3(0, 1.47 - o, 0), cloth_d)
	p(torso, Y(0.066, 0.072, 0.1), Vector3(0, 1.5 - o, 0), skin)
	p(torso, Y(0.215, 0.215, 0.36), Vector3(0, 1.2 - o, 0), olive, Vector3(1.04, 1, 0.8))
	p(torso, B(0.36, 0.34, 0.06), Vector3(0, 1.24 - o, 0.13), olive)
	for s in [-1, 1]:
		p(torso, B(0.075, 0.045, 0.28), Vector3(s * 0.13, 1.43 - o, 0), olive_d)   # shoulder straps
	for k in 3:   # MOLLE webbing
		p(torso, B(0.32, 0.012, 0.006), Vector3(0, 1.3 + k * 0.035 - o, 0.162), olive_d)
	for i in 3:   # magazine pouches
		p(torso, B(0.09, 0.13, 0.05), Vector3(-0.1 + i * 0.1, 1.12 - o, 0.18), olive)
		p(torso, B(0.092, 0.03, 0.054), Vector3(-0.1 + i * 0.1, 1.18 - o, 0.182), olive_d)
		p(torso, B(0.03, 0.03, 0.01), Vector3(-0.1 + i * 0.1, 1.155 - o, 0.21), buckle)
	p(torso, B(0.06, 0.035, 0.012), Vector3(0, 1.4 - o, 0.165), buckle)
	# power pack on the back: armoured case with two glowing vents
	var pack := node(torso, Vector3(0, 1.28 - o, -0.2))
	p(pack, B(0.36, 0.36, 0.14), Vector3.ZERO, metal_d)
	p(pack, B(0.3, 0.3, 0.03), Vector3(0, 0, -0.08), metal)
	p(pack, B(0.14, 0.08, 0.03), Vector3(0, -0.1, -0.095), metal_l)
	for s in [-1, 1]:
		p(pack, B(0.08, 0.13, 0.02), Vector3(s * 0.1, 0.08, -0.1), glow)
		for k in 3:
			p(pack, B(0.084, 0.008, 0.024), Vector3(s * 0.1, 0.04 + k * 0.04, -0.104), metal_d)
		p(pack, Y(0.05, 0.05, 0.08), Vector3(s * 0.15, 0.2, 0.0), metal)   # tanks on top
	# copper hoses from the pack curving over to each shoulder
	for s in [-1, 1]:
		for h in 2:
			var a := Vector3(s * (0.09 + h * 0.05), 1.48 - o, -0.24)
			var c := Vector3(s * (0.2 + h * 0.03), 1.64 - o, -0.16)
			var b := Vector3(s * (0.29 + h * 0.02), 1.48 - o, -0.07 + h * 0.03)
			var prev := a
			for k in range(1, 9):
				var t := k / 8.0
				var q := a.lerp(c, t).lerp(c.lerp(b, t), t)
				_tube(torso, prev, q, 0.014, hose)
				prev = q

	# ---- mech arms (pivot at the shoulder, elbow below); right hand holds the gun ----
	for s in [-1, 1]:
		var sh := node(torso, Vector3(s * 0.28, 1.37 - o, 0))
		# big round shoulder dome with a glowing ring
		p(sh, S(0.13), Vector3(s * 0.03, 0.01, 0), metal, Vector3(1.0, 0.95, 1.0))
		p(sh, Y(0.06, 0.06, 0.02), Vector3(s * 0.15, 0.01, 0), metal_d, Vector3.ONE, Vector3(0, 0, 90))
		p(sh, Y(0.035, 0.035, 0.025), Vector3(s * 0.158, 0.01, 0), glow, Vector3.ONE, Vector3(0, 0, 90))
		p(sh, B(0.06, 0.05, 0.12), Vector3(s * 0.03, 0.11, 0), metal_d)
		# upper arm: piston frame
		p(sh, Y(0.06, 0.055, 0.24), Vector3(s * 0.01, -0.16, 0), metal_d)
		p(sh, Y(0.018, 0.018, 0.24), Vector3(s * 0.01, -0.16, 0.06), metal_l)
		p(sh, Y(0.018, 0.018, 0.24), Vector3(s * 0.01, -0.16, -0.06), metal_l)
		p(sh, Y(0.014, 0.014, 0.26), Vector3(s * 0.07, -0.17, 0.0), hose)
		p(sh, S(0.07), Vector3(0, -0.3, 0), metal, Vector3(1.05, 1, 1.05))   # elbow joint
		p(sh, Y(0.03, 0.03, 0.15), Vector3(0, -0.3, 0), metal_d, Vector3.ONE, Vector3(0, 0, 90))
		var el := node(sh, Vector3(0, -0.3, 0))
		# heavy forearm with a glowing panel
		p(el, B(0.13, 0.24, 0.13), Vector3(0, -0.13, 0), metal)
		p(el, B(0.14, 0.04, 0.14), Vector3(0, -0.02, 0), metal_d)
		p(el, B(0.135, 0.03, 0.135), Vector3(0, -0.245, 0), metal_d)
		p(el, B(0.012, 0.13, 0.06), Vector3(s * 0.07, -0.14, 0), glow)
		for k in 3:
			p(el, B(0.016, 0.006, 0.066), Vector3(s * 0.071, -0.1 + k * -0.035, 0), metal_d)
		# big metal fist
		p(el, B(0.11, 0.1, 0.11), Vector3(0, -0.32, 0.005), metal_d)
		for k in 4:
			p(el, B(0.024, 0.03, 0.03), Vector3(-0.036 + k * 0.024, -0.375, 0.04), metal_l)
		p(el, B(0.03, 0.05, 0.035), Vector3(s * -0.06, -0.33, 0.035), metal_l)
		if s > 0:   # gun
			p(el, B(0.05, 0.34, 0.07), Vector3(-0.02, -0.46, 0.04), gunm)
			p(el, B(0.03, 0.06, 0.08), Vector3(-0.02, -0.39, 0.09), gunm)
			p(el, Y(0.012, 0.012, 0.12), Vector3(-0.02, -0.68, 0.04), gunm)
			p(el, B(0.052, 0.03, 0.072), Vector3(-0.02, -0.54, 0.04), glow)
		arms.append([sh, el])

	# ---- head: strong jaw with stubble, short dark hair ----
	var head := node(torso, Vector3(0, 1.665 - o, 0.005))
	p(head, S(0.137), Vector3(0, -0.002, 0), skin, Vector3(0.98, 1.12, 1.0))
	p(head, S(0.137), Vector3(0, -0.062, 0.003), stub, Vector3(0.985, 0.98, 1.0))   # stubble on the lower face
	var ez := 0.122
	for s in [-1, 1]:
		p(head, S(0.03), Vector3(s * 0.13, 0.0, -0.005), skin_dark, Vector3(0.5, 1.15, 0.8))
		var eye := node(head, Vector3(s * 0.047, 0.012, ez))
		p(eye, S(0.022), Vector3.ZERO, white, Vector3(1.15, 0.7, 0.45))
		p(eye, S(0.0135), Vector3(0, -0.001, 0.009), iris, Vector3(1, 1, 0.4))
		p(eye, S(0.0065), Vector3(0, -0.001, 0.0135), black, Vector3(1, 1, 0.4))
		p(eye, B(0.055, 0.012, 0.014), Vector3(0, 0.017, 0.007), hairc, Vector3.ONE, Vector3(0, 0, s * 8))   # heavy brow
		p(head, B(0.06, 0.02, 0.02), Vector3(s * 0.047, 0.035, ez - 0.006), skin_dark, Vector3.ONE, Vector3(0, 0, s * 8))
	p(head, S(0.025), Vector3(0, -0.026, ez + 0.014), skin_dark, Vector3(0.95, 1.15, 1.0))   # nose
	p(head, C(0.008, 0.044), Vector3(0, -0.078, 0.137), lip, Vector3.ONE, Vector3(0, 0, 90))
	# short hair: dark cap, a little longer on top, faded sides
	var hc: Color = hairc.albedo_color
	p(head, S(0.132), Vector3(0, -0.02, -0.04), _mat(skin_c.lerp(hc, 0.6), 0.9), Vector3(0.98, 1.05, 0.95))
	p(head, S(0.14), Vector3(0, 0.07, -0.012), hairc, Vector3(0.98, 0.76, 1.03))
	var tufts := [Vector3(0.0, 0.15, 0.08), Vector3(-0.05, 0.14, 0.07), Vector3(0.05, 0.14, 0.065),
			Vector3(-0.03, 0.165, 0.02), Vector3(0.035, 0.165, 0.02), Vector3(0, 0.168, -0.035),
			Vector3(-0.06, 0.145, -0.02), Vector3(0.065, 0.145, -0.02), Vector3(0.0, 0.15, -0.085)]
	var rots := [-30, 15, -25, 40, -10, 20, 55, -40, 10]
	for i in tufts.size():
		p(head, S(0.042), tufts[i] - Vector3(0, 0.012, 0), hairc, Vector3(1.25, 0.55, 1.2), Vector3(-25, rots[i], 0))


## A tube (hose) from a to b inside parent.
func _tube(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var d := b - a
	var rot := Quaternion(Vector3.UP, d.normalized()).get_euler() * (180.0 / PI)
	p(parent, Y(r, r, d.length() + r), (a + b) * 0.5, m, Vector3.ONE, rot)
