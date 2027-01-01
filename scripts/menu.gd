extends Control

const News = preload("res://scripts/news.gd")
const Abilities = preload("res://scripts/abilities.gd")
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
			Engine.set_meta("normal", false)
			Engine.set_meta("oam", false)
			Engine.set_meta("obo", false)
			get_tree().change_scene_to_file("res://party.tscn")
		# A friend invited us: go to their party or room.
		friends.accepted.connect(func(c: int, kind: String):
			Engine.set_meta("auto_join", c)
			Engine.set_meta("mode", "together")
			Engine.set_meta("ranked", kind == "party")
			Engine.set_meta("normal", false)
			Engine.set_meta("oam", false)
			Engine.set_meta("obo", false)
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
	shop.tooltip_text = "Snatcher shop"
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
	shop.pressed.connect(func(): get_tree().change_scene_to_file("res://shop_menu.tscn"))
	add_child(shop)
	# GUN at the top, next to SHOP: the gun board
	var gun := shop.duplicate()
	gun.text = "GUN"
	gun.tooltip_text = "All guns"
	gun.position = Vector2(580, 34)
	gun.pressed.connect(func(): get_tree().change_scene_to_file("res://gun.tscn"))
	add_child(gun)
	# person: SHOP and GUN show their pictures (a market stall, a pistol) like the mailbox
	for pair in [[shop, "res://shop_icon.png", Vector2(430, 34)], [gun, "res://gun_icon.png", Vector2(530, 34)]]:
		var b: Button = pair[0]
		b.text = ""
		b.custom_minimum_size = Vector2(84, 56)
		b.size = Vector2(84, 56)
		b.position = pair[2]
		var ws := StyleBoxFlat.new()
		ws.bg_color = Color(0.97, 0.97, 1.0, 0.95)
		ws.border_color = Color(1, 0.85, 0.25)
		ws.set_border_width_all(3)
		ws.set_corner_radius_all(10)
		var wh := ws.duplicate()
		wh.bg_color = Color(1, 0.95, 0.75)
		for st_name in ["normal", "focus"]:
			b.add_theme_stylebox_override(st_name, ws)
		for st_name in ["hover", "pressed"]:
			b.add_theme_stylebox_override(st_name, wh)
		var ic := TextureRect.new()
		ic.texture = load(pair[1])
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.position = Vector2(12, 7)
		ic.size = Vector2(60, 42)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ic)
	# MAIL at the top: news of every update, red dot when there is something unread
	var mail := Button.new()   # the envelope picture (person's icon)
	mail.tooltip_text = "Mailbox"
	mail.custom_minimum_size = Vector2(84, 56)
	mail.position = Vector2(630, 34)
	var ms := StyleBoxFlat.new()
	ms.bg_color = Color(0.97, 0.97, 1.0, 0.95)
	ms.border_color = Color(1, 0.85, 0.25)
	ms.set_border_width_all(3)
	ms.set_corner_radius_all(10)
	var mh := ms.duplicate()
	mh.bg_color = Color(1, 0.95, 0.75)
	for st_name in ["normal", "focus"]:
		mail.add_theme_stylebox_override(st_name, ms)
	for st_name in ["hover", "pressed"]:
		mail.add_theme_stylebox_override(st_name, mh)
	var icon := TextureRect.new()
	icon.texture = load("res://mail_icon.png")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(14, 9)
	icon.size = Vector2(56, 38)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mail.add_child(icon)
	mail.pressed.connect(_show_mail)
	add_child(mail)
	# SETTINGS at the top: the gear picture (person's icon), same white style
	var gear := Button.new()
	gear.tooltip_text = "Settings"
	gear.custom_minimum_size = Vector2(84, 56)
	gear.position = Vector2(730, 34)
	for st_name in ["normal", "focus"]:
		gear.add_theme_stylebox_override(st_name, ms)
	for st_name in ["hover", "pressed"]:
		gear.add_theme_stylebox_override(st_name, mh)
	var gi := TextureRect.new()
	gi.texture = load("res://settings_icon.png")
	gi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gi.position = Vector2(12, 7)
	gi.size = Vector2(60, 42)
	gi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear.add_child(gi)
	gear.pressed.connect(_show_settings)
	add_child(gear)
	mail_dot = Panel.new()
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(1, 0.2, 0.2)
	ds.set_corner_radius_all(9)
	mail_dot.add_theme_stylebox_override("panel", ds)
	mail_dot.size = Vector2(18, 18)
	mail_dot.position = Vector2(72, -6)
	mail_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mail.add_child(mail_dot)
	mail_dot.visible = News.latest() > 0 and _mail_seen() < News.latest()
	# CONTROLS at the top (person): a page with every key
	var keys := Button.new()
	keys.text = "CONTROLS"
	keys.tooltip_text = "How to play: all the keys"
	keys.position = Vector2(600, 222)   # next to MORE (the top row is full)
	keys.custom_minimum_size = Vector2(200, 66)
	keys.add_theme_font_size_override("font_size", 22)
	var ks := StyleBoxFlat.new()
	ks.bg_color = Color(1, 0.8, 0.2, 0.3)
	ks.border_color = Color(1, 0.85, 0.25)
	ks.set_border_width_all(3)
	ks.set_corner_radius_all(10)
	var kh := ks.duplicate()
	kh.bg_color = Color(1, 0.8, 0.2, 0.55)
	for st_name in ["normal", "focus"]:
		keys.add_theme_stylebox_override(st_name, ks)
	for st_name in ["hover", "pressed"]:
		keys.add_theme_stylebox_override(st_name, kh)
	keys.pressed.connect(_show_controls)
	add_child(keys)

	single.grab_focus()


var mail_board: Control
var mail_dot: Control


func _mail_seen() -> int:
	return int(Abilities._cfg().get_value(Abilities._key(), "mail_seen", 0))


func _show_mail() -> void:
	var cfg := Abilities._cfg()
	if cfg.has_section(Abilities._key()) or Abilities._key() != "":
		cfg.set_value(Abilities._key(), "mail_seen", News.latest())
		cfg.save(Abilities.SAVE_PATH)
	mail_dot.visible = false
	if mail_board:
		mail_board.visible = true
		return
	mail_board = Control.new()
	mail_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mail_board)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: mail_board.visible = false)
	mail_board.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(240, 40)
	panel.custom_minimum_size = Vector2(800, 600)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.09, 0.14, 0.97)
	st.border_color = Color(1, 0.85, 0.25)
	st.set_border_width_all(3)
	st.set_corner_radius_all(12)
	st.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", st)
	mail_board.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)
	var top := HBoxContainer.new()
	col.add_child(top)
	var title := Label.new()
	title.text = "MAILBOX"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(1, 0.9, 0.4))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var x_btn := Button.new()
	x_btn.text = "X"
	x_btn.custom_minimum_size = Vector2(52, 52)
	x_btn.add_theme_font_size_override("font_size", 28)
	x_btn.pressed.connect(func(): mail_board.visible = false)
	top.add_child(x_btn)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(752, 480)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 12)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	if News.NOTES.is_empty():
		var empty := Label.new()
		empty.text = "No mail yet."
		empty.add_theme_font_size_override("font_size", 22)
		empty.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		list.add_child(empty)
	var first := true
	for n in News.NOTES:
		var card := PanelContainer.new()
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color(0.14, 0.17, 0.25) if not first else Color(0.2, 0.17, 0.08)
		cs.border_color = Color(1, 0.85, 0.25) if first else Color(0.3, 0.35, 0.45)
		cs.set_border_width_all(2)
		cs.set_corner_radius_all(10)
		cs.set_content_margin_all(14)
		card.add_theme_stylebox_override("panel", cs)
		list.add_child(card)
		var v := VBoxContainer.new()
		card.add_child(v)
		var h := Label.new()
		h.text = "%s%s" % [n.title, "   (NEW)" if first else ""]
		h.add_theme_font_size_override("font_size", 24)
		h.add_theme_color_override("font_color", Color(1, 0.9, 0.4) if first else Color(0.6, 0.85, 1))
		v.add_child(h)
		for line in n.lines:
			var l := Label.new()
			l.text = "•  " + line
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(700, 0)
			l.add_theme_font_size_override("font_size", 18)
			v.add_child(l)
		first = false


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


## MORE: the board of other game modes. New modes get a card here.
const MODES := [
	{"name": "NORMAL", "color": Color(0.3, 0.85, 0.9), "ready": true,
		"desc": "Just like Ranked: make a party with friends,\nfind a match against other players, 5 vs 5.\nNo rank points, no ranking board, no ban."},
	{"name": "ONE AND MANY", "color": Color(1.0, 0.6, 0.3), "ready": true, "id": "oam",
		"desc": "Bots ON: start at once. Bots OFF: find other players.\nYour team votes a captain, and the captain picks\none Snatcher that the whole team plays."},
	{"name": "ONE BY ONE", "color": Color(0.95, 0.8, 0.35), "ready": true, "id": "obo",
		"desc": "1 vs 1 in a small Roman arena. No flags:\nthe first to 20 kills wins.\nBots ON: fight a bot.  Bots OFF: find a player."},
	{"name": "SWORDSMAN", "color": Color(0.6, 0.9, 1.0), "ready": true, "id": "swd",
		"desc": "Swords only, no guns, no skills. 8 teams of 2 in a tournament:\n4 fights in 4 arenas, then semifinals, then the final in the middle.\nSteal the other team's flag: first to 2 wins.  Bots ON / OFF."},
]
var modes_board: Control = null
func _show_modes(_btn: Button) -> void:
	if modes_board:
		modes_board.visible = true
		return
	modes_board = Control.new()
	modes_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(modes_board)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	modes_board.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(140, 30)
	panel.custom_minimum_size = Vector2(760, 520)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.09, 0.14, 0.97)
	st.border_color = Color(0.3, 0.85, 0.9)
	st.set_border_width_all(3)
	st.set_corner_radius_all(12)
	st.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", st)
	modes_board.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	panel.add_child(col)
	var top := HBoxContainer.new()   # title, and an X to close the board
	col.add_child(top)
	var title := Label.new()
	title.text = "MORE MODES"
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var x_btn := Button.new()
	x_btn.text = "X"
	x_btn.custom_minimum_size = Vector2(52, 52)
	x_btn.add_theme_font_size_override("font_size", 28)
	x_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	x_btn.pressed.connect(func(): modes_board.visible = false)
	top.add_child(x_btn)
	# the mode cards scroll (mouse wheel or drag the bar) when there are more than fit
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(712, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 16)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for m in MODES:
		if m.get("hidden", false):
			continue
		var card := PanelContainer.new()
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color(m.color, 0.18)
		cs.border_color = m.color
		cs.set_border_width_all(2)
		cs.set_corner_radius_all(10)
		cs.set_content_margin_all(16)
		card.add_theme_stylebox_override("panel", cs)
		list.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		card.add_child(row)
		var txt := VBoxContainer.new()
		txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(txt)
		var name := Label.new()
		name.text = m.name
		name.add_theme_font_size_override("font_size", 32)
		name.add_theme_color_override("font_color", m.color)
		txt.add_child(name)
		var d := Label.new()
		d.text = m.desc
		d.add_theme_font_size_override("font_size", 18)
		d.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		txt.add_child(d)
		if m.ready:
			var play := _make_button("PLAY", m.color)
			play.custom_minimum_size = Vector2(160, 68)
			play.alignment = HORIZONTAL_ALIGNMENT_CENTER
			play.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			play.disabled = OS.has_feature("web")   # online modes need the PC version
			play.pressed.connect(_play_normal.bind(m.get("id", "") == "oam", m.get("id", "") == "obo", m.get("id", "") == "swd", m.get("id", "") == "plant"))
			row.add_child(play)
	var close := _make_button("Back", Color(0.6, 0.6, 0.6))
	close.custom_minimum_size = Vector2(200, 56)
	close.add_theme_font_size_override("font_size", 26)
	close.pressed.connect(func(): modes_board.visible = false)
	col.add_child(close)


## NORMAL: the Ranked party screen, without rank points.
func _play_normal(oam := false, obo := false, swd := false, plant := false) -> void:
	Engine.set_meta("plant", plant)   # STORM FLAG: rounds, plant / pull out the flag
	Engine.set_meta("swd", swd)   # SWORDSMAN: teams of 2, same party screen with a BOTS button
	Engine.set_meta("mode", "together")
	Engine.set_meta("ranked", false)
	Engine.set_meta("normal", true)
	Engine.set_meta("oam", oam)   # ONE AND MANY: same party screen, with a BOTS button
	Engine.set_meta("obo", obo)   # ONE BY ONE: 1 vs 1, same party screen with a BOTS button
	get_tree().change_scene_to_file("res://party.tscn")


func _start(mode: String) -> void:
	Engine.set_meta("mode", mode)
	Engine.set_meta("ranked", false)
	Engine.set_meta("normal", false)
	Engine.set_meta("oam", false)
	Engine.set_meta("obo", false)
	Engine.set_meta("swd", false)
	Engine.set_meta("plant", false)
	# Together goes to the team board first.
	get_tree().change_scene_to_file("res://lobby.tscn" if mode == "together" else "res://main.tscn")


# ---------- CONTROLS (person): a tutorial page with every key ----------
const CONTROLS := [
	["MOVING", [
		["W A S D", "Walk"],
		["Mouse", "Look around and aim"],
		["Shift (hold)", "Run (uses energy)"],
		["Space", "Jump (bullets can miss you in the air)"],
		["Ctrl", "Crouch (slower, harder to hit)"],
	]],
	["SHOOTING", [
		["Left click", "Shoot. Taps and short bursts are accurate; holding too long makes the bullets climb and sway"],
		["Right click", "Scope (Nova, Hawk, Longshot), or aim with a red-dot reticle on other guns"],
		["1 / 2 / 3 or mouse wheel", "Big gun / small gun / knife"],
		["R", "Reload"],
		["Y", "Inspect your gun"],
	]],
	["ROUND (STORM FLAG)", [
		["B", "Buy menu (only in buy time). Right click a gun = ask a teammate to buy it for you"],
		["Hold R", "Attackers: plant the flag on site A or B.  Defenders: pull the planted flag out"],
		["C", "Flag carrier: take the flag in your hands (press again to put it away)"],
		["V", "With the flag in your hands: drop it for a teammate.  Otherwise: pick up / drop a gun"],
	]],
	["SNATCHER SKILLS", [
		["F", "First skill"],
		["Q", "Second skill"],
		["X", "Ultimate (needs 8 kills)"],
	]],
	["OTHER", [
		["Enter", "Chat to your team (Enter again to send)"],
		["Shift + Enter", "Chat to everyone"],
		["Tab (hold)", "Kill board"],
		["Esc", "Menu / settings"],
	]],
]
var controls_board: Control


func _show_controls() -> void:
	if controls_board:
		controls_board.visible = true
		return
	controls_board = Control.new()
	controls_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(controls_board)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: controls_board.visible = false)
	controls_board.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(160, 30)
	panel.custom_minimum_size = Vector2(960, 640)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.09, 0.14, 0.97)
	st.border_color = Color(1, 0.85, 0.25)
	st.set_border_width_all(3)
	st.set_corner_radius_all(12)
	st.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", st)
	controls_board.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	var top := HBoxContainer.new()
	col.add_child(top)
	var title := Label.new()
	title.text = "CONTROLS"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(1, 0.9, 0.4))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var x_btn := Button.new()
	x_btn.text = "X"
	x_btn.custom_minimum_size = Vector2(52, 52)
	x_btn.add_theme_font_size_override("font_size", 28)
	x_btn.pressed.connect(func(): controls_board.visible = false)
	top.add_child(x_btn)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(916, 540)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for sec in CONTROLS:
		var h := Label.new()
		h.text = sec[0]
		h.add_theme_font_size_override("font_size", 22)
		h.add_theme_color_override("font_color", Color(0.6, 0.85, 1))
		list.add_child(h)
		for row in sec[1]:
			var line := HBoxContainer.new()
			line.add_theme_constant_override("separation", 14)
			list.add_child(line)
			var key := PanelContainer.new()   # the key in a little box
			var ks := StyleBoxFlat.new()
			ks.bg_color = Color(0.2, 0.22, 0.3)
			ks.border_color = Color(1, 0.85, 0.25)
			ks.set_border_width_all(2)
			ks.set_corner_radius_all(6)
			ks.set_content_margin_all(6)
			key.add_theme_stylebox_override("panel", ks)
			key.custom_minimum_size = Vector2(230, 0)
			line.add_child(key)
			var kl := Label.new()
			kl.text = row[0]
			kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			kl.add_theme_font_size_override("font_size", 18)
			key.add_child(kl)
			var dl := Label.new()
			dl.text = row[1]
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dl.add_theme_font_size_override("font_size", 18)
			dl.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
			line.add_child(dl)


# ---------- SETTINGS (person): gear button in the lobby ----------
const Settings = preload("res://scripts/settings.gd")
var settings_board: Control

func _show_settings() -> void:
	if settings_board:
		settings_board.queue_free()
	settings_board = Control.new()
	settings_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(settings_board)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings_board.add_child(dim)
	var panel := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.07, 0.12, 0.97)
	st.border_color = Color(1, 0.85, 0.25)
	st.set_border_width_all(3)
	st.set_corner_radius_all(12)
	st.set_content_margin_all(30)
	panel.add_theme_stylebox_override("panel", st)
	panel.custom_minimum_size = Vector2(520, 0)
	panel.position = Vector2(380, 130)
	settings_board.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	panel.add_child(v)
	var t := Label.new()
	t.text = "SETTINGS"
	t.add_theme_font_size_override("font_size", 38)
	t.add_theme_color_override("font_color", Color(1, 0.9, 0.4))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	for row in [["Sound", "sound", 80], ["Music", "music", 60], ["Mouse", "mouse", 50]]:
		v.add_child(_set_slider(row[0], row[1], row[2]))
	if not OS.has_feature("web"):
		var fs := CheckButton.new()
		fs.text = "Fullscreen"
		fs.add_theme_font_size_override("font_size", 24)
		fs.button_pressed = Settings.get_value("fullscreen", false)
		fs.toggled.connect(func(on): Settings.set_value("fullscreen", on))
		v.add_child(fs)
	var close := Button.new()
	close.text = "CLOSE"
	close.custom_minimum_size = Vector2(200, 60)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.add_theme_font_size_override("font_size", 26)
	close.pressed.connect(func(): settings_board.queue_free(); settings_board = null)
	v.add_child(close)


func _set_slider(text: String, key: String, default: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(100, 0)
	l.add_theme_font_size_override("font_size", 24)
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = 0
	sl.max_value = 100
	sl.step = 5
	sl.value = Settings.get_value(key, default)
	sl.custom_minimum_size = Vector2(260, 30)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sl)
	var pct := Label.new()
	pct.text = "%d%%" % sl.value
	pct.add_theme_font_size_override("font_size", 22)
	row.add_child(pct)
	sl.value_changed.connect(func(val):
		pct.text = "%d%%" % val
		Settings.set_value(key, int(val)))
	return row
