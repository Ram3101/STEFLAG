extends Control
## Team board for "Together": play with friends on other computers.
## One person clicks HOST and gets a 6-digit ROOM ID. Friends type it and click JOIN.
## The ROOM ID is found on the same network (same Wi-Fi, or the same Radmin VPN network).
## RED is on the left, BLUE on the right. Click <-> to change your team.

const Background = preload("res://scripts/background.gd")

const Ranks = preload("res://scripts/ranks.gd")
const Profile = preload("res://scripts/profile.gd")
const FriendsBox = preload("res://scripts/friends_box.gd")
const PORT := 7777
const FIND_PORT := 7778                # used to find a room by its ID
const SLOTS := 5                       # players per team
const RED := 1                         # team numbers used by the game
const BLUE := 0
const COLORS := {RED: Color(0.75, 0.25, 0.3), BLUE: Color(0.15, 0.6, 0.6)}
const NAMES := {RED: "RED - ATTACK", BLUE: "BLUE - DEFENSE"}   # person: in Together red attacks first, blue defends

# Everyone in the room: { peer id: {"name": "...", "team": 0 or 1} }
var players := {}

var board: HBoxContainer
var start_btn: Button
var host_btn: Button
var join_btn: Button
var name_edit: LineEdit
var ip_edit: LineEdit
var status: Label
var room_id := 0                       # host: our 6-digit room number
var finder := PacketPeerUDP.new()      # host: answers "is room X here?"; friend: asks it
var looking_for := 0                   # friend: the room ID we are searching for
var look_t := 0.0                      # friend: time until we ask again
var look_left := 0.0                   # friend: time before we give up
var map_choice := "Random"            # Together: the host picks the map (MAP button)
var map_btn: Button
var bots_on := false                   # Together: the host can fill empty places with bots (BOTS button)
var bots_btn: Button
var ranked := false                    # Ranking mode: find a room near your rank
var room_rank := 0                     # ranked host: the rank of this room
var top: HBoxContainer


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_leave_room()

	Background.add_to(self)

	var title := Label.new()
	ranked = Engine.get_meta("ranked", false)
	title.text = "RANKED MATCH" if ranked else "PLAY TOGETHER"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.position = Vector2(30, 14)
	add_child(title)

	# Name, IP, Host and Join in one row.
	top = HBoxContainer.new()
	top.position = Vector2(30, 70)
	top.add_theme_constant_override("separation", 10)
	add_child(top)
	name_edit = _edit("Your name", 200)
	name_edit.text = Engine.get_meta("my_name", "Player")
	# Your account name is your player name.
	if Engine.get_meta("account", "") != "":
		name_edit.text = Engine.get_meta("account")
		name_edit.editable = false
	top.add_child(name_edit)
	host_btn = _button("HOST", Color(0.3, 0.85, 0.4), Vector2(120, 40))
	host_btn.pressed.connect(_host)
	top.add_child(host_btn)
	ip_edit = _edit("Room ID (6 digits)", 260)
	ip_edit.text = Engine.get_meta("last_ip", "")
	top.add_child(ip_edit)
	join_btn = _button("JOIN", Color(0.4, 0.7, 1.0), Vector2(120, 40))
	join_btn.pressed.connect(_join)
	top.add_child(join_btn)

	status = Label.new()
	status.position = Vector2(30, 112)
	status.add_theme_font_size_override("font_size", 16)
	status.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	status.text = "HOST to make a room, or type your friend's ROOM ID and JOIN."
	add_child(status)

	# MAP: the host picks the map (Random, or one map). Friends see the choice.
	map_btn = _button("MAP: Random", Color(1.0, 0.85, 0.3), Vector2(210, 48))
	map_btn.position = Vector2(780, 66)
	map_btn.add_theme_font_size_override("font_size", 18)
	map_btn.tooltip_text = "Click to choose the map (the host chooses)"
	map_btn.pressed.connect(_next_map)
	add_child(map_btn)

	# BOTS: the host can fill the empty places (up to 5 a team) with bots.
	bots_btn = _button("BOTS: OFF", Color(0.6, 0.6, 0.65), Vector2(240, 56))
	bots_btn.position = Vector2(470, 630)
	bots_btn.add_theme_font_size_override("font_size", 18)
	bots_btn.tooltip_text = "Click to add bots when you don't have 5 players a team (the host chooses)"
	bots_btn.pressed.connect(_toggle_bots)
	add_child(bots_btn)

	board = HBoxContainer.new()
	board.position = Vector2(30, 154)
	board.add_theme_constant_override("separation", 4)
	add_child(board)

	var back := _button("Back", Color(0.5, 0.5, 0.5), Vector2(200, 56))
	back.position = Vector2(30, 630)
	back.pressed.connect(_back)
	add_child(back)

	start_btn = _button("START", Color(0.3, 0.85, 0.4), Vector2(260, 56))
	start_btn.position = Vector2(734, 630)
	start_btn.pressed.connect(_start)
	add_child(start_btn)

	multiplayer.peer_connected.connect(func(_id): pass)
	multiplayer.peer_disconnected.connect(_on_peer_left)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_failed)
	multiplayer.server_disconnected.connect(_on_host_left)

	_rebuild()
	_show_map()
	if ranked:
		map_btn.visible = false   # ranked: always a random map
		bots_btn.visible = false  # ranked: real players only
		top.visible = false   # no Room ID in ranked: the game finds a match
		_find_ranked()

	# The FRIENDS box on the right. Invites bring friends into this room.
	var friends := FriendsBox.new()
	friends.kind = "room"
	friends.get_code = func(): return room_id
	friends.can_invite = func(): return players.size() < SLOTS * 2
	friends.popup_center = Vector2(515, 360)
	friends.message.connect(func(t):
		status.text = t + ("      ROOM ID: %d" % room_id if room_id != 0 and not ranked else ""))
	friends.accepted.connect(_on_invite_accepted)
	add_child(friends)

	# Came here from a friend's Together invite?
	var auto: int = Engine.get_meta("auto_join", 0)
	Engine.set_meta("auto_join", 0)
	if auto != 0:
		ip_edit.text = str(auto)
		_join()


## We said ACCEPT to a friend's invite.
func _on_invite_accepted(c: int, kind: String) -> void:
	_leave_room()
	if kind == "room":
		ip_edit.text = str(c)
		_join()
	else:
		# A ranked party invite: go to the ranked party screen and join there.
		Engine.set_meta("auto_join", c)
		Engine.set_meta("ranked", true)
		get_tree().change_scene_to_file("res://party.tscn")


# ---------- connecting ----------

func _my_name() -> String:
	var n := name_edit.text.strip_edges()
	if n == "":
		n = "Player"
	Engine.set_meta("my_name", n)
	return n.left(14)


func _host() -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT, SLOTS * 2 - 1)
	if err != OK:
		status.text = "Could not host (error %d). Is the game already open?" % err
		return
	multiplayer.multiplayer_peer = peer
	room_rank = Ranks.my_rank()
	players = {1: {"name": _my_name(), "team": BLUE, "rank": room_rank, "avatar": Profile.my_avatar_bytes(), "ability": preload("res://scripts/abilities.gd").my_ability(), "role": preload("res://scripts/abilities.gd").my_role()}}
	room_id = randi_range(100000, 999999)
	finder = PacketPeerUDP.new()
	finder.bind(FIND_PORT)
	if ranked:
		var lo: String = Ranks.NAMES[maxi(room_rank - 1, 0)]
		var hi: String = Ranks.NAMES[mini(room_rank + 1, Ranks.NAMES.size() - 1)]
		status.text = "Waiting for players from %s to %s ..." % [lo, hi]
	else:
		status.text = "ROOM ID:  %d      Tell your friends this number!" % room_id
	status.add_theme_font_size_override("font_size", 26)
	status.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	_lock_top()
	_rebuild()


func _join() -> void:
	var code := ip_edit.text.strip_edges().replace(" ", "")
	if code.length() == 6 and code.is_valid_int():
		# Ask everyone on the network: "who has this room?"
		Engine.set_meta("last_ip", code)
		looking_for = code.to_int()
		look_t = 0.0
		look_left = 6.0
		finder = PacketPeerUDP.new()
		finder.set_broadcast_enabled(true)
		finder.bind(0)
		status.text = "Looking for room %s ..." % code
		_lock_top()
		return
	if code.count(".") == 3:
		_connect_to(code)   # a full IP also works
		return
	status.text = "Type the 6-digit ROOM ID."


## Ranking mode: ask the network for a ranked room near my rank.
## If nobody answers in 3 seconds, we open a ranked room ourselves.
func _find_ranked() -> void:
	looking_for = -1
	look_t = 0.0
	look_left = 3.0
	finder = PacketPeerUDP.new()
	finder.set_broadcast_enabled(true)
	finder.bind(0)
	status.text = "Finding a match for %s ..." % Ranks.NAMES[Ranks.my_rank()]


func _connect_to(ip: String) -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, PORT)
	if err != OK:
		status.text = "Could not join (error %d)." % err
		return
	multiplayer.multiplayer_peer = peer
	status.text = "Room found! Joining..."
	_lock_top()


func _process(delta: float) -> void:
	# Host: answer friends who ask for our room.
	if room_id != 0:
		while finder.get_available_packet_count() > 0:
			var msg := finder.get_packet().get_string_from_utf8()
			if msg == "ROOM? %d" % room_id:
				finder.set_dest_address(finder.get_packet_ip(), finder.get_packet_port())
				finder.put_packet(("ROOM! %d" % room_id).to_utf8_buffer())
			elif ranked and msg.begins_with("RANKED? ") and players.size() < SLOTS * 2:
				# Only answer players at most 1 rank above or below this room.
				if absi(msg.get_slice(" ", 1).to_int() - room_rank) <= 1:
					finder.set_dest_address(finder.get_packet_ip(), finder.get_packet_port())
					finder.put_packet(("RANKED! %d" % room_rank).to_utf8_buffer())
	# Friend: keep asking until the host answers.
	if looking_for != 0:
		while finder.get_available_packet_count() > 0:
			var msg := finder.get_packet().get_string_from_utf8()
			if msg == "ROOM! %d" % looking_for or (looking_for == -1 and msg.begins_with("RANKED! ")):
				var ip := finder.get_packet_ip()
				looking_for = 0
				finder.close()
				_connect_to(ip)
				return
		look_left -= delta
		if look_left <= 0:
			looking_for = 0
			finder.close()
			if ranked:
				_host()   # no match yet: open a ranked room and wait
				return
			status.text = "Room not found. Check the number, and that you are on the same Wi-Fi or Radmin VPN."
			_unlock_top()
			return
		look_t -= delta
		if look_t <= 0:
			look_t = 0.5
			var ask := ("ROOM? %d" % looking_for).to_utf8_buffer()
			if looking_for == -1:
				ask = ("RANKED? %d" % Ranks.my_rank()).to_utf8_buffer()
			for addr in _search_addresses():
				finder.set_dest_address(addr, FIND_PORT)
				finder.put_packet(ask)


## Where to send "who has this room?": this computer, and every network we are on.
func _search_addresses() -> Array:
	var out := ["127.0.0.1", "255.255.255.255"]
	for a in _my_ips():
		var p: PackedStringArray = a.split(".")
		if p.size() == 4:
			out.append("%s.%s.%s.255" % [p[0], p[1], p[2]])
			out.append("%s.%s.255.255" % [p[0], p[1]])
			out.append("%s.255.255.255" % p[0])   # Radmin VPN uses 26.x.x.x
	return out


func _on_connected() -> void:
	status.text = "Joined! Wait for the host to press START."
	register.rpc_id(1, _my_name(), Ranks.my_rank())
	var png := Profile.my_avatar_bytes()
	if not png.is_empty():
		set_avatar.rpc_id(1, png)
	set_ability.rpc_id(1, preload("res://scripts/abilities.gd").my_ability())
	set_role.rpc_id(1, preload("res://scripts/abilities.gd").my_role())


func _on_failed() -> void:
	status.text = "Could not reach the host. Check that you are on the same Wi-Fi or Radmin VPN."
	_leave_room()


func _on_host_left() -> void:
	status.text = "The host closed the room."
	_leave_room()


func _on_peer_left(id: int) -> void:
	if multiplayer.is_server() and players.has(id):
		players.erase(id)
		_sync_all()


## Host: a friend says hello.
@rpc("any_peer", "reliable")
func register(pname: String, rank := 0) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	# Ranked rooms: only 1 rank above or below the room.
	if ranked and absi(rank - room_rank) > 1:
		refused.rpc_id(id, "This room is for %s. Your rank is too far away." % Ranks.NAMES[room_rank])
		return
	# Each name can be used only once in a room.
	for other in players:
		if players[other].name.to_lower() == pname.left(14).to_lower():
			refused.rpc_id(id, "Someone in this room already uses your name. Use another account.")
			return
	# Put them on the team with fewer people.
	var team := RED if _count(RED) <= _count(BLUE) else BLUE
	if _count(team) >= SLOTS:
		team = 1 - team
	if _count(team) >= SLOTS:
		multiplayer.multiplayer_peer.disconnect_peer(id)   # room is full
		return
	players[id] = {"name": pname.left(14), "team": team, "rank": rank}
	_sync_all()


## Friend: the host said no (name already used, or rank too far away).
@rpc("authority", "reliable")
func refused(why: String) -> void:
	_leave_room()
	status.text = why
	if ranked:
		top.visible = false


## Anyone: move me to the other team.
@rpc("any_peer", "reliable", "call_local")
func request_swap() -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if id == 0:
		id = 1
	if not players.has(id):
		return
	var to: int = 1 - players[id].team
	if _count(to) < SLOTS:
		players[id].team = to
		_sync_all()


## Someone sends the host their profile picture (small PNG).
@rpc("any_peer", "reliable")
func set_avatar(png: PackedByteArray) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if players.has(id) and png.size() <= 200000:
		players[id]["avatar"] = png
		_sync_all()


## Someone tells the host which ability they use (F).
@rpc("any_peer", "reliable")
func set_ability(id: String) -> void:
	if not multiplayer.is_server():
		return
	var pid := multiplayer.get_remote_sender_id()
	if players.has(pid):
		players[pid]["ability"] = id
		_sync_all()


## Someone tells the host which role they play (ATTACK / HELPER / DEFENDER).
@rpc("any_peer", "reliable")
func set_role(r: String) -> void:
	if not multiplayer.is_server():
		return
	var pid := multiplayer.get_remote_sender_id()
	if players.has(pid):
		players[pid]["role"] = r
		_sync_all()


func _sync_all() -> void:
	sync_players.rpc(players)
	set_map.rpc(map_choice)


func _map_list() -> Array:
	return ["Random"] + preload("res://scripts/main.gd").map_names()


## MAP button: a list of maps opens. Pick before or after HOST; friends in your room see it.
var map_menu: PopupMenu = null
func _next_map() -> void:
	var in_room := multiplayer.multiplayer_peer != null and not players.is_empty()
	if in_room and not multiplayer.is_server():
		status.text = "Only the host can choose the map."
		return
	if map_menu == null:
		map_menu = PopupMenu.new()
		map_menu.add_theme_font_size_override("font_size", 22)
		map_menu.id_pressed.connect(_pick_map)
		add_child(map_menu)
	map_menu.clear()
	var l := _map_list()
	for i in l.size():
		map_menu.add_radio_check_item(l[i], i)
		map_menu.set_item_checked(i, l[i] == map_choice)
	map_menu.popup(Rect2i(Vector2i(map_btn.global_position + Vector2(0, map_btn.size.y + 4)), Vector2i(int(map_btn.size.x), 0)))


func _pick_map(i: int) -> void:
	var m: String = _map_list()[i]
	if multiplayer.multiplayer_peer != null and multiplayer.is_server() and not players.is_empty():
		set_map.rpc(m)
	else:
		map_choice = m
		_show_map()


@rpc("authority", "reliable", "call_local")
func set_map(m: String) -> void:
	map_choice = m if _map_list().has(m) else "Random"
	_show_map()


func _toggle_bots() -> void:
	var in_room := multiplayer.multiplayer_peer != null and not players.is_empty()
	if in_room and not multiplayer.is_server():
		status.text = "Only the host can add bots."
		return
	if in_room:
		set_bots.rpc(not bots_on)
	else:
		bots_on = not bots_on
		_show_map()


@rpc("authority", "reliable", "call_local")
func set_bots(on: bool) -> void:
	bots_on = on
	_show_map()


func _show_map() -> void:
	if bots_btn:
		bots_btn.text = "BOTS: ON" if bots_on else "BOTS: OFF"
		bots_btn.modulate = Color(0.55, 1.0, 0.6) if bots_on else Color(1, 1, 1)
		var cl: bool = multiplayer.multiplayer_peer != null and not multiplayer.is_server() and not players.is_empty()
		bots_btn.modulate.a = 0.75 if cl else 1.0
	if map_btn:
		map_btn.text = "MAP: " + map_choice
		var client: bool = multiplayer.multiplayer_peer != null and not multiplayer.is_server() and not players.is_empty()
		map_btn.modulate.a = 0.75 if client else 1.0


@rpc("authority", "reliable", "call_local")
func sync_players(p: Dictionary) -> void:
	players = p
	_rebuild()


@rpc("authority", "reliable", "call_local")
func start_game(p: Dictionary, map: String, bots := false) -> void:
	Engine.set_meta("fill_bots", bots)
	Engine.set_meta("normal", false)   # fill the empty places with bots
	Engine.set_meta("oam", false)
	Engine.set_meta("map_name", map)   # the map the host picked (or a random one)
	Engine.set_meta("mode", "together")
	Engine.set_meta("net_players", p)
	Engine.set_meta("ranked", ranked)
	get_tree().change_scene_to_file("res://main.tscn")


func _start() -> void:
	if multiplayer.is_server():
		var m := map_choice
		if m == "Random" or ranked:
			m = preload("res://scripts/main.gd").random_map()
		start_game.rpc(players, m, bots_on and not ranked)


func _leave_room() -> void:
	room_id = 0
	looking_for = 0
	if finder:
		finder.close()
	if multiplayer.multiplayer_peer and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	players = {}
	if host_btn:
		_unlock_top()
		status.add_theme_font_size_override("font_size", 16)
		status.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		_rebuild()


func _unlock_top() -> void:
	host_btn.disabled = false
	join_btn.disabled = false
	name_edit.editable = Engine.get_meta("account", "") == ""
	ip_edit.editable = true


func _lock_top() -> void:
	host_btn.disabled = true
	join_btn.disabled = true
	name_edit.editable = false
	ip_edit.editable = false


func _back() -> void:
	_leave_room()
	get_tree().change_scene_to_file("res://ranking.tscn" if ranked else "res://menu.tscn")


func _my_ips() -> Array:
	var out := []
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."):
			out.append(a)
	return out if out.size() > 0 else ["(no network found)"]


# ---------- the board ----------

func _count(team: int) -> int:
	var n := 0
	for id in players:
		if players[id].team == team:
			n += 1
	return n


func _rebuild() -> void:
	_show_map()
	for c in board.get_children():
		c.queue_free()
	board.add_child(_column(RED))
	board.add_child(_column(BLUE))
	# Only the host can start. They can start any time, even alone (BOTS: ON fills the empty places).
	start_btn.visible = multiplayer.is_server() and players.size() > 0
	start_btn.disabled = false


func _column(team: int) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)

	var head := Label.new()
	head.text = NAMES[team]
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.custom_minimum_size = Vector2(480, 40)
	head.add_theme_font_size_override("font_size", 22)
	var hs := StyleBoxFlat.new()
	hs.bg_color = COLORS[team]
	head.add_theme_stylebox_override("normal", hs)
	col.add_child(head)

	var ids := players.keys()
	ids.sort()
	var rows := 0
	for id in ids:
		if players[id].team == team:
			col.add_child(_player_row(team, id))
			rows += 1
	while rows < SLOTS:
		col.add_child(_row(team, 0.18))
		rows += 1
	return col


func _row(team: int, strength: float) -> PanelContainer:
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(480, 82)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(COLORS[team], strength)
	st.border_color = Color(COLORS[team], 0.9)
	st.border_width_bottom = 1
	st.content_margin_left = 16
	st.content_margin_right = 16
	row.add_theme_stylebox_override("panel", st)
	return row


func _player_row(team: int, id: int) -> Control:
	var me: bool = id == multiplayer.get_unique_id()
	var row := _row(team, 0.75 if me else 0.5)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	row.add_child(h)

	var icon := ColorRect.new()
	icon.custom_minimum_size = Vector2(52, 52)
	icon.color = Color(0.3, 0.6, 1.0) if team == BLUE else Color(1.0, 0.35, 0.35)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(icon)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	var name := Label.new()
	name.text = players[id].name + ("  (you)" if me else "") + ("  - host" if id == 1 else "")
	name.add_theme_font_size_override("font_size", 24)
	name.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	v.add_child(name)
	var ready := Label.new()
	ready.text = "READY"
	if players[id].has("rank"):
		ready.text = "READY   -   %s" % Ranks.NAMES[players[id].rank]
	ready.add_theme_font_size_override("font_size", 14)
	ready.add_theme_color_override("font_color", Color(0.85, 1, 0.85))
	v.add_child(ready)

	if me:
		var swap := _button("<->", Color.WHITE, Vector2(70, 46))
		swap.tooltip_text = "Change team"
		swap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		swap.pressed.connect(func(): request_swap.rpc_id(1))
		h.add_child(swap)
	return row


func _edit(hint: String, w: float) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = hint
	e.custom_minimum_size = Vector2(w, 40)
	e.add_theme_font_size_override("font_size", 18)
	return e


func _button(text: String, color: Color, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", 22)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(color, 0.15)
	normal.border_color = Color(color, 0.8)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)
	var hover := normal.duplicate()
	hover.bg_color = Color(color, 0.4)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", normal)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		_back()
