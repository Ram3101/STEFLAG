extends "res://scripts/thanatos_model.gd"
## THANATOS X form: DEATH (person's "Reaper masked form" sheet). Same body as Thanatos, but the
## hood is up over a grey skull mask with glowing red eyes. NOT in the game yet (person's ask).


func _init() -> void:
	super()
	name = "ThanatosDeath"


func _build() -> void:
	super._build()
	for c in head_node.get_children():
		c.free()
	var head := head_node
	var cape := _mat(Color(0.17, 0.17, 0.15), 0.95)
	cape.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cape_d := _mat(Color(0.1, 0.1, 0.09), 0.95)
	cape_d.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mask := _mat(Color(0.4, 0.41, 0.42), 0.6, 0.2)
	var mask_d := _mat(Color(0.26, 0.27, 0.28), 0.65, 0.2)
	var hole := _mat(Color(0.02, 0.02, 0.02), 0.6)
	var red := StandardMaterial3D.new()
	red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red.albedo_color = Color(1.0, 0.1, 0.05)
	var red_glow := StandardMaterial3D.new()
	red_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red_glow.albedo_color = Color(1.0, 0.15, 0.05, 0.35)
	red_glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	# ---- skull mask ----
	p(head, S(0.136), Vector3(0, 0.01, 0), mask, Vector3(0.95, 1.1, 1.0))          # cranium
	p(head, S(0.1), Vector3(0, -0.075, 0.035), mask, Vector3(1.0, 0.75, 0.95))    # cheeks / upper jaw
	for s in [-1, 1]:
		p(head, S(0.04), Vector3(s * 0.073, -0.05, 0.1), mask_d, Vector3(1.0, 0.8, 0.6))   # cheekbones
		p(head, S(0.037), Vector3(s * 0.047, 0.0, 0.118), hole, Vector3(1.1, 1.0, 0.5))    # eye sockets
		p(head, S(0.012), Vector3(s * 0.047, 0.0, 0.135), red)                            # glowing eyes
		p(head, S(0.017), Vector3(s * 0.047, 0.0, 0.14), red_glow)
		p(head, B(0.065, 0.016, 0.03), Vector3(s * 0.045, 0.04, 0.12), mask_d, Vector3.ONE, Vector3(0, 0, s * 14))   # brow ridge
	p(head, B(0.022, 0.03, 0.02), Vector3(0, -0.04, 0.135), hole, Vector3.ONE, Vector3(0, 0, 45))   # nose hole
	p(head, B(0.1, 0.035, 0.03), Vector3(0, -0.095, 0.112), mask_d)   # teeth band
	for k in 6:
		p(head, B(0.012, 0.03, 0.01), Vector3(-0.04 + k * 0.016, -0.095, 0.128), mask)
	p(head, B(0.104, 0.004, 0.012), Vector3(0, -0.095, 0.131), hole)
	p(head, B(0.09, 0.03, 0.07), Vector3(0, -0.13, 0.075), mask_d)    # jaw
	p(head, B(0.008, 0.06, 0.004), Vector3(0.06, 0.07, 0.11), hole, Vector3.ONE, Vector3(0, 0, 25))   # crack

	# ---- hood up: dark cloth around and behind the head, open in front so the skull shows ----
	p(head, S(0.19), Vector3(0, 0.03, -0.085), cape, Vector3(0.98, 1.08, 0.9))
	p(head, S(0.17), Vector3(0, 0.125, -0.03), cape, Vector3(0.98, 0.55, 0.95))   # top, above the forehead
	for s in [-1, 1]:
		p(head, S(0.12), Vector3(s * 0.1, -0.02, -0.01), cape, Vector3(0.55, 1.35, 0.95))   # sides of the face
	p(head, B(0.22, 0.025, 0.05), Vector3(0, 0.155, 0.085), cape_d, Vector3.ONE, Vector3(-25, 0, 0))   # brim
	p(head, S(0.12), Vector3(0, 0.13, -0.2), cape_d, Vector3(1.0, 0.9, 0.85))     # back point of the hood
