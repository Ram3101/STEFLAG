extends PanelContainer
## The FRIENDS box (right side of the Together and Ranked screens).
## Every copy of the game on the same Wi-Fi / Radmin VPN says "I'm online"
## every second. That is how the box knows who is online and who search finds.
## Right-click a friend: Invite to team / Remove friend.

signal accepted(code: int, kind: String)   # we said ACCEPT to an invite
signal message(text: String)               # something to show on the screen

const Ranks = preload("res://scripts/ranks.gd")
const HELLO_PORT := 7779
const SAVE_PATH := "user://accounts.cfg"

## The screen fills these in:
var get_code: Callable = func(): return 0       # our party/room code (0 = can't invite)
var can_invite: Callable = func(): return true  # is there room to invite someone?
var kind := "party"                             # "party" (Ranked) or "room" (Together)
var popup_center := Vector2(505, 320)           # where the invite popup shows
var on_invite := Callable()                     # set = do this instead of sending (menu screen)

var hello := PacketPeerUDP.new()
var hello_t := 0.0
var seen := {}                    # online players: {lower name: {name, ip, rank, t}}
var friends_list: VBoxContainer
var search_edit: LineEdit
var search_results: VBoxContainer
var friend_menu: PopupMenu
var menu_friend := ""
var invite_box: PanelContainer
var invite_label: Label
var invite_code := 0
var invite_kind := ""
var dirty := true


func _ready() -> void:
	position = Vector2(1030, 16)
	custom_minimum_size = Vector2(236, 672)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.07, 0.12, 0.95)
	st.border_color = Color(0.3, 0.4, 0.6)
	st.set_border_width_all(1)
	st.set_corner_radius_all(6)
	st.set_content_margin_all(10)
	add_theme_stylebox_override("panel", st)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	add_child(v)
	v.add_child(_label("FRIENDS", 22, Color(1, 0.95, 0.5)))

	search_edit = LineEdit.new()
	search_edit.placeholder_text = "Search a name to add"
	search_edit.custom_minimum_size = Vector2(0, 36)
	search_edit.add_theme_font_size_override("font_size", 15)
	search_edit.text_changed.connect(func(_t): _show_search())
	v.add_child(search_edit)
	search_results = VBoxContainer.new()
	v.add_child(search_results)

	v.add_child(HSeparator.new())
	v.add_child(_label("Right-click a friend to invite", 13, Color(0.7, 0.7, 0.75), false))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	friends_list = VBoxContainer.new()
	friends_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	friends_list.add_theme_constant_override("separation", 4)
	scroll.add_child(friends_list)

	friend_menu = PopupMenu.new()
	friend_menu.add_theme_font_size_override("font_size", 18)
	friend_menu.add_item("Invite to team", 0)
	friend_menu.add_item("Remove friend", 1)
	friend_menu.id_pressed.connect(_on_menu)
	add_child(friend_menu)

	_build_invite_box()
	hello.set_broadcast_enabled(true)
	hello.bind(HELLO_PORT, Engine.get_meta("bind_ip", "*"))


func _exit_tree() -> void:
	hello.close()


func _my_name() -> String:
	return Engine.get_meta("account", "Player")


func _build_invite_box() -> void:
	invite_box = PanelContainer.new()
	invite_box.top_level = true   # placed on the screen, not inside the box
	invite_box.position = popup_center - Vector2(220, 75)
	invite_box.custom_minimum_size = Vector2(440, 150)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.1, 0.15, 0.25)
	st.border_color = Color(1, 0.95, 0.5)
	st.set_border_width_all(3)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(16)
	invite_box.add_theme_stylebox_override("panel", st)
	invite_box.visible = false
	invite_box.z_index = 10
	add_child(invite_box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	invite_box.add_child(v)
	invite_label = _label("", 22, Color.WHITE)
	invite_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(invite_label)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	var yes := _button("ACCEPT", Color(0.3, 0.95, 0.5), Vector2(150, 48), 20)
	yes.pressed.connect(func():
		invite_box.visible = false
		accepted.emit(invite_code, invite_kind))
	h.add_child(yes)
	var no := _button("NO", Color(1, 0.5, 0.5), Vector2(110, 48), 20)
	no.pressed.connect(func(): invite_box.visible = false)
	h.add_child(no)


func _process(delta: float) -> void:
	hello_t -= delta
	if hello_t <= 0:
		hello_t = 1.0
		var msg := "HELLO %s %d" % [_my_name().uri_encode(), Ranks.my_rank()]
		for addr in _search_addresses():
			hello.set_dest_address(addr, HELLO_PORT)
			hello.put_packet(msg.to_utf8_buffer())
		var now := Time.get_ticks_msec()
		for k in seen.keys():
			if now - seen[k].t > 4000:   # not heard for 4 seconds = offline
				seen.erase(k)
				dirty = true
	while hello.get_available_packet_count() > 0:
		var w := hello.get_packet().get_string_from_utf8().split(" ")
		var ip := hello.get_packet_ip()
		if w.size() == 3 and w[0] == "HELLO":
			var n := w[1].uri_decode()
			if n.to_lower() == _my_name().to_lower():
				continue
			if not seen.has(n.to_lower()):
				dirty = true
			seen[n.to_lower()] = {"name": n, "ip": ip, "rank": w[2].to_int(), "t": Time.get_ticks_msec()}
		elif w.size() == 4 and w[0] == "INVITE":
			invite_code = w[2].to_int()
			invite_kind = w[3]
			var what := "their ranked team" if invite_kind == "party" else "their Together room"
			invite_label.text = "%s invites you to\n%s!" % [w[1].uri_decode(), what]
			invite_box.visible = true
	if dirty:
		dirty = false
		_show_friends()
		_show_search()


# ---------- saved friends (with your account, on this computer) ----------

func _get_friends() -> Array:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	return cfg.get_value(_my_name().to_lower(), "friends", [])


func _set_friends(list: Array) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var key := _my_name().to_lower()
	if not cfg.has_section(key):
		return
	cfg.set_value(key, "friends", list)
	cfg.save(SAVE_PATH)
	dirty = true


# ---------- the list ----------

func _show_friends() -> void:
	for c in friends_list.get_children():
		c.queue_free()
	var list := _get_friends()
	if list.is_empty():
		friends_list.add_child(_label("No friends yet.\nSearch a name above.", 14, Color(0.7, 0.7, 0.75), false))
		return
	list.sort_custom(func(a, b): return seen.has(a.to_lower()) and not seen.has(b.to_lower()))
	for n in list:
		friends_list.add_child(_friend_row(n))


func _friend_row(n: String) -> Control:
	var on := seen.has(n.to_lower())
	var row := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 1, 1, 0.08 if on else 0.03)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(6)
	row.add_theme_stylebox_override("panel", st)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(h)
	var dot := ColorRect.new()   # green = online, grey = offline
	dot.color = Color(0.3, 1, 0.4) if on else Color(0.45, 0.45, 0.45)
	dot.custom_minimum_size = Vector2(10, 10)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(dot)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var name := _label(n, 17, Color.WHITE if on else Color(0.6, 0.6, 0.6))
	name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name)
	var sub: String = ("Online - " + Ranks.NAMES[seen[n.to_lower()].rank]) if on else "Offline"
	var info := _label(sub, 12, Color(0.75, 0.8, 0.85), false)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(info)
	row.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			_open_menu(n))
	return row


func _open_menu(n: String) -> void:
	menu_friend = n
	var on := seen.has(n.to_lower())
	friend_menu.set_item_disabled(0, not on or get_code.call() == 0 or not can_invite.call())
	friend_menu.position = Vector2i(get_global_mouse_position())
	friend_menu.reset_size()
	friend_menu.popup()


func _on_menu(id: int) -> void:
	if id == 0:
		invite(menu_friend)
	elif id == 1:
		var list := _get_friends()
		list.erase(menu_friend)
		_set_friends(list)
		message.emit("%s removed from friends." % menu_friend)


func invite(n: String) -> void:
	if on_invite.is_valid():
		on_invite.call(n)
		return
	var code: int = get_code.call()
	if not seen.has(n.to_lower()) or code == 0:
		return
	hello.set_dest_address(seen[n.to_lower()].ip, HELLO_PORT)
	hello.put_packet(("INVITE %s %d %s" % [_my_name().uri_encode(), code, kind]).to_utf8_buffer())
	message.emit("Invite sent to %s!" % n)


## Search: show online players whose name has the typed letters.
func _show_search() -> void:
	for c in search_results.get_children():
		c.queue_free()
	var q := search_edit.text.strip_edges().to_lower()
	if q == "":
		return
	var friends := _get_friends().map(func(x): return x.to_lower())
	var found := 0
	for k in seen:
		if q in k and not k in friends:
			var h := HBoxContainer.new()
			var l := _label(seen[k].name, 16, Color.WHITE)
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(l)
			var add := _button("+ Add", Color(0.3, 0.95, 0.5), Vector2(70, 30), 14)
			var nm: String = seen[k].name
			add.pressed.connect(func():
				var list := _get_friends()
				list.append(nm)
				_set_friends(list)
				search_edit.text = ""
				_show_search()
				message.emit("%s is now your friend!" % nm))
			h.add_child(add)
			search_results.add_child(h)
			found += 1
	if found == 0:
		var none := _label("No one online with that name.", 13, Color(1, 0.7, 0.6), false)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD
		search_results.add_child(none)


func _search_addresses() -> Array:
	var out := ["127.0.0.1", "255.255.255.255"]
	out.append_array(Engine.get_meta("test_addresses", []))
	for a in IP.get_local_addresses():
		var p: PackedStringArray = a.split(".")
		if p.size() == 4 and p[0] != "127":
			out.append("%s.%s.%s.255" % [p[0], p[1], p[2]])
			out.append("%s.%s.255.255" % [p[0], p[1]])
			out.append("%s.255.255.255" % p[0])
	return out


func _label(text: String, size: int, color: Color, outline := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline:
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l


func _button(text: String, color: Color, size: Vector2, font: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", font)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(color, 0.25)
	normal.border_color = color
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)
	var hover := normal.duplicate()
	hover.bg_color = Color(color, 0.55)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", normal)
	return b
