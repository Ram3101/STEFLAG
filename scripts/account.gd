extends Control
## Account board: create an account (name + password) or log in.
## Accounts are saved on THIS computer only (user://accounts.cfg).
## Passwords are never saved as text: only a scrambled "hash" of them.

const Ranks = preload("res://scripts/ranks.gd")
const Background = preload("res://scripts/background.gd")

const SAVE_PATH := "user://accounts.cfg"

var creating := false     # false = Log in, true = Create account
var title: Label
var name_edit: LineEdit
var pass_edit: LineEdit
var pass2_edit: LineEdit
var go_btn: Button
var switch_btn: Button
var status: Label


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	# Window / taskbar icon: the game logo (also for games updated from an older version).
	var icon = load("res://logo.png")
	if icon and not OS.has_feature("web"):
		DisplayServer.set_icon(icon.get_image())
	set_anchors_preset(Control.PRESET_FULL_RECT)

	Background.add_to(self)

	var box := VBoxContainer.new()
	box.position = Vector2(90, 110)
	box.add_theme_constant_override("separation", 16)
	add_child(box)

	var game_name := Label.new()
	game_name.text = "STEFLAG"
	game_name.add_theme_font_size_override("font_size", 48)
	game_name.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	game_name.add_theme_constant_override("outline_size", 10)
	game_name.add_theme_color_override("font_outline_color", Color.BLACK)
	box.add_child(game_name)

	title = Label.new()
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)

	name_edit = _edit("Name")
	box.add_child(name_edit)
	pass_edit = _edit("Password")
	pass_edit.secret = true
	box.add_child(pass_edit)
	pass2_edit = _edit("Password again")
	pass2_edit.secret = true
	box.add_child(pass2_edit)

	go_btn = _button(Color(0.3, 0.85, 0.4))
	go_btn.pressed.connect(_go)
	box.add_child(go_btn)

	switch_btn = Button.new()
	switch_btn.flat = true
	switch_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	switch_btn.add_theme_font_size_override("font_size", 18)
	switch_btn.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0))
	switch_btn.pressed.connect(func(): _set_mode(not creating))
	box.add_child(switch_btn)

	status = Label.new()
	status.add_theme_font_size_override("font_size", 18)
	status.add_theme_color_override("font_color", Color(1, 0.6, 0.5))
	box.add_child(status)

	# Enter in any box = press the green button.
	for e in [name_edit, pass_edit, pass2_edit]:
		e.text_submitted.connect(func(_t): _go())

	# No accounts yet? Start on "Create account".
	_set_mode(_load().get_sections().is_empty())
	name_edit.grab_focus()


func _set_mode(create: bool) -> void:
	creating = create
	title.text = "Create account" if create else "Log in"
	go_btn.text = "CREATE" if create else "LOG IN"
	pass2_edit.visible = create
	switch_btn.text = "I already have an account - Log in" if create else "New here? Create account"
	status.text = ""


func _go() -> void:
	var n := name_edit.text.strip_edges()
	var p := pass_edit.text
	if n.length() < 3 or n.length() > 14:
		status.text = "Name must be 3 to 14 letters."
		return
	if p.length() < 4:
		status.text = "Password must be at least 4 letters."
		return
	var cfg := _load()
	var key := n.to_lower()   # "Lam" and "lam" are the same account
	if creating:
		if cfg.has_section(key):
			status.text = "That name is taken. Pick another one."
			return
		if p != pass2_edit.text:
			status.text = "The two passwords are not the same."
			return
		var salt := str(randi()) + str(Time.get_ticks_usec())
		cfg.set_value(key, "name", n)
		cfg.set_value(key, "salt", salt)
		cfg.set_value(key, "hash", _hash(salt, p))
		cfg.save(SAVE_PATH)
		_logged_in(n)
	else:
		if not cfg.has_section(key) or cfg.get_value(key, "hash") != _hash(cfg.get_value(key, "salt"), p):
			status.text = "Wrong name or password."
			pass_edit.text = ""
			return
		_logged_in(cfg.get_value(key, "name"))


func _hash(salt: String, password: String) -> String:
	return (salt + ":" + password).sha256_text()


func _load() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)   # no file yet is fine: it stays empty
	return cfg


func _logged_in(n: String) -> void:
	Engine.set_meta("account", n)
	Engine.set_meta("my_name", n)
	var ban := Ranks.check_unfinished()
	if ban != "":
		Engine.set_meta("menu_msg", ban)
	get_tree().change_scene_to_file("res://menu.tscn")


func _edit(hint: String) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = hint
	e.custom_minimum_size = Vector2(360, 50)
	e.add_theme_font_size_override("font_size", 22)
	e.max_length = 30
	return e


func _button(color: Color) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(360, 60)
	b.add_theme_font_size_override("font_size", 28)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(color, 0.25)
	normal.border_color = color
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(10)
	var hover := normal.duplicate()
	hover.bg_color = Color(color, 0.55)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", normal)
	return b
