extends Node3D
## 3D gun models, built from simple shapes (our own designs).
## The barrel points along -Z; the grip is at the origin. Sizes are in metres.

var mats := {}


static func make(id: String) -> Node3D:
	var g = load("res://scripts/gun_model.gd").new()
	g._build(id)
	return g


func _m(c: Color, metal := 0.3, rough := 0.5) -> StandardMaterial3D:
	var key := "%s%f" % [c.to_html(), metal]
	if mats.has(key):
		return mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	mats[key] = m
	return m


func box(s: Vector3, p: Vector3, m: Material, rot := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = s
	mi.mesh = bm
	mi.position = p
	mi.rotation = rot
	mi.material_override = m
	add_child(mi)


## A tube along Z (barrel, scope, drum when turned).
func tube(r: float, length: float, p: Vector3, m: Material, axis := "z") -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = length
	cm.radial_segments = 12
	cm.rings = 0
	mi.mesh = cm
	mi.position = p
	if axis == "z":
		mi.rotation.x = PI / 2
	elif axis == "x":
		mi.rotation.z = PI / 2
	mi.material_override = m
	add_child(mi)


func _build(id: String) -> void:
	var dark := _m(Color(0.12, 0.13, 0.15), 0.5, 0.4)
	var grey := _m(Color(0.32, 0.34, 0.38), 0.6, 0.35)
	var grip := _m(Color(0.08, 0.08, 0.09), 0.0, 0.8)
	var steel := _m(Color(0.6, 0.62, 0.66), 0.85, 0.25)
	var wood := _m(Color(0.45, 0.28, 0.15), 0.0, 0.7)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match id:
		"sword":   # SWORDSMAN: a straight sword, blade along -Z, with a glowing edge
			glow.albedo_color = Color(0.6, 0.9, 1.0)
			box(Vector3(0.012, 0.05, 0.78), Vector3(0, 0, -0.5), steel)
			box(Vector3(0.004, 0.012, 0.74), Vector3(0, 0.026, -0.49), glow)
			box(Vector3(0.012, 0.035, 0.08), Vector3(0, 0, -0.93), steel, Vector3(0.6, 0, 0))
			box(Vector3(0.16, 0.03, 0.035), Vector3(0, 0, -0.1), _m(Color(0.75, 0.6, 0.25), 0.8, 0.3))
			tube(0.017, 0.16, Vector3(0, 0, 0.0), grip)
			tube(0.024, 0.03, Vector3(0, 0, 0.09), _m(Color(0.75, 0.6, 0.25), 0.8, 0.3))
		"knife":   # combat knife: dark blade along -Z, red edge line, black grip
			glow.albedo_color = Color(1.0, 0.3, 0.25)
			var kb := _m(Color(0.78, 0.8, 0.84), 0.3, 0.35)
			box(Vector3(0.012, 0.05, 0.24), Vector3(0, 0.005, -0.18), kb)
			box(Vector3(0.01, 0.025, 0.06), Vector3(0, 0.02, -0.32), kb, Vector3(0.5, 0, 0))   # tip
			box(Vector3(0.003, 0.006, 0.18), Vector3(0, -0.018, -0.16), glow)
			box(Vector3(0.06, 0.016, 0.022), Vector3(0, 0, -0.055), dark)   # guard
			tube(0.016, 0.1, Vector3(0, 0, 0.0), grip)
		"spark":   # compact pistol with a cyan sight line
			glow.albedo_color = Color(0.3, 0.95, 1.0)
			box(Vector3(0.035, 0.045, 0.2), Vector3(0, 0.07, -0.06), grey)
			box(Vector3(0.03, 0.03, 0.17), Vector3(0, 0.035, -0.05), dark)
			box(Vector3(0.032, 0.11, 0.045), Vector3(0, -0.01, 0.01), grip, Vector3(-0.25, 0, 0))
			box(Vector3(0.006, 0.006, 0.16), Vector3(0.019, 0.075, -0.06), glow)
			tube(0.008, 0.02, Vector3(0, 0.07, -0.17), dark)
		"snub":    # tiny double-barrel shotgun pistol
			glow.albedo_color = Color(1.0, 0.6, 0.2)
			tube(0.016, 0.17, Vector3(-0.016, 0.06, -0.1), steel)
			tube(0.016, 0.17, Vector3(0.016, 0.06, -0.1), steel)
			box(Vector3(0.07, 0.04, 0.07), Vector3(0, 0.05, 0.0), dark)
			box(Vector3(0.036, 0.12, 0.05), Vector3(0, -0.02, 0.04), wood, Vector3(-0.45, 0, 0))
			box(Vector3(0.072, 0.008, 0.02), Vector3(0, 0.082, -0.17), glow)
		"thunder": # heavy revolver with a gold cylinder
			glow.albedo_color = Color(1.0, 0.85, 0.3)
			tube(0.014, 0.2, Vector3(0, 0.075, -0.14), steel)
			box(Vector3(0.02, 0.024, 0.2), Vector3(0, 0.095, -0.14), dark)
			tube(0.03, 0.05, Vector3(0, 0.06, -0.02), _m(Color(0.8, 0.62, 0.2), 0.9, 0.3))
			box(Vector3(0.03, 0.05, 0.06), Vector3(0, 0.06, 0.03), dark)
			box(Vector3(0.034, 0.12, 0.05), Vector3(0, -0.01, 0.05), wood, Vector3(-0.4, 0, 0))
		"hornet":  # SMG with yellow stripes and a straight mag
			glow.albedo_color = Color(1.0, 0.85, 0.2)
			box(Vector3(0.05, 0.07, 0.3), Vector3(0, 0.06, -0.1), grey)
			tube(0.012, 0.12, Vector3(0, 0.07, -0.31), dark)
			box(Vector3(0.032, 0.14, 0.04), Vector3(0, -0.04, -0.12), dark)
			box(Vector3(0.034, 0.1, 0.045), Vector3(0, -0.02, 0.0), grip, Vector3(-0.25, 0, 0))
			box(Vector3(0.03, 0.03, 0.14), Vector3(0, 0.07, 0.11), dark)
			box(Vector3(0.052, 0.012, 0.06), Vector3(0, 0.08, -0.17), glow)
			box(Vector3(0.052, 0.012, 0.06), Vector3(0, 0.08, -0.05), glow)
		"blitz":   # small boxy SMG with a red top rail
			glow.albedo_color = Color(1.0, 0.3, 0.3)
			box(Vector3(0.055, 0.09, 0.24), Vector3(0, 0.06, -0.07), dark)
			tube(0.011, 0.08, Vector3(0, 0.07, -0.23), steel)
			box(Vector3(0.03, 0.18, 0.035), Vector3(0, -0.06, -0.02), grip)
			box(Vector3(0.02, 0.012, 0.2), Vector3(0, 0.11, -0.07), glow)
			box(Vector3(0.02, 0.06, 0.012), Vector3(0, 0.05, 0.08), dark)
		"boomer":  # pump shotgun with a wooden stock and pump
			glow.albedo_color = Color(1.0, 0.55, 0.15)
			tube(0.02, 0.5, Vector3(0, 0.075, -0.3), steel)
			tube(0.016, 0.36, Vector3(0, 0.04, -0.24), dark)
			box(Vector3(0.05, 0.05, 0.11), Vector3(0, 0.04, -0.28), wood)
			box(Vector3(0.05, 0.08, 0.14), Vector3(0, 0.06, -0.01), dark)
			box(Vector3(0.034, 0.1, 0.045), Vector3(0, -0.02, 0.05), grip, Vector3(-0.3, 0, 0))
			box(Vector3(0.045, 0.09, 0.24), Vector3(0, 0.03, 0.18), wood, Vector3(0.12, 0, 0))
			box(Vector3(0.008, 0.012, 0.012), Vector3(0, 0.1, -0.53), glow)
		"standard": # the everyday rifle: grey body, blue light
			glow.albedo_color = Color(0.35, 0.7, 1.0)
			box(Vector3(0.05, 0.08, 0.34), Vector3(0, 0.06, -0.1), grey)
			tube(0.012, 0.22, Vector3(0, 0.07, -0.37), dark)
			box(Vector3(0.032, 0.13, 0.05), Vector3(0, -0.04, -0.12), dark, Vector3(0.2, 0, 0))
			box(Vector3(0.034, 0.1, 0.045), Vector3(0, -0.02, 0.0), grip, Vector3(-0.25, 0, 0))
			box(Vector3(0.045, 0.08, 0.2), Vector3(0, 0.05, 0.16), dark)
			box(Vector3(0.025, 0.03, 0.08), Vector3(0, 0.115, -0.08), dark)
			box(Vector3(0.052, 0.01, 0.2), Vector3(0, 0.03, -0.1), glow)
		"talon":   # heavy battle rifle with a long top rail and green light
			glow.albedo_color = Color(0.4, 1.0, 0.5)
			box(Vector3(0.055, 0.09, 0.4), Vector3(0, 0.06, -0.12), dark)
			tube(0.014, 0.26, Vector3(0, 0.07, -0.45), steel)
			box(Vector3(0.03, 0.03, 0.06), Vector3(0, 0.07, -0.58), dark)
			box(Vector3(0.036, 0.12, 0.06), Vector3(0, -0.04, -0.14), dark)
			box(Vector3(0.034, 0.1, 0.045), Vector3(0, -0.02, 0.0), grip, Vector3(-0.25, 0, 0))
			box(Vector3(0.05, 0.1, 0.22), Vector3(0, 0.04, 0.18), grey)
			box(Vector3(0.03, 0.02, 0.36), Vector3(0, 0.115, -0.12), grey)
			box(Vector3(0.056, 0.012, 0.08), Vector3(0, 0.06, -0.3), glow)
		"longshot": # sniper with a big scope and a bipod
			glow.albedo_color = Color(0.9, 0.3, 1.0)
			tube(0.014, 0.6, Vector3(0, 0.07, -0.46), dark)
			box(Vector3(0.05, 0.07, 0.3), Vector3(0, 0.06, -0.05), grey)
			tube(0.028, 0.24, Vector3(0, 0.13, -0.08), dark)
			tube(0.032, 0.02, Vector3(0, 0.13, -0.2), glow)
			box(Vector3(0.012, 0.04, 0.02), Vector3(0, 0.1, -0.06), dark)
			box(Vector3(0.034, 0.1, 0.045), Vector3(0, -0.02, 0.03), grip, Vector3(-0.25, 0, 0))
			box(Vector3(0.045, 0.1, 0.26), Vector3(0, 0.04, 0.22), grey)
			box(Vector3(0.008, 0.12, 0.008), Vector3(-0.02, 0.0, -0.42), dark, Vector3(0, 0, 0.3))
			box(Vector3(0.008, 0.12, 0.008), Vector3(0.02, 0.0, -0.42), dark, Vector3(0, 0, -0.3))
		_:   # "rumble": heavy gun with a drum and a big handle
			glow.albedo_color = Color(1.0, 0.4, 0.1)
			box(Vector3(0.07, 0.1, 0.42), Vector3(0, 0.06, -0.12), dark)
			tube(0.02, 0.3, Vector3(0, 0.07, -0.48), steel)
			tube(0.03, 0.08, Vector3(0, 0.07, -0.62), dark)
			tube(0.07, 0.06, Vector3(0, -0.04, -0.12), grey, "x")
			box(Vector3(0.034, 0.1, 0.045), Vector3(0, -0.02, 0.06), grip, Vector3(-0.25, 0, 0))
			box(Vector3(0.02, 0.06, 0.14), Vector3(0, 0.13, -0.12), dark)
			box(Vector3(0.05, 0.1, 0.16), Vector3(0, 0.05, 0.18), grey)
			box(Vector3(0.074, 0.012, 0.16), Vector3(0, 0.1, -0.2), glow)
