extends Control
## PROFILE CUSTOM: pick the picture on your soldier and your ring color.

const Background = preload("res://scripts/background.gd")
const Profile = preload("res://scripts/profile.gd")
const Ranks = preload("res://scripts/ranks.gd")

var icon := 0
var ring := 0
var preview: Control
var icon_btns := []
var ring_btns := []
var saved_msg: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)
	var look := Profile.my_look()
	icon = look[0]
	ring = look[1]

	var title := Label.new()
	title.text = "PROFILE CUSTOM"
	title.position = Vector2(90, 40)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(title)

	# Left: big preview of your soldier, name and rank.
	var card := Panel.new()
	card.position = Vector2(90, 130)
	card.size = Vector2(380, 470)
	card.add_theme_stylebox_override("panel", _box(Color(0.04, 0.05, 0.09, 0.85), Color(1, 0.95, 0.5)))
	add_child(card)
	preview = Control.new()
	preview.position = card.position
	preview.size = card.size
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.draw.connect(_draw_preview)
	add_child(preview)

	# Right: pictures and ring colors.
	var right := VBoxContainer.new()
	right.position = Vector2(530, 130)
	right.add_theme_constant_override("separation", 14)
	add_child(right)
	right.add_child(_label("Picture on your soldier", 24))
	var ig := GridContainer.new()
	ig.columns = 4
	ig.add_theme_constant_override("h_separation", 12)
	ig.add_theme_constant_override("v_separation", 12)
	right.add_child(ig)
	for i in Profile.ICONS.size():
		var b := _choice_button()
		b.tooltip_text = Profile.ICONS[i]
		b.draw.connect(_draw_icon_button.bind(b, i))
		b.pressed.connect(func(): icon = i; _changed())
		ig.add_child(b)
		icon_btns.append(b)
	right.add_child(_label("Ring color", 24))
	var rg := GridContainer.new()
	rg.columns = 4
	rg.add_theme_constant_override("h_separation", 12)
	rg.add_theme_constant_override("v_separation", 12)
	right.add_child(rg)
	for i in Profile.RINGS.size():
		var b := _choice_button()
		b.tooltip_text = Profile.RING_NAMES[i]
		b.draw.connect(_draw_ring_button.bind(b, i))
		b.pressed.connect(func(): ring = i; _changed())
		rg.add_child(b)
		ring_btns.append(b)
	saved_msg = _label("", 18)
	saved_msg.add_theme_color_override("font_color", Color(0.6, 1, 0.6))
	right.add_child(saved_msg)

	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(90, 625)
	back.custom_minimum_size = Vector2(180, 54)
	back.add_theme_font_size_override("font_size", 26)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	add_child(back)


func _changed() -> void:
	Profile.save_my_look(icon, ring)
	saved_msg.text = "Saved! Your friends see it too when you play together."
	preview.queue_redraw()
	for b in icon_btns + ring_btns:
		b.queue_redraw()


func _draw_preview() -> void:
	var f := ThemeDB.fallback_font
	var w := preview.size.x
	var c := Vector2(w / 2, 190)
	var team_c := Color(0.3, 0.6, 1.0)
	preview.draw_circle(c, 90, team_c)
	preview.draw_line(c + Vector2(80, 0), c + Vector2(135, 0), Color(0.12, 0.12, 0.12), 26)
	preview.draw_arc(c, 98, 0, TAU, 64, Profile.RINGS[ring], 10)
	Profile.draw_icon(preview, icon, c, 90, Color(1, 1, 1, 0.95))
	var name: String = Engine.get_meta("account", "")
	preview.draw_string(f, Vector2(0, 350), name, HORIZONTAL_ALIGNMENT_CENTER, w, 34, Color.WHITE)
	var rank := Ranks.my_rank()
	preview.draw_string(f, Vector2(0, 392), Ranks.NAMES[rank], HORIZONTAL_ALIGNMENT_CENTER, w, 24, Ranks.color_of(rank))
	preview.draw_string(f, Vector2(0, 440), "%s  /  %s ring" % [Profile.ICONS[icon], Profile.RING_NAMES[ring]], HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 1, 1, 0.7))


func _draw_icon_button(b: Button, i: int) -> void:
	var c := b.size / 2
	b.draw_circle(c, 30, Color(0.3, 0.6, 1.0))
	if i == 0:
		b.draw_string(ThemeDB.fallback_font, Vector2(0, c.y + 6), "none", HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 16, Color(1, 1, 1, 0.8))
	Profile.draw_icon(b, i, c, 34, Color.WHITE)
	if i == icon:
		b.draw_rect(Rect2(Vector2(2, 2), b.size - Vector2(4, 4)), Color(1, 0.95, 0.5), false, 4)


func _draw_ring_button(b: Button, i: int) -> void:
	var c := b.size / 2
	b.draw_circle(c, 30, Color(0.3, 0.6, 1.0))
	b.draw_arc(c, 30, 0, TAU, 40, Profile.RINGS[i], 7)
	if i == ring:
		b.draw_rect(Rect2(Vector2(2, 2), b.size - Vector2(4, 4)), Color(1, 0.95, 0.5), false, 4)


func _choice_button() -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(84, 84)
	var sb := _box(Color(0.04, 0.05, 0.09, 0.8), Color(1, 1, 1, 0.25))
	for s in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(s, sb if s == "normal" else _box(Color(0.12, 0.14, 0.2, 0.9), Color(1, 1, 1, 0.5)))
	return b


func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	return sb


func _label(t: String, size: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l
