extends Control
## SHOP: pick what to shop for. SNATCHER = the Snatcher shop, SKIN = gun skins.

const Background = preload("res://scripts/background.gd")
const Abilities = preload("res://scripts/abilities.gd")


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)
	var title := _label("SHOP", 56)
	title.position = Vector2(90, 30)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	add_child(title)
	var coins := _label("%d SF" % Abilities.my_coins(), 30)
	coins.position = Vector2(1000, 44)
	coins.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	add_child(coins)
	var sn := _big_button("SNATCHER", "Buy new Snatchers", Vector2(260, 220), Color(0.25, 0.55, 1.0), "res://shop.tscn")
	sn.icon = load("res://snatcher_icon.png")   # person's Snatcher picture
	sn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	sn.add_theme_font_size_override("font_size", 38)
	var sk := _big_button("SKIN", "Buy skins for your guns", Vector2(680, 220), Color(1.0, 0.55, 0.2), "res://skin_shop.tscn")
	sk.icon = load("res://skin_icon.png")   # a spray paint can (made for the person)
	sk.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sk.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	sk.add_theme_font_size_override("font_size", 38)
	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(90, 638)
	back.custom_minimum_size = Vector2(180, 50)
	back.add_theme_font_size_override("font_size", 24)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	add_child(back)


func _big_button(text: String, info: String, pos: Vector2, col: Color, scene: String) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = Vector2(340, 240)
	b.add_theme_font_size_override("font_size", 44)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r * 0.35, col.g * 0.35, col.b * 0.35, 0.92)
	sb.border_color = col
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(14)
	var hv: StyleBoxFlat = sb.duplicate()
	hv.bg_color = Color(col.r * 0.55, col.g * 0.55, col.b * 0.55, 0.95)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", hv)
	b.pressed.connect(func(): get_tree().change_scene_to_file(scene))
	add_child(b)
	var l := _label(info, 18)
	l.position = pos + Vector2(0, 252)
	l.custom_minimum_size = Vector2(340, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	return b


func _label(t: String, size: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l
