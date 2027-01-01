extends Control
## CHARACTER SHOP: buy characters with coins (KAI is free). You pick who you play
## on the pick screen before each match. Coins come from matches.

const Background = preload("res://scripts/background.gd")
const Abilities = preload("res://scripts/abilities.gd")

const FACES := {"dash": "res://kai_face.png", "shield": "res://bruno_face.png", "heal": "res://mia_face.png", "rapid": "res://rex_face.png", "ghost": "res://shade_face.png", "water": "res://kiff_face.png", "nature": "res://nayar_face.png", "eyes": "res://assox_face.png", "wolf": "res://fenir_face.png", "ninja": "res://annie_face.png", "steel": "res://bastion_face.png", "scan": "res://vex_face.png", "chain": "res://reel_face.png", "grav": "res://rio_face.png", "volt": "res://migu_face.png", "void": "res://nexus_face.png", "toxic": "res://heza_face.png", "fox": "res://astrat_face.png", "iron": "res://gallahad_face.png", "reaper": "res://thanatos_face.png", "angel": "res://azrael_face.png", "anubis": "res://nekhbet_face.png"}   # characters that have a 3D model
var msg: Label
var row: HBoxContainer
var coins_lbl: Label


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)

	var title := _label("SHOP", 48)
	title.position = Vector2(90, 30)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	add_child(title)
	var sub := _label("SNATCHERS: the 5 starter Snatchers are free for everyone. New Snatchers will come here. Pick your Snatcher before each match.", 18)
	sub.position = Vector2(92, 98)
	add_child(sub)
	coins_lbl = _label("", 30)
	coins_lbl.position = Vector2(900, 40)
	coins_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	add_child(coins_lbl)

	# cards in a row you can scroll sideways (mouse wheel or drag the bar) when there are more characters
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(90, 150)
	scroll.size = Vector2(1110, 470)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	scroll.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				scroll.scroll_horizontal += 120
			elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
				scroll.scroll_horizontal -= 120)
	row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	scroll.add_child(row)

	msg = _label("", 20)
	msg.position = Vector2(300, 640)
	add_child(msg)

	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(90, 650)
	back.custom_minimum_size = Vector2(180, 50)
	back.add_theme_font_size_override("font_size", 24)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://shop_menu.tscn"))
	add_child(back)
	_refresh()


func _refresh() -> void:
	for c in row.get_children():
		c.queue_free()
	coins_lbl.text = "%d SF" % Abilities.my_coins()
	var own := Abilities.owned()
	for id in Abilities.ids():
		row.add_child(_card(id, id in own))


func _card(id: String, picked: bool) -> PanelContainer:
	var a: Dictionary = Abilities.LIST[id]
	var col: Color = a.color
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(240, 455)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.09, 0.9)
	sb.border_color = Color(1, 0.95, 0.5) if picked else Color(col, 0.6)
	sb.set_border_width_all(4 if picked else 2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	var pic := Control.new()
	pic.custom_minimum_size = Vector2(216, 126)
	var face: Texture2D = load(FACES[id]) if FACES.has(id) and ResourceLoader.exists(FACES[id]) else null
	pic.draw.connect(func():
		var c := Vector2(108, 62)
		if face:   # mini face picture of the character's 3D model
			pic.draw_circle(c, 62, col)
			pic.draw_texture_rect(face, Rect2(c - Vector2(58, 58), Vector2(116, 116)), false)
			pic.draw_circle(c + Vector2(-52, 44), 20, Color(0.05, 0.06, 0.1))
			draw_ability_icon(pic, id, c + Vector2(-52, 44), col, 0.55)
			return
		pic.draw_circle(c, 58, Color(col, 0.18))
		pic.draw_circle(c, 40, Color(0.3, 0.55, 1.0))           # soldier
		pic.draw_circle(c, 17, col)                            # character mark
		pic.draw_arc(c, 17, 0, TAU, 24, Color(0, 0, 0, 0.5), 2)
		pic.draw_line(c, c + Vector2(56, 0), Color(0.12, 0.12, 0.12), 8)   # gun
		pic.draw_circle(c + Vector2(-52, 44), 20, Color(0.05, 0.06, 0.1))
		draw_ability_icon(pic, id, c + Vector2(-52, 44), col, 0.55))
	v.add_child(pic)
	var n := _label(a.char, 30)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_theme_color_override("font_color", col)
	v.add_child(n)
	var ri: Dictionary = Abilities.role_of(a.role)
	var rl := _label(ri.name, 18)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.add_theme_color_override("font_color", ri.color)
	v.add_child(rl)
	var ab := _label("Ability: " + a.name, 15)
	ab.autowrap_mode = TextServer.AUTOWRAP_WORD
	ab.custom_minimum_size = Vector2(216, 0)
	ab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ab)
	# the skills text sits in its own box (scroll it if it is long), so the button always shows
	var ds := ScrollContainer.new()
	ds.custom_minimum_size = Vector2(216, 150)
	ds.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(ds)
	var d := _label(a.desc.replace(".  ", ".\n"), 14)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD
	d.custom_minimum_size = Vector2(204, 0)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	d.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	ds.add_child(d)
	var b := Button.new()
	b.custom_minimum_size = Vector2(216, 48)
	b.add_theme_font_size_override("font_size", 20)
	if picked:
		b.text = "FREE - OWNED" if id in Abilities.STARTERS else "OWNED"
		b.disabled = true
	else:
		b.text = "BUY  %d SF" % a.price
		b.pressed.connect(func():
			var err := Abilities.buy(id)
			if err != "":
				msg.text = err
			else:
				msg.text = "You bought %s! Pick %s on the pick screen before a match." % [a.char, a.char]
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
		"rapid":   # REX: a sun
			ci.draw_circle(c, 11 * s, col)
			for i in 8:
				var v := Vector2.from_angle(i * TAU / 8)
				ci.draw_line(c + v * 15 * s, c + v * 23 * s, col, 4 * s)
		"water":   # KIFF: a water drop
			ci.draw_circle(c + Vector2(0, 6) * s, 15 * s, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-13, 0) * s, c + Vector2(0, -24) * s, c + Vector2(13, 0) * s]), col)
			ci.draw_circle(c + Vector2(-5, 6) * s, 4 * s, Color(1, 1, 1, 0.7))
		"eyes":   # ASSOX: a golden eye
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-24, 0) * s, c + Vector2(-10, -12) * s, c + Vector2(10, -12) * s, c + Vector2(24, 0) * s, c + Vector2(10, 12) * s, c + Vector2(-10, 12) * s]), col)
			ci.draw_circle(c, 9 * s, Color(0.15, 0.08, 0.02))
			ci.draw_circle(c, 4 * s, Color(1, 0.95, 0.7))
		"wolf":   # FENIR: a wolf head
			ci.draw_circle(c + Vector2(0, 4) * s, 14 * s, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -2) * s, c + Vector2(-11, -24) * s, c + Vector2(-2, -8) * s]), col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(14, -2) * s, c + Vector2(11, -24) * s, c + Vector2(2, -8) * s]), col)
			ci.draw_circle(c + Vector2(-6, 0) * s, 3 * s, Color(1, 0.3, 0.1))
			ci.draw_circle(c + Vector2(6, 0) * s, 3 * s, Color(1, 0.3, 0.1))
			ci.draw_circle(c + Vector2(0, 10) * s, 4 * s, Color(0.1, 0.1, 0.1))
		"scan":   # VEX: a radio with signal waves
			ci.draw_rect(Rect2(c + Vector2(-8, -8) * s, Vector2(16, 26) * s), col.darkened(0.3))
			ci.draw_rect(Rect2(c + Vector2(-5, -4) * s, Vector2(10, 8) * s), col)
			ci.draw_line(c + Vector2(4, -8) * s, c + Vector2(4, -22) * s, col, 2 * s)
			for k in 2:
				ci.draw_arc(c + Vector2(4, -22) * s, (6 + k * 5) * s, -1.2, 0.2, 8, col, 2 * s)
		"volt":   # MIGU: a lightning bolt
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(4, -26) * s, c + Vector2(-12, 2) * s, c + Vector2(-1, 2) * s, c + Vector2(-6, 26) * s, c + Vector2(12, -4) * s, c + Vector2(1, -4) * s]), col)
		"fox":   # ASTRAT: a fox head
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-18, -18) * s, c + Vector2(-7, -6) * s, c + Vector2(7, -6) * s, c + Vector2(18, -18) * s, c + Vector2(16, 4) * s, c + Vector2(0, 18) * s, c + Vector2(-16, 4) * s]), col)
			ci.draw_circle(c + Vector2(-6, 0) * s, 2.5 * s, Color(0.1, 0.1, 0.1))
			ci.draw_circle(c + Vector2(6, 0) * s, 2.5 * s, Color(0.1, 0.1, 0.1))
		"toxic":   # HEZA: a glowing flask
			ci.draw_circle(c + Vector2(0, 6) * s, 13 * s, col)
			ci.draw_rect(Rect2(c + Vector2(-5, -20) * s, Vector2(10, 16) * s), col)
			ci.draw_rect(Rect2(c + Vector2(-7, -22) * s, Vector2(14, 4) * s), col.darkened(0.4))
		"void":   # NEXUS: two portals linked
			ci.draw_arc(c + Vector2(-11, 0) * s, 10 * s, 0, TAU, 16, col, 3 * s)
			ci.draw_arc(c + Vector2(11, 0) * s, 10 * s, 0, TAU, 16, col, 3 * s)
			ci.draw_line(c + Vector2(-4, -3) * s, c + Vector2(4, 3) * s, col, 2 * s)
		"grav":   # RIO: a gravity well, rings around a dark core
			ci.draw_circle(c, 7 * s, col.darkened(0.6))
			for k in 3:
				ci.draw_arc(c, (11 + k * 6) * s, k * 0.9, k * 0.9 + 4.2, 16, Color(col, 1.0 - k * 0.25), 2.5 * s)
		"chain":   # REEL: chain links and a grapple hook
			for k in 3:
				ci.draw_arc(c + Vector2(-12 + k * 9, -14 + k * 9) * s, 6 * s, 0, TAU, 12, col, 3 * s)
			ci.draw_line(c + Vector2(8, 8) * s, c + Vector2(12, 18) * s, col, 3 * s)
			for k in [-1, 0, 1]:
				ci.draw_line(c + Vector2(12, 18) * s, c + Vector2(12 + k * 9, 26 - absi(k) * 6) * s, Color(1, 0.55, 0.15), 3 * s)
		"steel":   # BASTION: a steel fist
			ci.draw_rect(Rect2(c + Vector2(-14, -14) * s, Vector2(28, 26) * s), col)
			for k in 3:
				ci.draw_line(c + Vector2(-14, -6 + k * 7) * s, c + Vector2(14, -6 + k * 7) * s, col.darkened(0.5), 2 * s)
			ci.draw_rect(Rect2(c + Vector2(-10, 12) * s, Vector2(20, 10) * s), col.darkened(0.3))
			ci.draw_circle(c + Vector2(0, 17) * s, 3 * s, Color(1, 0.5, 0.1))
		"iron":   # GALLAHAD: a sword
			ci.draw_line(c + Vector2(0, -26) * s, c + Vector2(0, 12) * s, col, 5 * s)
			ci.draw_line(c + Vector2(-12, 12) * s, c + Vector2(12, 12) * s, Color(0.9, 0.7, 0.3), 4 * s)
			ci.draw_line(c + Vector2(0, 12) * s, c + Vector2(0, 24) * s, Color(0.45, 0.3, 0.2), 4 * s)
		"ninja":   # ANNIE: a kunai
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -26) * s, c + Vector2(9, -4) * s, c + Vector2(0, 2) * s, c + Vector2(-9, -4) * s]), col)
			ci.draw_rect(Rect2(c + Vector2(-3, 2) * s, Vector2(6, 14) * s), col.darkened(0.4))
			ci.draw_arc(c + Vector2(0, 21) * s, 5 * s, 0, TAU, 12, col, 2.5 * s)
		"nature":   # NAYAR: a leaf
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -24) * s, c + Vector2(16, -4) * s, c + Vector2(10, 14) * s, c + Vector2(0, 22) * s, c + Vector2(-10, 14) * s, c + Vector2(-16, -4) * s]), col)
			ci.draw_line(c + Vector2(0, -18) * s, c + Vector2(0, 24) * s, Color(0.1, 0.3, 0.1), 3 * s)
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
