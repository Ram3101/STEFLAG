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

	# Single, with a MORE button beside it: the list of game modes (new modes go here).
	var single_row := HBoxContainer.new()
	single_row.add_theme_constant_override("separation", 10)
	box.add_child(single_row)
	var single := _make_button("Single", Color(0.3, 0.6, 1.0))
	single.pressed.connect(_start.bind("single"))
	single_row.add_child(single)
	var more := _make_button("MORE", Color(0.3, 0.85, 0.9))
	more.custom_minimum_size = Vector2(150, 68)
	more.add_theme_font_size_override("font_size", 28)
	more.alignment = HORIZONTAL_ALIGNMENT_CENTER
	more.tooltip_text = "Other game modes"
	more.pressed.connect(_show_modes.bind(more))
	single_row.add_child(more)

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
	info.text = "Single: you + 4 bots vs 5 bots (MORE: other modes)\nTogether: play with your friends\nRanking: ranked matches, Bronze I to GOD\nProfile Custom: choose your profile picture"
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

	# CHARACTER SHOP at the top: buy characters with coins (you pick one before each match).
	var shop := Button.new()
	shop.text = "SHOP"
	shop.tooltip_text = "Character shop"
	shop.position = Vector2(330, 34)
	shop.custom_minimum_size = Vector2(220, 56)
	shop.add_theme_font_size_override("font_size", 22)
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
	# GUN at the top, next to SHOP: the gun board
	var gun := shop.duplicate()
	gun.text = "GUN"
	gun.tooltip_text = "All guns"
	gun.position = Vector2(580, 34)
	gun.pressed.connect(func(): get_tree().change_scene_to_file("res://gun.tscn"))
	add_child(gun)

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


## MORE: the game modes. Capture the Flag is the one we have now; new modes will be added to this list.
const MODES := [
	["Capture the Flag (5 vs 5)", true],
	["More modes coming soon...", false],
]
var modes_menu: PopupMenu = null
func _show_modes(btn: Button) -> void:
	if modes_menu == null:
		modes_menu = PopupMenu.new()
		modes_menu.add_theme_font_size_override("font_size", 24)
		modes_menu.id_pressed.connect(_pick_mode)
		add_child(modes_menu)
	modes_menu.clear()
	for i in MODES.size():
		modes_menu.add_radio_check_item(MODES[i][0], i)
		modes_menu.set_item_checked(i, i == 0)
		modes_menu.set_item_disabled(i, not MODES[i][1])
	modes_menu.popup(Rect2i(Vector2i(btn.global_position + Vector2(0, btn.size.y + 4)), Vector2i(360, 0)))


func _pick_mode(i: int) -> void:
	if MODES[i][1]:
		_start("single")


func _start(mode: String) -> void:
	Engine.set_meta("mode", mode)
	Engine.set_meta("ranked", false)
	# Together goes to the team board first.
	get_tree().change_scene_to_file("res://lobby.tscn" if mode == "together" else "res://main.tscn")
