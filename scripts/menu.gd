extends Control
## Start menu: "Single" (you vs bots) and "Together" (friends online).

const Background = preload("res://scripts/background.gd")
const FriendsBox = preload("res://scripts/friends_box.gd")


var friend_msg: Label


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)

	Background.add_to(self)

	# FRIENDS box on the right (not in the browser version: it can't reach friends).
	if not OS.has_feature("web"):
		var friends := FriendsBox.new()
		friends.popup_center = Vector2(515, 360)
		friends.message.connect(func(t): friend_msg.text = t)
		# Invite from here: open a Ranked party and send the invite from there.
		friends.on_invite = func(n: String):
			Engine.set_meta("auto_invite", n)
			Engine.set_meta("mode", "together")
			Engine.set_meta("ranked", true)
			get_tree().change_scene_to_file("res://party.tscn")
		# A friend invited us: go to their party or room.
		friends.accepted.connect(func(c: int, kind: String):
			Engine.set_meta("auto_join", c)
			Engine.set_meta("mode", "together")
			Engine.set_meta("ranked", kind == "party")
			get_tree().change_scene_to_file("res://party.tscn" if kind == "party" else "res://lobby.tscn"))
		add_child(friends)
	friend_msg = Label.new()
	friend_msg.position = Vector2(90, 660)
	friend_msg.add_theme_font_size_override("font_size", 18)
	friend_msg.add_theme_color_override("font_color", Color(0.85, 1, 0.85))
	add_child(friend_msg)

	# Everything sits on the left side of the screen.
	var box := VBoxContainer.new()
	box.position = Vector2(90, 130)
	box.add_theme_constant_override("separation", 14)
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

	var profile := _make_button("Profile Custom", Color(0.75, 0.45, 1.0))
	profile.pressed.connect(func(): get_tree().change_scene_to_file("res://profile.tscn"))
	box.add_child(profile)

	var info := Label.new()
	info.text = "Single: you + 4 bots vs 5 bots\nTogether: play with your friends\nRanking: ranked matches, Bronze I to GOD\nProfile Custom: choose your profile picture"
	info.add_theme_font_size_override("font_size", 18)
	info.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	box.add_child(info)

	# The web (browser) version can't connect to friends: only Single works there.
	if OS.has_feature("web"):
		together.disabled = true
		ranking.disabled = true
		info.text = "Single: you + 4 bots vs 5 bots\nTogether and Ranking: download the PC version"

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

	# CHARACTERS at the top: pick your character (each has its own ability).
	var shop := Button.new()
	var ab: Dictionary = preload("res://scripts/abilities.gd").LIST[preload("res://scripts/abilities.gd").my_ability()]
	shop.text = "CHARACTER:  %s" % ab.char
	var faces: Dictionary = preload("res://scripts/shop_screen.gd").FACES
	var my_id: String = preload("res://scripts/abilities.gd").my_ability()
	if faces.has(my_id) and ResourceLoader.exists(faces[my_id]):   # mini face on the button
		var img: Image = load(faces[my_id]).get_image()
		img.resize(44, 44, Image.INTERPOLATE_LANCZOS)
		shop.icon = ImageTexture.create_from_image(img)
	shop.position = Vector2(300, 40)
	shop.custom_minimum_size = Vector2(300, 56)
	shop.add_theme_font_size_override("font_size", 24)
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(1, 0.8, 0.2, 0.3)
	ss.border_color = Color(1, 0.85, 0.25)
	ss.set_border_width_all(3)
	ss.set_corner_radius_all(10)
	var sh := ss.duplicate()
	sh.bg_color = Color(1, 0.8, 0.2, 0.55)
	shop.add_theme_stylebox_override("normal", ss)
	shop.add_theme_stylebox_override("hover", sh)
	shop.add_theme_stylebox_override("pressed", sh)
	shop.add_theme_stylebox_override("focus", sh)
	shop.pressed.connect(func(): get_tree().change_scene_to_file("res://shop.tscn"))
	add_child(shop)

	# ROLE next to CHARACTER: click to switch ATTACK -> HELPER -> DEFENDER.
	var Ab = preload("res://scripts/abilities.gd")
	var role_btn := Button.new()
	role_btn.position = Vector2(620, 40)
	role_btn.custom_minimum_size = Vector2(280, 56)
	role_btn.add_theme_font_size_override("font_size", 24)
	var role_tip := Label.new()
	role_tip.position = Vector2(620, 100)
	role_tip.add_theme_font_size_override("font_size", 15)
	var show_role := func():
		var ri: Dictionary = Ab.role_of(Ab.my_role())
		role_btn.text = "ROLE:  %s" % ri.name
		role_tip.text = ri.desc + "  (click to change)"
		role_tip.add_theme_color_override("font_color", ri.color)
		for st in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(ri.color, 0.5 if st != "normal" else 0.28)
			sb.border_color = ri.color
			sb.set_border_width_all(3)
			sb.set_corner_radius_all(10)
			role_btn.add_theme_stylebox_override(st, sb)
	show_role.call()
	role_btn.pressed.connect(func():
		var keys: Array = Ab.ROLES.keys()
		Ab.set_role(keys[(keys.find(Ab.my_role()) + 1) % keys.size()])
		show_role.call())
	add_child(role_btn)
	add_child(role_tip)

	single.grab_focus()


func _make_button(text: String, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 68)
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
