extends Control
## GUN board: every gun, in two parts. SMALL = pistols, BIG = everything else.
## You carry one of each in a match (1 = big, 2 = small). Click a gun to take it.

const Background = preload("res://scripts/background.gd")
const Guns = preload("res://scripts/guns.gd")
const GunModel = preload("res://scripts/gun_model.gd")

var cards := {}   # gun id -> card
var skin_box: Control = null   # the skin panel (right click a gun)
var skin_tab := "skin"         # which tab of that panel: "skin" or "buddy"


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)
	var title := _label("GUNS", 48)
	title.position = Vector2(90, 20)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	add_child(title)
	var sub := _label("You carry 1 SMALL gun, 1 BIG gun and the knife. Click a gun to take it. Right click a gun for its skins.  In the match: 1 = big, 2 = small, 3 = knife.", 17)
	sub.position = Vector2(92, 84)
	add_child(sub)

	_part("SMALL", Guns.SMALL_TYPES, Vector2(40, 122), Vector2(214, 500))
	_part("BIG", Guns.BIG_TYPES, Vector2(270, 122), Vector2(980, 380))
	_part("MELEE", ["KNIVES"], Vector2(270, 522), Vector2(214, 160))

	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(90, 638)
	back.custom_minimum_size = Vector2(180, 50)
	back.add_theme_font_size_override("font_size", 24)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	add_child(back)
	_refresh()


## One framed part (SMALL or BIG) with a column for each gun type.
func _part(title: String, types: Array, pos: Vector2, size: Vector2) -> void:
	var frame := Panel.new()
	frame.position = pos
	frame.size = size
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(0.02, 0.04, 0.08, 0.45)
	fs.border_color = Color(1, 1, 1, 0.75)
	fs.set_border_width_all(2)
	fs.set_corner_radius_all(10)
	frame.add_theme_stylebox_override("panel", fs)
	add_child(frame)
	var t := _label(title, 22)
	t.position = pos + Vector2(14, -14)
	t.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	add_child(t)
	var cols := HBoxContainer.new()
	cols.position = pos + Vector2(14, 22)
	cols.add_theme_constant_override("separation", 12)
	add_child(cols)
	for ty in types:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 8)
		cols.add_child(col)
		var head := _label(ty, 20)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.custom_minimum_size = Vector2(180, 0)
		head.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
		col.add_child(head)
		if ty == "KNIVES":
			cards["knife"] = _card("knife")
			col.add_child(cards["knife"])
		for id in Guns.LIST:
			if Guns.get_gun(id).type == ty:
				var c := _card(id)
				cards[id] = c
				col.add_child(c)


func _card(id: String) -> Control:
	var gun: Dictionary = Guns.get_gun(id)
	var c := Panel.new()
	c.custom_minimum_size = Vector2(180, 104)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var pv := _preview(id, Guns.skin_of(id), Vector2(168, 46), Guns.buddy(id))
	pv.name = "Prev"
	pv.position = Vector2(6, 14)
	c.add_child(pv)
	var nm := _label(gun.name, 17)
	nm.position = Vector2(10, 78)
	c.add_child(nm)
	var inf := _label(gun.info, 12)
	inf.position = Vector2(10, 62)
	inf.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
	c.add_child(inf)
	var eq := _label("EQUIPPED", 12)
	eq.name = "Eq"
	eq.position = Vector2(104, 8)
	eq.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	c.add_child(eq)
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and id != "knife":
			Guns.equip(id)
			_refresh()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			_open_skins(id))
	return c


## A small 3D picture of the gun model (drawn once).
func _preview(id: String, skin := "default", sz := Vector2(168, 60), bud := "") -> Control:
	var box := SubViewportContainer.new()
	box.position = Vector2(6, 22)
	box.size = sz
	box.stretch = true
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	box.add_child(vp)
	var g := GunModel.make(id, skin, bud)
	vp.add_child(g)
	# how big is the gun? fit it in the picture
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for m in g.get_children():
		var a: AABB = m.transform * m.mesh.get_aabb()
		lo = lo.min(a.position)
		hi = hi.max(a.end)
	var mid := (lo + hi) / 2.0
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH   # fit the length in the width, whatever the picture's shape
	cam.size = maxf((hi.z - lo.z) * 1.18, (hi.y - lo.y) * 1.25 * sz.x / sz.y)
	vp.add_child(cam)
	cam.look_at_from_position(mid + Vector3(-1.0, 0.12, 0.0), mid, Vector3.UP)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -70, 0)
	sun.light_energy = 1.4
	vp.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, 110, 0)
	fill.light_energy = 0.5
	vp.add_child(fill)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.75, 0.85)
	env.environment.ambient_light_energy = 0.8
	vp.add_child(env)
	return box


func _refresh() -> void:
	for id in cards:
		var on: bool = id == Guns.my_small() or id == Guns.my_big() or id == "knife"
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.14, 0.22, 0.9) if on else Color(0.05, 0.08, 0.12, 0.7)
		sb.border_color = Color(1, 0.85, 0.3) if on else Color(0.55, 0.65, 0.75, 0.6)
		sb.set_border_width_all(3 if on else 2)
		sb.set_corner_radius_all(8)
		cards[id].add_theme_stylebox_override("panel", sb)
		cards[id].get_node("Eq").visible = on


## A simple side view of the gun type, drawn in code (our own shapes).
func _draw_gun(c: Control, kind: String, ready: bool) -> void:
	var col := Color(0.85, 0.88, 0.92) if ready else Color(0.35, 0.4, 0.45)
	var o := Vector2(90, 48)
	match kind:
		"PISTOLS":
			c.draw_rect(Rect2(o + Vector2(-26, -12), Vector2(48, 12)), col)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(2, 0), o + Vector2(20, 0), o + Vector2(26, 26), o + Vector2(12, 26)]), col)
		"shorty":   # short double barrel
			c.draw_rect(Rect2(o + Vector2(-30, -12), Vector2(46, 6)), col)
			c.draw_rect(Rect2(o + Vector2(-30, -5), Vector2(46, 6)), col)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(14, -12), o + Vector2(30, -8), o + Vector2(38, 22), o + Vector2(24, 24), o + Vector2(14, 2)]), col)
		"revolver":
			c.draw_rect(Rect2(o + Vector2(-36, -11), Vector2(40, 7)), col)
			c.draw_circle(o + Vector2(10, -6), 9, col)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(14, -10), o + Vector2(26, -8), o + Vector2(34, 22), o + Vector2(20, 24), o + Vector2(16, 2)]), col)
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


func _label(t: String, size: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l


## Right click a gun: a panel with the skins of that gun I own. Click one to put it on.
func _open_skins(id: String) -> void:
	_close_skins()
	var gun: Dictionary = Guns.get_gun(id)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			_close_skins())
	add_child(dim)
	skin_box = dim
	var pan := Panel.new()
	pan.position = Vector2(190, 140)
	pan.size = Vector2(900, 420)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.07, 0.12, 0.97)
	sb.border_color = Color(1, 0.85, 0.3)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	pan.add_theme_stylebox_override("panel", sb)
	dim.add_child(pan)
	var t := _label(gun.name, 30)
	t.position = Vector2(24, 14)
	t.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	pan.add_child(t)
	var x := Button.new()
	x.text = "X"
	x.position = Vector2(846, 12)
	x.custom_minimum_size = Vector2(40, 40)
	x.add_theme_font_size_override("font_size", 22)
	x.pressed.connect(_close_skins)
	pan.add_child(x)
	# two tabs: SKIN and BUDDY (the knife has no buddy)
	var tabs := ["skin"] if id == "knife" else ["skin", "buddy"]
	var tx := 420
	for tb in tabs:
		var b := Button.new()
		b.text = "SKIN" if tb == "skin" else "BUDDY"
		b.position = Vector2(tx, 14)
		b.custom_minimum_size = Vector2(150, 42)
		b.add_theme_font_size_override("font_size", 20)
		var on_tab: bool = tb == skin_tab
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color(1, 0.8, 0.2, 0.55) if on_tab else Color(0.1, 0.13, 0.2, 0.9)
		bs.border_color = Color(1, 0.85, 0.3)
		bs.set_border_width_all(2)
		bs.set_corner_radius_all(8)
		for st_name in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st_name, bs)
		b.pressed.connect(func():
			skin_tab = tb
			_open_skins(id))
		pan.add_child(b)
		tx += 160
	if skin_tab == "buddy" and id == "knife":
		skin_tab = "skin"
	var grid := GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(24, 70)
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	pan.add_child(grid)
	if skin_tab == "skin":
		var owned: Array = Guns.my_skins(id)
		for sk in owned:
			grid.add_child(_skin_card(id, sk))
		if owned.size() <= 1:
			var none := _label("You don't have any skins for this gun yet.", 20)
			none.position = Vector2(24, 250)
			none.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
			pan.add_child(none)
	else:
		var buds: Array = Guns.my_buddies()
		for bd in [""] + buds:
			grid.add_child(_buddy_card(id, bd))
		if buds.is_empty():
			var none2 := _label("You don't have any gun buddies yet.", 20)
			none2.position = Vector2(24, 250)
			none2.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
			pan.add_child(none2)


func _buddy_card(id: String, bd: String) -> Control:
	var on: bool = Guns.buddy(id) == bd
	var c := Panel.new()
	c.custom_minimum_size = Vector2(200, 140)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.14, 0.22, 0.95) if on else Color(0.06, 0.09, 0.14, 0.9)
	sb.border_color = Color(1, 0.85, 0.3) if on else Color(0.55, 0.65, 0.75, 0.6)
	sb.set_border_width_all(3 if on else 2)
	sb.set_corner_radius_all(8)
	c.add_theme_stylebox_override("panel", sb)
	if bd != "":
		c.add_child(_preview("buddy", bd, Vector2(188, 80)))
	var nm := _label("NONE" if bd == "" else Guns.BUDDIES[bd].name, 18)
	nm.position = Vector2(10, 108)
	c.add_child(nm)
	var full := false
	if bd != "":
		var used: int = Guns.buddy_used(bd)
		var cp: int = Guns.buddy_copies(bd)
		full = not on and Guns.buddy_used(bd, id) >= cp
		var ct := _label("%d / %d used" % [used, cp], 14)
		ct.position = Vector2(10, 8)
		ct.add_theme_color_override("font_color", Color(1, 0.4, 0.4) if full else Color(0.75, 0.85, 0.95))
		c.add_child(ct)
		if full:
			var fl := _label("All on other guns", 13)
			fl.position = Vector2(10, 88)
			fl.add_theme_color_override("font_color", Color(1, 0.4, 0.4))
			c.add_child(fl)
	if on:
		var eq := _label("ON", 14)
		eq.position = Vector2(166, 8)
		eq.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		c.add_child(eq)
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			if full:
				return
			Guns.set_buddy(id, bd)
			_update_preview(id)
			_open_skins(id))
	return c


func _skin_card(id: String, sk: String) -> Control:
	var on: bool = Guns.skin_of(id) == sk
	var c := Panel.new()
	c.custom_minimum_size = Vector2(200, 140)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.14, 0.22, 0.95) if on else Color(0.06, 0.09, 0.14, 0.9)
	sb.border_color = Color(1, 0.85, 0.3) if on else Color(0.55, 0.65, 0.75, 0.6)
	sb.set_border_width_all(3 if on else 2)
	sb.set_corner_radius_all(8)
	c.add_theme_stylebox_override("panel", sb)
	c.add_child(_preview(id, sk, Vector2(188, 80)))
	var nm := _label(Guns.SKINS[sk].name, 18)
	nm.position = Vector2(10, 108)
	c.add_child(nm)
	if on:
		var eq := _label("ON", 14)
		eq.position = Vector2(166, 8)
		eq.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		c.add_child(eq)
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			Guns.set_skin(id, sk)
			_update_preview(id)
			_open_skins(id))
	return c


func _update_preview(id: String) -> void:
	var c: Control = cards[id]
	var old := c.get_node_or_null("Prev")
	if old:
		old.name = "OldPrev"
		old.queue_free()
	var pv := _preview(id, Guns.skin_of(id), Vector2(168, 46), Guns.buddy(id))
	pv.name = "Prev"
	pv.position = Vector2(6, 14)
	c.add_child(pv)
	c.move_child(pv, 0)


func _close_skins() -> void:
	if skin_box and is_instance_valid(skin_box):
		skin_box.queue_free()
	skin_box = null
