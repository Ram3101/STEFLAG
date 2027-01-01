extends CanvasLayer
## Character pick before every match (person's design, like an agent select screen).
## Left: characters + your team. Middle: the 3D model. Right: role, name and skills.
## One character per team: if a teammate locked one, it is locked for you.
## You can only pick characters you own (buy more in the CHARACTER SHOP).

const Abilities = preload("res://scripts/abilities.gd")
const ShopScreen = preload("res://scripts/shop_screen.gd")
const MODELS := {
	"dash": preload("res://scripts/kai_model.gd"),
	"shield": preload("res://scripts/bruno_model.gd"),
	"heal": preload("res://scripts/mia_model.gd"),
	"rapid": preload("res://scripts/rex_model.gd"),
	"ghost": preload("res://scripts/shade_model.gd"),
	"water": preload("res://scripts/kiff_model.gd"),
	"nature": preload("res://scripts/nayar_model.gd"),
	"eyes": preload("res://scripts/assox_model.gd"),
	"wolf": preload("res://scripts/fenir_model.gd"),
	"ninja": preload("res://scripts/annie_model.gd"),
	"steel": preload("res://scripts/bastion_model.gd"),
	"iron": preload("res://scripts/gallahad_model.gd"),
	"scan": preload("res://scripts/vex_model.gd"),
	"chain": preload("res://scripts/reel_model.gd"),
	"grav": preload("res://scripts/rio_model.gd"),
	"volt": preload("res://scripts/migu_model.gd"),
	"void": preload("res://scripts/nexus_model.gd"),
	"toxic": preload("res://scripts/heza_model.gd"),
	"fox": preload("res://scripts/astrat_model.gd"),
	"reaper": preload("res://scripts/thanatos_model.gd"),
	"angel": preload("res://scripts/azrael_model.gd"),
	"anubis": preload("res://scripts/nekhbet_model.gd"),
}
const CARD := 58.0   # 5 per row (10 characters fit)
const GOLD := Color(1.0, 0.85, 0.45)

var game
var ui: Control
var faces := {}
var owned := []
var shown := ""          # character whose model is on screen
var model: Node3D = null
var holder: Node3D
var t := 0.0
var msg := ""
var msg_t := 0.0


func _ready() -> void:
	layer = 20
	owned = Abilities.owned()
	for id in ShopScreen.FACES:
		if ResourceLoader.exists(ShopScreen.FACES[id]):
			faces[id] = load(ShopScreen.FACES[id])
	var bg := TextureRect.new()
	if ResourceLoader.exists("res://background.png"):
		bg.texture = load("res://background.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.position = Vector2.ZERO
	bg.size = Vector2(1280, 704)
	add_child(bg)
	var dark := ColorRect.new()
	dark.color = Color(0.03, 0.05, 0.1, 0.9)
	dark.position = Vector2.ZERO
	dark.size = Vector2(1280, 704)
	add_child(dark)
	# the 3D model in the middle
	var svc := SubViewportContainer.new()
	svc.position = Vector2(390, 20)
	svc.size = Vector2(500, 600)
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(svc)
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.transparent_bg = true
	sv.size = Vector2i(500, 600)
	svc.add_child(sv)
	var cam := Camera3D.new()
	cam.fov = 40
	sv.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.05, 3.7), Vector3(0, 0.95, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	sv.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.8, 0.95)
	env.environment.ambient_light_energy = 0.7
	sv.add_child(env)
	holder = Node3D.new()
	sv.add_child(holder)
	ui = Control.new()
	ui.position = Vector2.ZERO
	ui.size = Vector2(1280, 704)
	ui.draw.connect(_draw_ui)
	ui.gui_input.connect(_on_input)
	add_child(ui)


func _me_index() -> int:
	return game.units.find(game._local_unit())


func _my_pick() -> Array:
	var i := _me_index()
	return game.picks[i] if i >= 0 and i < game.picks.size() else ["", false]


func _process(delta: float) -> void:
	t += delta
	msg_t -= delta
	var want: String = _my_pick()[0]
	if want != shown:
		shown = want
		if model:
			model.queue_free()
			model = null
		if MODELS.has(want):
			model = MODELS[want].new()
			holder.add_child(model)
	if model:
		holder.rotation.y = sin(t * 0.6) * 0.5
		model.animate(delta, 0.0, false, false)
	ui.queue_redraw()


## The Snatcher cards scroll (person's ask): CARD_ROWS rows show, mouse wheel / arrows move by one row.
const CARD_ROWS := 3
var card_row := 0


func _card_rows_total() -> int:
	return int(ceil(Abilities.ids().size() / 5.0))


func _card_rect(i: int) -> Rect2:
	return Rect2(Vector2(20 + (i % 5) * (CARD + 10), 92 + (i / 5 - card_row) * (CARD + 10)), Vector2(CARD, CARD))


func _card_shown(i: int) -> bool:
	var row := i / 5 - card_row
	return row >= 0 and row < CARD_ROWS


const CARDS_AREA := Rect2(14, 86, 340, CARD_ROWS * (CARD + 10) + 4)


func _scroll_cards(d: int) -> void:
	card_row = clampi(card_row + d, 0, maxi(0, _card_rows_total() - CARD_ROWS))


const LOCK_RECT := Rect2(520, 600, 240, 58)


func _arrow_rect(up: bool) -> Rect2:
	return Rect2(CARDS_AREA.end.x - 9, (CARDS_AREA.position.y) if up else (CARDS_AREA.end.y - 20), 22, 20)


## Who on my team locked this character ("" if nobody).
func _taken_by(id: String) -> String:
	if game.oam:
		return ""   # ONE AND MANY: the whole team plays the same Snatcher
	var me = game._local_unit()
	for j in game.units.size():
		var u = game.units[j]
		if u != me and u.team == me.team and game.picks[j][1] and game.picks[j][0] == id:
			return u.board_name
	return ""


func _on_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if CARDS_AREA.grow(20).has_point(e.position):
			_scroll_cards(-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _card_rows_total() > CARD_ROWS:
		if _arrow_rect(true).has_point(e.position):
			_scroll_cards(-1)
			return
		if _arrow_rect(false).has_point(e.position):
			_scroll_cards(1)
			return
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	if game.oam and game.cap_phase:   # vote: click a teammate's row
		var me = game._local_unit()
		var y := 352.0
		for j in game.units.size():
			if game.units[j].team != me.team:
				continue
			if Rect2(20, y, 330, 50).has_point(e.position):
				if game.units[j] == me:
					_say("You can't vote for yourself.")
				else:
					game.request_cap_vote(j)
				return
			y += 56
		return
	if game.oam and not _i_am_captain():
		_say("Only your captain picks the Snatcher.")
		return
	var mine := _my_pick()
	if mine[1]:
		return
	var ids := Abilities.ids()
	for i in ids.size():
		if _card_shown(i) and _card_rect(i).has_point(e.position):
			var id: String = ids[i]
			if not id in owned:
				_say("Buy %s in the SHOP first." % Abilities.LIST[id].char)
			elif _taken_by(id) != "":
				_say("%s already locked %s." % [_taken_by(id), Abilities.LIST[id].char])
			else:
				game.request_pick(id, false)
			return
	if LOCK_RECT.has_point(e.position):
		_lock()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and (e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER or e.keycode == KEY_SPACE):
		_lock()


func _i_am_captain() -> bool:
	var me = game._local_unit()
	return me != null and game.captains[me.team] == _me_index()


func _lock() -> void:
	if game.oam and (game.cap_phase or not _i_am_captain()):
		return
	var mine := _my_pick()
	if mine[1]:
		return
	if mine[0] == "":
		_say("Click a Snatcher first.")
	elif _taken_by(mine[0]) != "":
		_say("A teammate already locked that one.")
	else:
		game.request_pick(mine[0], true)


func _say(s: String) -> void:
	msg = s
	msg_t = 2.5


func _text(p: Vector2, s: String, size: int, col := Color.WHITE, w := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var f := ThemeDB.fallback_font
	ui.draw_string_outline(f, p, s, align, w, size, 4, Color(0, 0, 0, 0.8))
	ui.draw_string(f, p, s, align, w, size, col)


func _face(id: String, r: Rect2, dim := false) -> void:
	var a: Dictionary = Abilities.LIST[id]
	ui.draw_rect(r, Color(a.color, 0.35))
	if faces.has(id):
		ui.draw_texture_rect(faces[id], r.grow(-4), false)
	else:   # no 3D model yet: draw the ability picture
		ShopScreen.draw_ability_icon(ui, id, r.get_center(), a.color, r.size.x / 70.0)
	if dim:
		ui.draw_rect(r, Color(0, 0, 0, 0.62))


func _lock_icon(c: Vector2, col := Color(1, 1, 1, 0.9)) -> void:
	ui.draw_arc(c + Vector2(0, -6), 8, PI, TAU, 12, col, 3)
	ui.draw_rect(Rect2(c + Vector2(-11, -6), Vector2(22, 17)), col)


func _draw_ui() -> void:
	var me = game._local_unit()
	if me == null:
		return
	var mine := _my_pick()
	# map box
	ui.draw_rect(Rect2(20, 18, 330, 60), Color(0, 0, 0, 0.55))
	ui.draw_rect(Rect2(20, 18, 330, 60), Color(1, 1, 1, 0.25), false, 2)
	_text(Vector2(34, 46), game.map_name.to_upper(), 22, GOLD)
	var mode := "RANKED" if Engine.get_meta("ranked", false) and game.together else ("TOGETHER" if game.together else "SINGLE")
	if game.oam:
		mode = "ONE AND MANY"
	elif Engine.get_meta("normal", false) and game.together:
		mode = "NORMAL"
	_text(Vector2(34, 68), "STANDARD  -  " + mode, 14, Color(1, 1, 1, 0.7))
	# character cards
	var ids := Abilities.ids()
	if _card_rows_total() > CARD_ROWS:   # scroll bar + arrows beside the cards
		var tot := _card_rows_total()
		var bar := Rect2(CARDS_AREA.end.x - 2, CARDS_AREA.position.y + 22, 8, CARDS_AREA.size.y - 44)
		ui.draw_rect(bar, Color(1, 1, 1, 0.12))
		var hh := bar.size.y * CARD_ROWS / tot
		var yy0 := bar.position.y + (bar.size.y - hh) * card_row / maxf(1.0, tot - CARD_ROWS)
		ui.draw_rect(Rect2(bar.position.x, yy0, 8, hh), GOLD)
		for up in [true, false]:
			var ar := _arrow_rect(up)
			var can: bool = card_row > 0 if up else card_row < tot - CARD_ROWS
			var c := ar.get_center()
			var pts := PackedVector2Array([c + Vector2(-8, 4), c + Vector2(8, 4), c + Vector2(0, -6)]) if up else PackedVector2Array([c + Vector2(-8, -4), c + Vector2(8, -4), c + Vector2(0, 6)])
			ui.draw_colored_polygon(pts, GOLD if can else Color(1, 1, 1, 0.25))
	for i in ids.size():
		if not _card_shown(i):
			continue
		var id: String = ids[i]
		var r := _card_rect(i)
		var who := _taken_by(id)
		var has: bool = id in owned
		_face(id, r, who != "" or not has)
		var sel: bool = mine[0] == id
		ui.draw_rect(r, (GOLD if sel else Color(1, 1, 1, 0.35)), false, 4 if sel else 2)
		_text(Vector2(r.position.x + 6, r.end.y - 6), Abilities.LIST[id].char, 14, Color.WHITE)
		if who != "":
			_lock_icon(r.get_center() + Vector2(0, -8))
			_text(Vector2(r.position.x, r.get_center().y + 26), who, 13, Color(1, 0.7, 0.6), CARD, HORIZONTAL_ALIGNMENT_CENTER)
		elif not has:
			_lock_icon(r.get_center() + Vector2(0, -8), GOLD)
			_text(Vector2(r.position.x, r.get_center().y + 26), "%d SF" % Abilities.LIST[id].price, 13, GOLD, CARD, HORIZONTAL_ALIGNMENT_CENTER)
	# my team: who picked what
	_text(Vector2(22, 340), "YOUR TEAM", 16, Color(1, 1, 1, 0.75))
	var y := 352.0
	for j in game.units.size():
		var u = game.units[j]
		if u.team != me.team:
			continue
		var p: Array = game.picks[j]
		var row := Rect2(20, y, 330, 50)
		ui.draw_rect(row, Color(game.TEAM_COLORS[me.team], 0.25 if u == me else 0.12))
		ui.draw_rect(row, Color(1, 1, 1, 0.5 if u == me else 0.2), false, 2)
		if p[0] != "":
			_face(p[0], Rect2(24, y + 4, 42, 42))
		else:
			ui.draw_rect(Rect2(24, y + 4, 42, 42), Color(0, 0, 0, 0.4))
		_text(Vector2(76, y + 22), u.board_name, 17, Color.WHITE)
		if game.oam:
			if game.cap_phase:
				var nv: int = game.cap_vote.count(j)
				_text(Vector2(250, y + 22), "%d vote%s" % [nv, "" if nv == 1 else "s"], 15, GOLD)
				var mi := _me_index()
				if mi >= 0 and mi < game.cap_vote.size() and game.cap_vote[mi] == j:
					ui.draw_rect(row, GOLD, false, 3)
			elif game.captains[me.team] == j:
				_text(Vector2(250, y + 22), "CAPTAIN", 15, GOLD)
		var st: String = (Abilities.LIST[p[0]].char + "  LOCKED") if p[1] else ("Picking..." if p[0] == "" else Abilities.LIST[p[0]].char + "  ...")
		_text(Vector2(76, y + 42), st, 14, GOLD if p[1] else Color(1, 1, 1, 0.6))
		y += 56
	# enemy team: only how many locked in
	var en := 0
	var et := 0
	for j in game.units.size():
		if game.units[j].team != me.team:
			et += 1
			en += 1 if game.picks[j][1] else 0
	_text(Vector2(1040, 690), "ENEMY TEAM  %d/%d LOCKED IN" % [en, et], 15, Color(1, 0.6, 0.55))
	# right: role, name, skills
	if game.oam and game.cap_phase:
		_text(Vector2(390, 250), "VOTE FOR YOUR CAPTAIN", 34, GOLD, 500, HORIZONTAL_ALIGNMENT_CENTER)
		_text(Vector2(390, 300), "Click a teammate on the left (not yourself).", 18, Color(1, 1, 1, 0.8), 500, HORIZONTAL_ALIGNMENT_CENTER)
		_text(Vector2(390, 330), "The captain picks one Snatcher for the whole team.", 18, Color(1, 1, 1, 0.8), 500, HORIZONTAL_ALIGNMENT_CENTER)
		var mi := _me_index()
		var mv: int = game.cap_vote[mi] if mi >= 0 and mi < game.cap_vote.size() else -1
		if mv >= 0:
			_text(Vector2(390, 380), "You voted for %s" % game.units[mv].board_name, 20, Color(0.6, 1.0, 0.7), 500, HORIZONTAL_ALIGNMENT_CENTER)
		var cl := maxi(0, ceili(game.cap_left))
		ui.draw_colored_polygon(PackedVector2Array([Vector2(600, 556), Vector2(640, 528), Vector2(680, 556), Vector2(640, 594)]), Color(0, 0, 0, 0.6))
		_text(Vector2(600, 572), str(cl), 28, Color.WHITE, 80, HORIZONTAL_ALIGNMENT_CENTER)
		return
	if game.oam and not _i_am_captain() and mine[0] == "":
		var c: int = game.captains[me.team]
		var cn: String = game.units[c].board_name if c >= 0 and c < game.units.size() else "?"
		_text(Vector2(390, 280), "Captain %s is picking" % cn, 30, GOLD, 500, HORIZONTAL_ALIGNMENT_CENTER)
		_text(Vector2(390, 320), "for your whole team...", 22, Color(1, 1, 1, 0.8), 500, HORIZONTAL_ALIGNMENT_CENTER)
	if mine[0] != "":
		var a: Dictionary = Abilities.LIST[mine[0]]
		var ri: Dictionary = Abilities.role_of(a.role)
		_text(Vector2(910, 60), ri.name, 18, ri.color)
		_text(Vector2(908, 124), a.char, 64, GOLD)
		var parts: PackedStringArray = a.desc.split("  ", false)
		var keys := ["F", "Q", "X"]
		var yy := 170.0
		for k in parts.size():
			var s := parts[k].strip_edges()
			var kk: String = keys[k] if k < 3 else ""
			var r := Rect2(908, yy, 340, 76)
			ui.draw_rect(r, Color(0, 0, 0, 0.5))
			ui.draw_rect(Rect2(908, yy, 6, 76), a.color)
			var body := s
			if s.length() > 2 and s[1] == ":":
				body = s.substr(2).strip_edges()
			_text(Vector2(922, yy + 26), kk, 22, a.color)
			var lines := _wrap(body, 32)
			for li in mini(lines.size(), 2):
				_text(Vector2(948, yy + 26 + li * 22), lines[li], 16, Color.WHITE)
			yy += 84
		_text(Vector2(908, yy + 20), ri.desc, 15, Color(1, 1, 1, 0.7))
		if not MODELS.has(mine[0]):
			ShopScreen.draw_ability_icon(ui, mine[0], Vector2(640, 300), Color(a.color, 0.8), 3.5)
			_text(Vector2(440, 460), "3D model coming soon", 18, Color(1, 1, 1, 0.6), 400, HORIZONTAL_ALIGNMENT_CENTER)
	elif not game.oam or _i_am_captain():
		_text(Vector2(440, 300), "Pick the team's Snatcher" if game.oam else "Pick your Snatcher", 30, Color(1, 1, 1, 0.8), 400, HORIZONTAL_ALIGNMENT_CENTER)
	# timer + LOCK IN
	var left := maxi(0, ceili(game.pick_left))
	ui.draw_colored_polygon(PackedVector2Array([Vector2(600, 556), Vector2(640, 528), Vector2(680, 556), Vector2(640, 594)]), Color(0, 0, 0, 0.6))
	_text(Vector2(600, 572), str(left), 28, Color.WHITE, 80, HORIZONTAL_ALIGNMENT_CENTER)
	var can: bool = mine[0] != "" and not mine[1] and (not game.oam or _i_am_captain())
	var lc := Color(0.95, 0.3, 0.32) if can else Color(0.35, 0.35, 0.4)
	if mine[1]:
		lc = Color(0.2, 0.55, 0.35)
	ui.draw_rect(LOCK_RECT, lc)
	ui.draw_rect(LOCK_RECT, Color(1, 1, 1, 0.8), false, 2)
	_text(LOCK_RECT.position + Vector2(0, 39), "LOCKED IN" if mine[1] else "LOCK IN", 26, Color.WHITE, LOCK_RECT.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	if game.pick_end >= 0:
		_text(Vector2(390, 680), "MATCH STARTING...", 22, GOLD, 500, HORIZONTAL_ALIGNMENT_CENTER)
	elif msg_t > 0:
		_text(Vector2(390, 680), msg, 18, Color(1, 0.75, 0.6), 500, HORIZONTAL_ALIGNMENT_CENTER)
	elif game.oam and not _i_am_captain():
		_text(Vector2(390, 680), "Your captain picks the Snatcher for everyone.", 16, Color(1, 1, 1, 0.6), 500, HORIZONTAL_ALIGNMENT_CENTER)
	elif game.oam:
		_text(Vector2(390, 680), "You are the CAPTAIN: click a Snatcher, then LOCK IN", 16, GOLD, 500, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_text(Vector2(390, 680), "Click a Snatcher, then LOCK IN (Enter)", 16, Color(1, 1, 1, 0.6), 500, HORIZONTAL_ALIGNMENT_CENTER)


func _wrap(s: String, n: int) -> Array:
	var out := []
	var cur := ""
	for w in s.split(" ", false):
		if cur.length() + w.length() + 1 > n and cur != "":
			out.append(cur)
			cur = w
		else:
			cur = w if cur == "" else cur + " " + w
	if cur != "":
		out.append(cur)
	return out
