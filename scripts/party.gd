extends Control
## Ranked party screen: up to 5 friends in a party, you in the middle.
## Friends join your party with your PARTY CODE.
## The leader presses START: the game finds another party at most 1 rank
## above or below yours (same Wi-Fi or Radmin VPN), and your party plays theirs.

const Background = preload("res://scripts/background.gd")

const Ranks = preload("res://scripts/ranks.gd")
const Profile = preload("res://scripts/profile.gd")
const PORT := 7777
const FIND_PORT := 7778
const PARTY_SIZE := 5
const FriendsBox = preload("res://scripts/friends_box.gd")
const MID := 505.0            # middle of the space left of the friends box

# Everyone connected to this computer's room: { peer id: {name, team, rank} }
# Before a match only your party is here. In a match, the other party joins as RED.
var players := {}
var code := 0                 # party code (6 digits) when we are the leader
var finder := PacketPeerUDP.new()
var asking := ""              # what we are broadcasting ("" = nothing)
var ask_t := 0.0
var ask_left := 0.0
var searching := false        # leader: looking for another party
var search_time := 0.0
var red_expected := 0         # match host: how many players the other party has
var start_t := -1.0           # match host: seconds until the match starts

var cards: HBoxContainer
var status: Label
var code_label: Label
var start_btn: Button
var join_edit: LineEdit
var join_btn: Button

var friends: PanelContainer   # the FRIENDS box on the right


var normal := false   # NORMAL mode (MORE in the menu): like Ranked, but no rank points

var oam := false      # ONE AND MANY (MORE in the menu): BOTS ON = start at once, OFF = find players
var obo := false      # ONE BY ONE (MORE in the menu): 1 vs 1 in the Roman Arena
var swd := false      # SWORDSMAN (MORE in the menu): 8 teams of 2, swords only
var plant := false    # STORM FLAG (MORE in the menu): rounds, plant / pull out the flag
var bots := true
var bots_btn: Button

func _tag() -> String:
	if oam:
		return "ONE AND MANY"
	if obo:
		return "ONE BY ONE"
	if swd:
		return "SWORDSMAN"
	if plant:
		return "STORM FLAG"
	return "NORMAL" if normal else "RANKED"


## The map for the match (ONE BY ONE: the arena, SWORDSMAN: the tournament map with a shared seed).
func _pick_map() -> String:
	if obo:
		return preload("res://scripts/main.gd").OBO_MAP
	if swd:
		return "Gauntlet:%d" % (randi() % 1000000)
	if plant:
		return preload("res://scripts/main.gd").plant_maps().pick_random()
	return preload("res://scripts/main.gd").random_map()


## How many players a party can have (SWORDSMAN: teams of 2).
func _party_max() -> int:
	return 2 if swd else PARTY_SIZE


## The word used in the search messages (no spaces).
func _proto() -> String:
	if obo:
		return "OBO"
	if swd:
		return "SWD"
	if plant:
		return "STF"
	return "OAM" if oam else _tag()


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	normal = Engine.get_meta("normal", false)
	oam = Engine.get_meta("oam", false)
	obo = Engine.get_meta("obo", false)
	swd = Engine.get_meta("swd", false)
	plant = Engine.get_meta("plant", false)
	Ranks.check_unfinished()
	if not normal and Ranks.ban_left() != 0:   # banned: back to the Ranking screen
		get_tree().change_scene_to_file.call_deferred("res://ranking.tscn")
		return
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)

	var back := _button("<  BACK", Color(0.7, 0.7, 0.7), Vector2(130, 40), 18)
	back.position = Vector2(24, 18)
	back.pressed.connect(_back)
	add_child(back)

	var title := _label(_tag(), 30, Color(1, 0.95, 0.5))
	title.position = Vector2(0, 18)
	title.size = Vector2(MID * 2, 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	code_label = _label("", 18, Color(0.85, 0.9, 1.0))
	code_label.position = Vector2(0, 62)
	code_label.size = Vector2(MID * 2, 30)
	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(code_label)

	cards = HBoxContainer.new()
	cards.position = Vector2(0, 104)
	cards.size = Vector2(MID * 2, 440)
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards.add_theme_constant_override("separation", 12)
	add_child(cards)

	status = _label("", 18, Color(0.85, 0.85, 0.85))
	status.position = Vector2(0, 552)
	status.size = Vector2(MID * 2, 28)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(status)

	start_btn = _button("START", Color(0.3, 0.95, 0.85), Vector2(300, 66), 34)
	start_btn.position = Vector2(MID - 150, 590)
	start_btn.pressed.connect(_on_start)
	add_child(start_btn)

	# ONE AND MANY: bots on (start at once) or off (find other players)
	bots_btn = _button("BOTS: ON", Color(1.0, 0.6, 0.3), Vector2(200, 56), 22)
	bots_btn.position = Vector2(MID - 150 - 220, 595)
	bots_btn.tooltip_text = "ON: start a match with bots right away.  OFF: find other players."
	bots_btn.pressed.connect(func(): set_bots.rpc(not bots))
	bots_btn.visible = false
	add_child(bots_btn)

	# Join a friend's party.
	var jbox := HBoxContainer.new()
	jbox.position = Vector2(24, 650)
	jbox.add_theme_constant_override("separation", 8)
	add_child(jbox)
	join_edit = LineEdit.new()
	join_edit.placeholder_text = "Friend's party code"
	join_edit.custom_minimum_size = Vector2(200, 40)
	join_edit.add_theme_font_size_override("font_size", 16)
	jbox.add_child(join_edit)
	join_btn = _button("JOIN", Color(0.4, 0.7, 1.0), Vector2(90, 40), 18)
	join_btn.pressed.connect(_join_party)
	jbox.add_child(join_btn)

	friends = FriendsBox.new()
	friends.kind = "party"
	friends.get_code = func(): return code
	friends.can_invite = func(): return not obo and _team_count(0) < _party_max() and not searching
	friends.popup_center = Vector2(MID, 320)
	friends.message.connect(func(t): status.text = t)
	friends.accepted.connect(_on_invite_accepted)
	add_child(friends)

	multiplayer.peer_disconnected.connect(_on_peer_left)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(func(): _open_party("Could not reach that party."))
	multiplayer.server_disconnected.connect(_on_leader_left)

	_open_party("")
	# Came here from a Together invite or a friend's ranked invite?
	var auto: int = Engine.get_meta("auto_join", 0)
	Engine.set_meta("auto_join", 0)
	if auto != 0:
		join_edit.text = str(auto)
		_join_party()
	# Pressed R after a ranked match: start looking for a new one at once.
	elif Engine.get_meta("auto_invite", "") != "":
		pending_invite = Engine.get_meta("auto_invite", "")
		Engine.set_meta("auto_invite", "")
		status.text = "Inviting %s ..." % pending_invite
	elif Engine.get_meta("auto_search", false):
		Engine.set_meta("auto_search", false)
		_on_start.call_deferred()


## We said ACCEPT to a friend's invite.
func _on_invite_accepted(c: int, kind: String) -> void:
	if kind == "party":
		join_edit.text = str(c)
		_join_party()
	else:
		# It is a Together room: go to the Together screen and join there.
		_close()
		Engine.set_meta("auto_join", c)
		Engine.set_meta("mode", "together")
		Engine.set_meta("ranked", false)
		get_tree().change_scene_to_file("res://lobby.tscn")


# ---------- your party ----------

func _my_name() -> String:
	return Engine.get_meta("account", "Player")


## Open our own party (we are the leader).
func _open_party(msg: String) -> void:
	_close()
	var peer := ENetMultiplayerPeer.new()
	peer.set_bind_ip(_bind_ip())
	if peer.create_server(PORT, 9) != OK:
		status.text = "Could not open a party. Is the game already open on this PC?"
		return
	multiplayer.multiplayer_peer = peer
	code = randi_range(100000, 999999)
	finder = PacketPeerUDP.new()
	finder.set_broadcast_enabled(true)
	finder.bind(FIND_PORT, _bind_ip())
	players = {1: {"name": _my_name(), "team": 0, "rank": Ranks.my_rank(), "avatar": Profile.my_avatar_bytes(), "ability": preload("res://scripts/abilities.gd").my_ability(), "role": preload("res://scripts/abilities.gd").my_role()}}
	code_label.text = "PARTY CODE:  %d     (friends type it to join you)" % code
	status.text = msg
	join_edit.editable = true
	join_btn.disabled = false
	_rebuild()


func _close() -> void:
	searching = false
	asking = ""
	start_t = -1.0
	red_expected = 0
	finder.close()
	if multiplayer.multiplayer_peer and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	players = {}
	code = 0


func _join_party() -> void:
	var c := join_edit.text.strip_edges()
	if c.length() != 6 or not c.is_valid_int():
		status.text = "Type your friend's 6-digit party code."
		return
	_close()
	finder = PacketPeerUDP.new()
	finder.set_broadcast_enabled(true)
	finder.bind(0, _bind_ip())
	asking = "ROOM? " + c
	ask_t = 0.0
	ask_left = 6.0
	code_label.text = ""
	status.text = "Looking for party %s ..." % c
	join_edit.editable = false
	join_btn.disabled = true
	_rebuild()


func _connect_to(ip: String) -> void:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT) != OK:
		_open_party("Could not join.")
		return
	multiplayer.multiplayer_peer = peer


func _on_connected() -> void:
	var team: int = Engine.get_meta("match_team", 0)
	register.rpc_id(1, _my_name(), Ranks.my_rank(), team, Engine.get_meta("match_size", 0))
	var png := Profile.my_avatar_bytes()
	if not png.is_empty():
		set_avatar.rpc_id(1, png)
	set_ability.rpc_id(1, preload("res://scripts/abilities.gd").my_ability())
	set_role.rpc_id(1, preload("res://scripts/abilities.gd").my_role())
	status.text = "Joined! Waiting for the leader to press START." if team == 0 else "Match found! Get ready..."


func _on_leader_left() -> void:
	if Engine.get_meta("match_team", 0) == 1:
		return   # we are moving to the match host, this is expected
	_open_party("Your party leader left.")


func _on_peer_left(id: int) -> void:
	if multiplayer.is_server() and players.has(id):
		players.erase(id)
		_sync_all()


## Leader / match host: someone joins.
## team 0 = joining my party, team 1 = the other party joining for a match.
@rpc("any_peer", "reliable")
func register(pname: String, rank: int, team: int, party_size: int) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	for other in players:
		if players[other].name.to_lower() == pname.to_lower():
			refused.rpc_id(id, "Someone here already uses your name.")
			return
	if team == 0 and (_team_count(0) >= _party_max() or searching):
		refused.rpc_id(id, "That party is full or already searching.")
		return
	players[id] = {"name": pname, "team": team, "rank": rank}
	if team == 1:
		red_expected = maxi(red_expected, party_size)
		if _team_count(1) >= red_expected:
			start_t = 1.0   # everyone from the other party is here
	_sync_all()


@rpc("authority", "reliable")
func refused(why: String) -> void:
	_open_party(why)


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
	set_bots.rpc(bots)


@rpc("authority", "reliable", "call_local")
func set_bots(on: bool) -> void:
	bots = on
	bots_btn.text = "BOTS: ON" if on else "BOTS: OFF"


@rpc("authority", "reliable", "call_local")
func sync_players(p: Dictionary) -> void:
	players = p
	_rebuild()


# ---------- finding a match ----------

## The rank of a party is the highest rank in it.
func _party_rank() -> int:
	var r := 0
	for id in players:
		if players[id].team == 0:
			r = maxi(r, players[id].rank)
	return r


func _team_count(team: int) -> int:
	var n := 0
	for id in players:
		if players[id].team == team:
			n += 1
	return n


func _on_start() -> void:
	if not multiplayer.is_server():
		return
	if (oam or obo or swd or plant) and bots and not searching:   # bots fill the places: start right away
		start_game.rpc(players, _pick_map(), true, oam, true, obo, swd, plant)
		return
	if searching:
		searching = false
		asking = ""
		set_searching.rpc(false)
		return
	searching = true
	search_time = 0.0
	asking = _proto() + "? %d %d %d" % [_party_rank(), _team_count(0), code]
	ask_t = 0.0
	ask_left = 1e9
	set_searching.rpc(true)


@rpc("authority", "reliable", "call_local")
func set_searching(on: bool) -> void:
	start_btn.text = "CANCEL" if on else "START"
	bots_btn.disabled = on
	status.text = "Finding a match ..." if on else ""


## The other party's leader tells its members: "go join that match host".
@rpc("authority", "reliable", "call_local")
func move_to(ip: String, party_size: int) -> void:
	Engine.set_meta("match_team", 1)
	Engine.set_meta("match_size", party_size)
	status.text = "Match found! Joining..."
	await get_tree().create_timer(0.4).timeout
	finder.close()
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_connect_to(ip)


@rpc("authority", "reliable", "call_local")
func start_game(p: Dictionary, map: String, is_normal := false, is_oam := false, with_bots := false, is_obo := false, is_swd := false, is_plant := false) -> void:
	Engine.set_meta("plant", is_plant)
	Engine.set_meta("swd", is_swd)
	Engine.set_meta("oam", is_oam)
	Engine.set_meta("obo", is_obo)
	Engine.set_meta("fill_bots", with_bots)
	Engine.set_meta("map_name", map)   # the host picked a random map
	Engine.set_meta("mode", "together")
	Engine.set_meta("ranked", not is_normal)   # NORMAL: no rank points, no ban
	Engine.set_meta("normal", is_normal)
	Engine.set_meta("match_team", 0)
	Engine.set_meta("net_players", p)
	get_tree().change_scene_to_file("res://main.tscn")


var pending_invite := ""   # came from the menu's FRIENDS box: invite this friend
var pending_t := 0.0


func _process(delta: float) -> void:
	# Wait until the friend's "I'm online" message arrives, then invite them.
	if pending_invite != "":
		pending_t += delta
		if friends.seen.has(pending_invite.to_lower()):
			friends.invite(pending_invite)
			pending_invite = ""
		elif pending_t > 5.0:
			status.text = "%s is not online right now." % pending_invite
			pending_invite = ""
	if searching:
		search_time += delta
		status.text = "Finding a match ...  %d s" % int(search_time)

	if start_t > 0:
		start_t -= delta
		if start_t <= 0:
			start_game.rpc(players, _pick_map(), normal, oam, false, obo, swd, plant)
			return

	# Answer other computers.
	while finder.get_available_packet_count() > 0:
		var msg := finder.get_packet().get_string_from_utf8()
		var ip := finder.get_packet_ip()
		var port := finder.get_packet_port()
		var w := msg.split(" ")
		if code != 0 and msg == "ROOM? %d" % code:
			_reply(ip, port, "ROOM! %d" % code)
		elif searching and w[0] == _proto() + "?" and w.size() == 4:
			# Another party is searching. Match if ranks are at most 1 apart.
			# The party with the bigger code hosts, so only one side answers.
			# (NORMAL: any rank can play together.)
			if (normal or absi(w[1].to_int() - _party_rank()) <= 1) and code > w[3].to_int():
				_reply(ip, port, _proto() + "! %d %d" % [_party_rank(), code])
		elif asking.begins_with("ROOM?") and msg == "ROOM! " + asking.substr(6):
			asking = ""
			finder.close()
			_connect_to(ip)
			return
		elif asking.begins_with(_proto() + "?") and w[0] == _proto() + "!" and searching:
			# A match host answered: our whole party moves there as RED.
			searching = false
			asking = ""
			move_to.rpc(ip, _team_count(0))
			return

	# Keep asking.
	if asking != "":
		ask_left -= delta
		if ask_left <= 0:
			asking = ""
			_open_party("Party not found. Check the code, and that you are on the same Wi-Fi or Radmin VPN.")
			return
		ask_t -= delta
		if ask_t <= 0:
			ask_t = 0.5
			for addr in _search_addresses():
				finder.set_dest_address(addr, FIND_PORT)
				finder.put_packet(asking.to_utf8_buffer())


func _reply(ip: String, port: int, text: String) -> void:
	finder.set_dest_address(ip, port)
	finder.put_packet(text.to_utf8_buffer())


## Which network address to listen on. Normally all of them ("*").
## (Only changed when testing several copies of the game on one computer.)
func _bind_ip() -> String:
	return Engine.get_meta("bind_ip", "*")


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


# ---------- the 5 cards ----------

func _rebuild() -> void:
	for c in cards.get_children():
		c.queue_free()
	var me := multiplayer.get_unique_id()
	var my_team: int = players[me].team if players.has(me) else 0
	# Me in the middle, my party friends on the sides.
	var friends := []
	for id in players:
		if id != me and players[id].team == my_team:
			friends.append(id)
	for k in ([-1] if obo else ([-1, 0] if swd else [2, 0, -1, 1, 3])):   # me in the middle, friends left and right (1 vs 1: only me)
		if k == -1:
			cards.add_child(_card(me if players.has(me) else 0, true))
		else:
			cards.add_child(_card(friends[k] if friends.size() > k else 0, false))
	start_btn.visible = multiplayer.is_server() and my_team == 0
	bots_btn.visible = (oam or obo or swd or plant) and start_btn.visible
	if not start_btn.visible and code_label.text != "":
		code_label.text = ""


func _card(id: int, middle: bool) -> Control:
	var size := Vector2(250, 430) if middle else Vector2(175, 360)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = size
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var st := StyleBoxFlat.new()
	st.set_corner_radius_all(8)
	st.set_border_width_all(3 if middle else 2)
	if id == 0:
		st.bg_color = Color(1, 1, 1, 0.06)
		st.border_color = Color(1, 1, 1, 0.18)
		panel.add_theme_stylebox_override("panel", st)
		var plus := Button.new()
		plus.text = "+"
		plus.flat = true
		plus.add_theme_font_size_override("font_size", 48)
		plus.add_theme_color_override("font_color", Color(1, 1, 1, 0.5))
		plus.tooltip_text = "Invite a friend"
		plus.pressed.connect(func():
			status.text = "Tell your friend your PARTY CODE: %d" % code if code != 0 else "Only the party leader can invite.")
		panel.add_child(plus)
		return panel

	var p: Dictionary = players[id]
	var rc := Ranks.color_of(p.rank)
	st.bg_color = Color(0.12, 0.2, 0.32) if middle else Color(0.1, 0.16, 0.25)
	st.border_color = rc
	panel.add_theme_stylebox_override("panel", st)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)

	# A big round "avatar" with the first letter of the name.
	var avatar := Label.new()
	avatar.text = p.name.left(1).to_upper()
	avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.custom_minimum_size = Vector2(130, 130) if middle else Vector2(84, 84)
	avatar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	avatar.add_theme_font_size_override("font_size", 64 if middle else 48)
	var av := StyleBoxFlat.new()
	av.bg_color = Color(0.3, 0.6, 1.0)
	av.set_corner_radius_all(80)
	av.border_color = rc
	av.set_border_width_all(4)
	avatar.add_theme_stylebox_override("normal", av)
	v.add_child(avatar)

	var ready := _label("READY", 16, Color(0.85, 1, 0.85))
	ready.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ready)

	var name := _label(p.name, 26 if middle else 19, Color.WHITE)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ns := StyleBoxFlat.new()
	ns.bg_color = Color(1, 0.95, 0.5, 0.9) if middle else Color(1, 1, 1, 0.15)
	name.add_theme_stylebox_override("normal", ns)
	if middle:
		name.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
		name.add_theme_constant_override("outline_size", 0)
	v.add_child(name)

	var rank := _label(Ranks.NAMES[p.rank], 24 if middle else 18, rc)
	rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(rank)

	if id == 1 and players.size() > 1:
		var lead := _label("leader", 14, Color(0.8, 0.8, 0.8))
		lead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(lead)
	return panel


# ---------- helpers ----------

func _back() -> void:
	_close()
	Engine.set_meta("match_team", 0)
	get_tree().change_scene_to_file("res://menu.tscn" if normal else "res://ranking.tscn")


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l


func _button(text: String, color: Color, size: Vector2, font: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.size = size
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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		_back()

