extends Control
## GUN board: every gun, grouped by type. Right now everyone has the STANDARD rifle;
## the other slots are waiting for the guns the player designs.

const Background = preload("res://scripts/background.gd")

# type -> list of guns. "ready": false = a free slot for a new gun.
const GUNS := [
	["PISTOLS", [{"name": "", "ready": false}, {"name": "", "ready": false}]],
	["SMGS", [{"name": "", "ready": false}, {"name": "", "ready": false}]],
	["SHOTGUNS", [{"name": "", "ready": false}]],
	["RIFLES", [{"name": "STANDARD", "ready": true, "info": "25 damage  -  4 shots a second"}, {"name": "", "ready": false}]],
	["SNIPERS", [{"name": "", "ready": false}]],
	["HEAVY", [{"name": "", "ready": false}]],
]


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)
	var title := _label("GUNS", 48)
	title.position = Vector2(90, 26)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	add_child(title)
	var sub := _label("Everyone plays with the STANDARD rifle for now. New guns will fill the empty slots.", 18)
	sub.position = Vector2(92, 92)
	add_child(sub)

	var cols := HBoxContainer.new()
	cols.position = Vector2(60, 140)
	cols.add_theme_constant_override("separation", 14)
	add_child(cols)
	for g in GUNS:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 10)
		col.custom_minimum_size = Vector2(180, 0)
		cols.add_child(col)
		var head := _label(g[0], 22)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.custom_minimum_size = Vector2(180, 0)
		head.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
		col.add_child(head)
		for gun in g[1]:
			col.add_child(_card(g[0], gun))

	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(90, 630)
	back.custom_minimum_size = Vector2(180, 50)
	back.add_theme_font_size_override("font_size", 24)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	add_child(back)


func _card(kind: String, gun: Dictionary) -> Control:
	var c := Panel.new()
	c.custom_minimum_size = Vector2(180, 130)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.14, 0.22, 0.85) if gun.ready else Color(0.05, 0.07, 0.1, 0.6)
	sb.border_color = Color(1, 0.85, 0.3) if gun.ready else Color(0.5, 0.6, 0.7, 0.5)
	sb.set_border_width_all(3 if gun.ready else 2)
	sb.set_corner_radius_all(8)
	c.add_theme_stylebox_override("panel", sb)
	c.draw.connect(func(): _draw_gun(c, kind, gun.ready))
	var nm := _label(gun.name if gun.ready else "NEW GUN SOON", 16 if gun.ready else 14)
	nm.position = Vector2(10, 100)
	nm.add_theme_color_override("font_color", Color.WHITE if gun.ready else Color(0.6, 0.65, 0.7))
	c.add_child(nm)
	if gun.ready:
		c.tooltip_text = gun.get("info", "")
		var eq := _label("EQUIPPED", 12)
		eq.position = Vector2(104, 8)
		eq.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		c.add_child(eq)
		var inf := _label(gun.get("info", ""), 11)
		inf.position = Vector2(10, 80)
		inf.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		c.add_child(inf)
	return c


## A simple side view of the gun type, drawn in code (our own shapes).
func _draw_gun(c: Control, kind: String, ready: bool) -> void:
	var col := Color(0.85, 0.88, 0.92) if ready else Color(0.35, 0.4, 0.45)
	var o := Vector2(90, 48)
	match kind:
		"PISTOLS":
			c.draw_rect(Rect2(o + Vector2(-26, -12), Vector2(48, 12)), col)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(2, 0), o + Vector2(20, 0), o + Vector2(26, 26), o + Vector2(12, 26)]), col)
		"SMGS":
			c.draw_rect(Rect2(o + Vector2(-38, -12), Vector2(70, 14)), col)
			c.draw_rect(Rect2(o + Vector2(-6, 2), Vector2(9, 22)), col)
			c.draw_rect(Rect2(o + Vector2(14, 2), Vector2(9, 14)), col)
			c.draw_rect(Rect2(o + Vector2(32, -8), Vector2(22, 4)), col)
		"SHOTGUNS":
			c.draw_rect(Rect2(o + Vector2(-60, -10), Vector2(90, 9)), col)
			c.draw_rect(Rect2(o + Vector2(-50, 0), Vector2(36, 6)), col)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(30, -10), o + Vector2(62, -4), o + Vector2(62, 12), o + Vector2(30, 0)]), col)
		"RIFLES":
			c.draw_rect(Rect2(o + Vector2(-62, -8), Vector2(40, 5)), col)
			c.draw_rect(Rect2(o + Vector2(-22, -14), Vector2(56, 16)), col)
			c.draw_rect(Rect2(o + Vector2(-8, 2), Vector2(10, 20)), col)
			c.draw_rect(Rect2(o + Vector2(12, 2), Vector2(8, 16)), col)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(34, -14), o + Vector2(64, -8), o + Vector2(64, 8), o + Vector2(34, 2)]), col)
		"SNIPERS":
			c.draw_rect(Rect2(o + Vector2(-72, -6), Vector2(70, 4)), col)
			c.draw_rect(Rect2(o + Vector2(-4, -10), Vector2(40, 12)), col)
			c.draw_rect(Rect2(o + Vector2(-2, -22), Vector2(30, 7)), col)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(36, -10), o + Vector2(70, -4), o + Vector2(70, 10), o + Vector2(36, 2)]), col)
		_:
			c.draw_rect(Rect2(o + Vector2(-66, -8), Vector2(110, 16)), col)
			c.draw_circle(o + Vector2(-4, 18), 13, col)
			c.draw_rect(Rect2(o + Vector2(44, -6), Vector2(22, 16)), col)
	if not ready:
		var f := ThemeDB.fallback_font
		c.draw_string(f, Vector2(0, 58), "+", HORIZONTAL_ALIGNMENT_CENTER, 180, 34, Color(1, 1, 1, 0.5))


func _label(t: String, size: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l
