extends Control
## PROFILE CUSTOM: choose your profile picture from a file on your computer.

const Background = preload("res://scripts/background.gd")
const Profile = preload("res://scripts/profile.gd")
const Ranks = preload("res://scripts/ranks.gd")

var preview: Control
var tex: Texture2D
var msg: Label
var dialog: FileDialog


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)
	tex = Profile.texture_from_bytes(Profile.my_avatar_bytes())

	var title := Label.new()
	title.text = "PROFILE CUSTOM"
	title.position = Vector2(90, 40)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(title)

	var card := Panel.new()
	card.position = Vector2(90, 130)
	card.size = Vector2(380, 470)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.09, 0.85)
	sb.border_color = Color(1, 0.95, 0.5)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	card.add_theme_stylebox_override("panel", sb)
	add_child(card)
	preview = Control.new()
	preview.position = card.position
	preview.size = card.size
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.draw.connect(_draw_preview)
	add_child(preview)

	var right := VBoxContainer.new()
	right.position = Vector2(530, 118)
	right.add_theme_constant_override("separation", 12)
	add_child(right)
	right.add_child(_label("Your profile picture", 28))
	right.add_child(_label("Choose any file from your computer. Pictures work:\nPNG, JPG, WEBP, BMP, TGA or SVG. It is cut to a circle.", 18))
	var choose := _button("CHOOSE PICTURE...", Color(0.3, 0.6, 1.0))
	choose.pressed.connect(func(): dialog.popup_centered(Vector2i(900, 560)))
	right.add_child(choose)
	var remove := _button("REMOVE PICTURE", Color(1.0, 0.35, 0.35))
	remove.pressed.connect(func():
		Profile.remove_my_avatar()
		tex = null
		msg.text = "Picture removed."
		preview.queue_redraw())
	right.add_child(remove)
	msg = _label("", 18)
	msg.add_theme_color_override("font_color", Color(0.6, 1, 0.6))
	right.add_child(msg)
	right.add_child(_stats_box())
	if OS.has_feature("web"):
		choose.disabled = true
		remove.disabled = true
		msg.text = "Download the PC version to choose a picture."

	dialog = FileDialog.new()
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.use_native_dialog = true
	dialog.title = "Choose your profile picture"
	dialog.filters = PackedStringArray(["* ; All files", "*.png, *.jpg, *.jpeg, *.webp, *.bmp, *.tga, *.svg ; Pictures"])
	dialog.file_selected.connect(_on_file)
	add_child(dialog)

	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(90, 625)
	back.custom_minimum_size = Vector2(180, 54)
	back.add_theme_font_size_override("font_size", 26)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	add_child(back)


func _on_file(path: String) -> void:
	var err := Profile.save_avatar_from_file(path)
	if err != "":
		msg.add_theme_color_override("font_color", Color(1, 0.6, 0.5))
		msg.text = err
		return
	msg.add_theme_color_override("font_color", Color(0.6, 1, 0.6))
	msg.text = "Saved! Friends see it too when you play together."
	tex = Profile.texture_from_bytes(Profile.my_avatar_bytes())
	preview.queue_redraw()


func _draw_preview() -> void:
	var f := ThemeDB.fallback_font
	var w := preview.size.x
	var c := Vector2(w / 2, 190)
	preview.draw_circle(c, 104, Color(1, 0.95, 0.5))
	if tex:
		preview.draw_texture_rect(tex, Rect2(c - Vector2(100, 100), Vector2(200, 200)), false)
	else:
		preview.draw_circle(c, 100, Color(0.3, 0.6, 1.0))
		preview.draw_string(f, Vector2(0, c.y + 10), "no picture", HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color(1, 1, 1, 0.8))
	var name: String = Engine.get_meta("account", "")
	preview.draw_string(f, Vector2(0, 360), name, HORIZONTAL_ALIGNMENT_CENTER, w, 34, Color.WHITE)
	var rank := Ranks.my_rank()
	preview.draw_string(f, Vector2(0, 402), Ranks.NAMES[rank], HORIZONTAL_ALIGNMENT_CENTER, w, 24, Ranks.color_of(rank))


## MY STATS: totals from every match you finished.
func _stats_box() -> PanelContainer:
	var st := Profile.my_stats()
	var box := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.09, 0.85)
	sb.border_color = Color(0.3, 0.6, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(14)
	box.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	box.add_child(v)
	var t := _label("MY STATS", 22)
	t.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	v.add_child(t)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 26)
	v.add_child(g)
	var played: int = st.matches
	var win_pct := 0 if played == 0 else roundi(100.0 * st.wins / played)
	var kd := "%.2f" % (float(st.kills) / maxi(st.deaths, 1))
	var items := [["Matches", played], ["Wins", st.wins], ["Losses", st.losses], ["Draws", st.draws],
			["Win %", "%d%%" % win_pct], ["Kills", st.kills], ["Deaths", st.deaths], ["K/D", kd],
			["Assists", st.assists], ["Flags", st.flags], ["MVP", st.mvp], ["SMVP", st.smvp]]
	for it in items:
		var c := VBoxContainer.new()
		c.custom_minimum_size = Vector2(80, 0)
		var n := _label(str(it[1]), 22)
		var l := _label(it[0], 14)
		l.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
		c.add_child(n)
		c.add_child(l)
		g.add_child(c)
	return box


func _button(t: String, color: Color) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(360, 54)
	b.add_theme_font_size_override("font_size", 26)
	for s in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(color, 0.3 if s == "normal" else 0.55)
		sb.border_color = color
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(10)
		b.add_theme_stylebox_override(s, sb)
	return b


func _label(t: String, size: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l
