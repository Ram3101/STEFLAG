extends Control
## SHOP: buy abilities with coins, and pick the one you use (F in a match).

const Background = preload("res://scripts/background.gd")
const Abilities = preload("res://scripts/abilities.gd")

var coins_label: Label
var msg: Label
var row: HBoxContainer


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)

	var title := _label("SHOP", 48)
	title.position = Vector2(90, 30)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	add_child(title)
	var sub := _label("Abilities: press F in a match (phone: SKILL button). Pick one to use.", 18)
	sub.position = Vector2(92, 98)
	add_child(sub)
	coins_label = _label("", 30)
	coins_label.position = Vector2(900, 40)
	coins_label.add_theme_color_override("font_color", Color(1, 0.85, 0.25))
	add_child(coins_label)

	row = HBoxContainer.new()
	row.position = Vector2(90, 150)
	row.add_theme_constant_override("separation", 16)
	add_child(row)

	msg = _label("", 20)
	msg.position = Vector2(92, 560)
	add_child(msg)
	var how := _label("Earn coins in every match: win 100, draw 60, lose 40, +5 a kill, +20 a flag.", 17)
	how.position = Vector2(92, 590)
	how.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	add_child(how)

	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(90, 630)
	back.custom_minimum_size = Vector2(180, 50)
	back.add_theme_font_size_override("font_size", 24)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	add_child(back)
	_refresh()


func _refresh() -> void:
	coins_label.text = "COINS: %d" % Abilities.my_coins()
	for c in row.get_children():
		c.queue_free()
	var owned := Abilities.owned()
	var mine := Abilities.my_ability()
	for id in Abilities.LIST:
		row.add_child(_card(id, id in owned, id == mine))


func _card(id: String, have: bool, equipped: bool) -> PanelContainer:
	var a: Dictionary = Abilities.LIST[id]
	var col: Color = a.color
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(205, 390)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.09, 0.9)
	sb.border_color = Color(1, 0.95, 0.5) if equipped else Color(col, 0.6)
	sb.set_border_width_all(4 if equipped else 2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)
	var pic := Control.new()
	pic.custom_minimum_size = Vector2(180, 110)
	pic.draw.connect(func():
		var c := Vector2(90, 55)
		pic.draw_circle(c, 46, Color(col, 0.25))
		pic.draw_arc(c, 46, 0, TAU, 48, col, 4)
		draw_ability_icon(pic, id, c, col))
	v.add_child(pic)
	var n := _label(a.name, 26)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_theme_color_override("font_color", col)
	v.add_child(n)
	var d := _label(a.desc, 16)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD
	d.custom_minimum_size = Vector2(180, 70)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(d)
	var cd := _label("Wait %d s to use again" % int(a.cd), 14)
	cd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cd.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	v.add_child(cd)
	var b := Button.new()
	b.custom_minimum_size = Vector2(180, 48)
	b.add_theme_font_size_override("font_size", 20)
	if equipped:
		b.text = "EQUIPPED"
		b.disabled = true
	elif have:
		b.text = "EQUIP"
		b.pressed.connect(func():
			Abilities.equip(id)
			msg.text = "%s is ready. Press F in a match." % a.name
			_refresh())
	else:
		b.text = "BUY  %d" % a.price
		b.disabled = Abilities.my_coins() < a.price
		b.pressed.connect(func():
			var err := Abilities.buy(id)
			msg.text = err if err != "" else "You bought %s! It is equipped." % a.name
			_refresh())
	v.add_child(b)
	return card


## Small picture for each ability (also used in the match HUD).
static func draw_ability_icon(ci: CanvasItem, id: String, c: Vector2, col: Color, s := 1.0) -> void:
	match id:
		"dash":
			for i in 3:
				var x := c.x - 22 * s + i * 14 * s
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x, c.y - 16 * s), Vector2(x + 16 * s, c.y), Vector2(x, c.y + 16 * s)]), Color(col, 0.5 + i * 0.25))
		"shield":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-20, -22) * s, c + Vector2(20, -22) * s, c + Vector2(20, 2) * s, c + Vector2(0, 24) * s, c + Vector2(-20, 2) * s]), col)
		"heal":
			ci.draw_rect(Rect2(c - Vector2(7, 22) * s, Vector2(14, 44) * s), col)
			ci.draw_rect(Rect2(c - Vector2(22, 7) * s, Vector2(44, 14) * s), col)
		"rapid":
			for i in 3:
				ci.draw_rect(Rect2(c + Vector2(-22 + i * 2, -14 + i * 12) * s, Vector2(30, 6) * s), col)
				ci.draw_circle(c + Vector2(12 + i * 2, -11 + i * 12) * s, 5 * s, col)
		"ghost":
			ci.draw_circle(c + Vector2(0, -6) * s, 18 * s, col)
			ci.draw_rect(Rect2(c + Vector2(-18, -6) * s, Vector2(36, 24) * s), col)
			ci.draw_circle(c + Vector2(-7, -8) * s, 4 * s, Color(0.05, 0.05, 0.1))
			ci.draw_circle(c + Vector2(7, -8) * s, 4 * s, Color(0.05, 0.05, 0.1))


func _label(t: String, size: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l
