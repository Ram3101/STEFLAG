extends Control
## Start menu: "Single" (you vs bots) and "Together" (friends online).

const Background = preload("res://scripts/background.gd")


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	Background.add_to(self)

	# Everything sits on the left side of the screen.
	var box := VBoxContainer.new()
	box.position = Vector2(90, 130)
	box.add_theme_constant_override("separation", 18)
	add_child(box)

	var title := Label.new()
	title.text = "STEFLAG"
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	box.add_child(title)

	var single := _make_button("Single", Color(0.3, 0.6, 1.0))
	single.pressed.connect(_start.bind("single"))
	box.add_child(single)

	var together := _make_button("Together", Color(1.0, 0.35, 0.35))
	together.pressed.connect(_start.bind("together"))
	box.add_child(together)

	var ranking := _make_button("Ranking", Color(1.0, 0.82, 0.25))
	ranking.pressed.connect(func(): get_tree().change_scene_to_file("res://ranking.tscn"))
	box.add_child(ranking)

	var info := Label.new()
	info.text = "Single: you + 2 bots vs 3 bots\nTogether: play with your friends\nRanking: ranked matches, Bronze I to GOD"
	info.add_theme_font_size_override("font_size", 18)
	info.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	box.add_child(info)

	# The web (browser) version can't connect to friends: only Single works there.
	if OS.has_feature("web"):
		together.disabled = true
		ranking.disabled = true
		info.text = "Single: you + 2 bots vs 3 bots\nTogether and Ranking: download the PC version"

	# A note from the last game, like "The host left the game."
	var why: String = Engine.get_meta("menu_msg", "")
	Engine.set_meta("menu_msg", "")
	if why != "":
		var note := Label.new()
		note.text = why
		note.add_theme_font_size_override("font_size", 20)
		note.add_theme_color_override("font_color", Color(1, 0.6, 0.5))
		box.add_child(note)

	# Who is logged in, and a Log out button.
	var who := Label.new()
	who.text = "Hi, %s!" % Engine.get_meta("account", "")
	who.add_theme_font_size_override("font_size", 22)
	who.add_theme_color_override("font_color", Color(0.85, 1, 0.85))
	who.position = Vector2(90, 40)
	add_child(who)
	var logout := Button.new()
	logout.text = "Log out"
	logout.position = Vector2(90, 76)
	logout.add_theme_font_size_override("font_size", 18)
	logout.pressed.connect(func():
		Engine.set_meta("account", "")
		get_tree().change_scene_to_file("res://account.tscn"))
	add_child(logout)

	single.grab_focus()


func _make_button(text: String, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 80)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 40)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(color, 0.25)
	normal.border_color = color
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 24
	var hover := normal.duplicate()
	hover.bg_color = Color(color, 0.55)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_stylebox_override("pressed", hover)
	return b


func _start(mode: String) -> void:
	Engine.set_meta("mode", mode)
	Engine.set_meta("ranked", false)
	# Together goes to the team board first.
	get_tree().change_scene_to_file("res://lobby.tscn" if mode == "together" else "res://main.tscn")
