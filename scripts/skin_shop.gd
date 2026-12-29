extends "res://scripts/gun_screen.gd"
## SKIN SHOP
## Top: the FEATURED BUNDLE (several skins for one price, until its end date).
## Bottom: DAILY OFFERS, 4 random skins that change every day at midnight.
## Bought skins go on in the GUN board (right click the gun).

const Abilities = preload("res://scripts/abilities.gd")

var coins_lbl: Label
var msg: Label
var timer_lbl: Label
var bundle_box: Panel
var daily_row: HBoxContainer


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)
	var title := _label("SKIN SHOP", 40)
	title.position = Vector2(60, 8)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	add_child(title)
	coins_lbl = _label("", 28)
	coins_lbl.position = Vector2(1040, 16)
	coins_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	add_child(coins_lbl)

	bundle_box = Panel.new()
	bundle_box.position = Vector2(40, 64)
	bundle_box.size = Vector2(1200, 330)
	add_child(bundle_box)

	var dh := _label("DAILY OFFERS", 22)
	dh.position = Vector2(470, 404)
	add_child(dh)
	timer_lbl = _label("", 22)
	timer_lbl.position = Vector2(660, 404)
	timer_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	add_child(timer_lbl)
	daily_row = HBoxContainer.new()
	daily_row.position = Vector2(40, 440)
	daily_row.add_theme_constant_override("separation", 16)
	add_child(daily_row)

	msg = _label("", 20)
	msg.position = Vector2(300, 660)
	add_child(msg)
	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(40, 652)
	back.custom_minimum_size = Vector2(160, 44)
	back.add_theme_font_size_override("font_size", 22)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://shop_menu.tscn"))
	add_child(back)
	_fill()


func _process(_d: float) -> void:
	# time left until the daily offers change (local midnight)
	var t := Time.get_datetime_dict_from_system()
	var left: int = 86400 - (int(t.hour) * 3600 + int(t.minute) * 60 + int(t.second))
	timer_lbl.text = "%02d:%02d:%02d" % [left / 3600, (left / 60) % 60, left % 60]
	if get_meta("day", "") != Time.get_date_string_from_system():
		_fill()   # a new day: new offers


func _fill() -> void:
	set_meta("day", Time.get_date_string_from_system())
	coins_lbl.text = "%d SF" % Abilities.my_coins()
	_fill_bundle()
	for c in daily_row.get_children():
		c.queue_free()
	var offers: Array = Guns.daily_offers()
	for i in 4:
		if i < offers.size():
			var p: PackedStringArray = offers[i].split(":")
			daily_row.add_child(_daily_card(p[0], p[1]))
		else:
			daily_row.add_child(_soon_card())


func _style(border: Color, bg := Color(0.04, 0.07, 0.12, 0.92)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	return sb


func _fill_bundle() -> void:
	for c in bundle_box.get_children():
		c.queue_free()
	bundle_box.add_theme_stylebox_override("panel", _style(Color(1, 0.85, 0.3, 0.9), Color(0.05, 0.05, 0.12, 0.9)))
	var b: Dictionary = Guns.featured_bundle()
	var tag := _label("FEATURED BUNDLE", 16)
	tag.position = Vector2(24, 18)
	tag.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	bundle_box.add_child(tag)
	if b.is_empty():
		var nm := _label("NEW BUNDLE COMING SOON", 40)
		nm.position = Vector2(24, 120)
		bundle_box.add_child(nm)
		var info := _label("A set of new skins will be sold here.", 20)
		info.position = Vector2(24, 180)
		info.add_theme_color_override("font_color", Color(0.8, 0.85, 0.95))
		bundle_box.add_child(info)
		return
	var x0 := 24
	if b.has("image") and ResourceLoader.exists(str(b.image)):   # the bundle's picture; click it to see it big
		var pic := TextureRect.new()
		pic.texture = load(str(b.image))
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.position = Vector2(12, 12)
		pic.size = Vector2(540, 306)
		pic.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pic.tooltip_text = "Click to see it big"
		pic.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_show_big(pic.texture))
		bundle_box.add_child(pic)
		tag.move_to_front()
		tag.position = Vector2(576, 18)
		x0 = 576
	var nm2 := _label(str(b.name), 36)
	nm2.position = Vector2(x0, 44)
	bundle_box.add_child(nm2)
	var ends := _label("Until " + str(b.get("ends", "")), 16)
	ends.position = Vector2(x0, 92)
	ends.add_theme_color_override("font_color", Color(0.8, 0.85, 0.95))
	bundle_box.add_child(ends)
	var row := HBoxContainer.new()
	row.position = Vector2(x0, 130)
	row.add_theme_constant_override("separation", 10)
	bundle_box.add_child(row)
	var items: Array = b.get("skins", [])
	var all_owned := true
	var cw: int = clampi(int((1176.0 - x0) / maxf(items.size(), 1)) - 10, 100, 360)
	for it in items:
		var p: PackedStringArray = str(it).split(":")
		if not Guns.owns_skin(p[0], p[1]):
			all_owned = false
		var cell := Panel.new()
		cell.custom_minimum_size = Vector2(cw, 180)
		cell.add_theme_stylebox_override("panel", _style(Color(0.6, 0.7, 0.85, 0.5)))
		cell.add_child(_preview(p[0], p[1], Vector2(cw - 12, 130)))
		var l := _label(Guns.item_name(p[0], p[1]), 15 if cw > 160 else 12)
		l.position = Vector2(8, 128 if cw <= 160 else 152)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(cw - 12, 0)
		cell.add_child(l)
		row.add_child(cell)
	var buy := Button.new()
	buy.position = Vector2(960, 40)
	buy.custom_minimum_size = Vector2(216, 56)
	buy.add_theme_font_size_override("font_size", 24)
	if all_owned:
		buy.text = "OWNED"
		buy.disabled = true
	else:
		buy.text = "%d SF" % int(b.get("price", 0))
		buy.pressed.connect(func(): _buy_bundle(b))
	bundle_box.add_child(buy)


func _daily_card(id: String, sk: String) -> Control:
	var own: bool = Guns.owns_skin(id, sk)
	var price: int = Guns.price_of(id, sk)
	var c := Panel.new()
	c.custom_minimum_size = Vector2(288, 196)
	c.add_theme_stylebox_override("panel", _style(Color(0.4, 1.0, 0.5) if own else Color(0.55, 0.65, 0.75, 0.7)))
	c.add_child(_preview(id, sk, Vector2(276, 110)))
	var nm := _label("%s %s" % [Guns.SKINS[sk].name, Guns.LIST.get(id, Guns.KNIFE).name], 18)
	nm.position = Vector2(12, 126)
	c.add_child(nm)
	var b := Button.new()
	b.position = Vector2(150, 150)
	b.custom_minimum_size = Vector2(126, 36)
	b.add_theme_font_size_override("font_size", 17)
	if own:
		b.text = "OWNED"
		b.disabled = true
	else:
		b.text = "%d SF" % price
		b.pressed.connect(func(): _buy(id, sk, price))
	c.add_child(b)
	return c


func _soon_card() -> Control:
	var c := Panel.new()
	c.custom_minimum_size = Vector2(288, 196)
	c.add_theme_stylebox_override("panel", _style(Color(0.45, 0.5, 0.6, 0.5), Color(0.03, 0.05, 0.08, 0.8)))
	var l := _label("COMING SOON", 22)
	l.position = Vector2(0, 80)
	l.custom_minimum_size = Vector2(288, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	c.add_child(l)
	return c


func _buy(id: String, sk: String, price: int) -> void:
	if Abilities.my_coins() < price:
		msg.text = "Not enough SF. You need %d SF." % price
		return
	Abilities.add_coins(-price)
	Guns.give_skin(id, sk)
	if Guns.owns_skin(id, sk):
		msg.text = "You bought %s! Put it on in GUN (right click the gun)." % Guns.SKINS[sk].name
	else:
		Abilities.add_coins(price)   # could not save: give the SF back
		msg.text = "Could not buy it. Try again."
	_fill()


func _buy_bundle(b: Dictionary) -> void:
	var price := int(b.get("price", 0))
	if Abilities.my_coins() < price:
		msg.text = "Not enough SF. You need %d SF." % price
		return
	Abilities.add_coins(-price)
	for it in b.get("skins", []):
		var p: PackedStringArray = str(it).split(":")
		Guns.give_skin(p[0], p[1])
	msg.text = "You bought the %s bundle! Put the skins on in GUN (right click a gun)." % str(b.name)
	_fill()


## The bundle picture, full screen (click anywhere to close).
func _show_big(tex: Texture2D) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.85)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var pic := TextureRect.new()
	pic.texture = tex
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.add_child(pic)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			dim.queue_free())
