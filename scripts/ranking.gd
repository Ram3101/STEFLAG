extends Control
## Ranking mode: your rank, the rank board, and FIND MATCH.
## FIND MATCH looks for a ranked room no more than 1 rank above or below you.

const Background = preload("res://scripts/background.gd")

const Ranks = preload("res://scripts/ranks.gd")


var ban_find: Button
var ban_label: Label
var ban_note := ""
var ban_tick := 0.0


func _process(delta: float) -> void:
	ban_tick += delta
	if ban_tick >= 1.0:
		ban_tick = 0.0
		_update_ban()


func _update_ban() -> void:
	var left := Ranks.ban_left()
	var text := ban_note
	if left == Ranks.FOREVER:
		text += ("\n" if text != "" else "") + "BANNED FROM RANKED FOREVER"
	elif left > 0:
		text += ("\n" if text != "" else "") + "Ranked ban: %s left" % Ranks.time_text(left)
	ban_label.text = text
	ban_find.disabled = left != 0


func _ready() -> void:
	preload("res://scripts/music.gd").play(get_tree())   # lobby song
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Background.add_to(self)

	var ban_msg := Ranks.check_unfinished()
	var rp := Ranks.my_rp()
	var rank := Ranks.rank_of(rp)

	# Left side: you, FIND MATCH, Back.
	var box := VBoxContainer.new()
	box.position = Vector2(90, 60)
	box.add_theme_constant_override("separation", 18)
	add_child(box)

	box.add_child(_label("RANKING", 48, Color(1, 0.95, 0.5)))
	box.add_child(_label(Engine.get_meta("account", ""), 26, Color.WHITE))
	box.add_child(_label(Ranks.NAMES[rank], 40, Ranks.color_of(rank)))
	if rank < Ranks.NAMES.size() - 1:
		var into := rp - rank * Ranks.RP_PER_RANK
		box.add_child(_label("%d / %d RP to next rank" % [into, Ranks.RP_PER_RANK], 18, Color(0.8, 0.8, 0.8)))
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(360, 18)
		bar.max_value = Ranks.RP_PER_RANK
		bar.value = into
		bar.show_percentage = false
		box.add_child(bar)
	else:
		box.add_child(_label("%d RP - the top!" % rp, 18, Color(0.8, 0.8, 0.8)))

	var lo := maxi(rank - 1, 0)
	var hi := mini(rank + 1, Ranks.NAMES.size() - 1)
	box.add_child(_label("You play against: %s to %s" % [Ranks.NAMES[lo], Ranks.NAMES[hi]], 18, Color(0.85, 1, 0.85)))
	box.add_child(_label("Win: +%d RP     Lose: -%d RP" % [Ranks.WIN_RP, Ranks.LOSE_RP], 18, Color(0.8, 0.8, 0.8)))

	var find := _button("PLAY RANKED", Color(0.3, 0.85, 0.4), Vector2(360, 70), 32)
	find.pressed.connect(func():
		Engine.set_meta("mode", "together")
		Engine.set_meta("ranked", true)
		Engine.set_meta("normal", false)
		Engine.set_meta("oam", false)
		Engine.set_meta("obo", false)
		Engine.set_meta("swd", false)
		Engine.set_meta("plant", false)
		get_tree().change_scene_to_file("res://party.tscn"))
	box.add_child(find)
	ban_find = find
	ban_label = _label("", 20, Color(1, 0.45, 0.4))
	ban_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	ban_label.custom_minimum_size = Vector2(520, 0)
	box.add_child(ban_label)
	var why: String = Engine.get_meta("menu_msg", "")
	Engine.set_meta("menu_msg", "")
	ban_note = ban_msg if ban_msg != "" else why
	_update_ban()

	var back := _button("Back", Color(0.5, 0.5, 0.5), Vector2(200, 50), 22)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	box.add_child(back)

	# Right side: the rank board, GOD at the top.
	var board := VBoxContainer.new()
	board.position = Vector2(700, 24)
	board.add_theme_constant_override("separation", 3)
	add_child(board)
	for i in range(Ranks.NAMES.size() - 1, -1, -1):
		var row := PanelContainer.new()
		row.custom_minimum_size = Vector2(480, 47)
		var st := StyleBoxFlat.new()
		var c := Ranks.color_of(i)
		st.bg_color = Color(c, 0.55 if i == rank else 0.15)
		st.border_color = Color.WHITE if i == rank else Color(c, 0.6)
		st.set_border_width_all(3 if i == rank else 1)
		st.set_corner_radius_all(6)
		st.content_margin_left = 16
		row.add_theme_stylebox_override("panel", st)
		var text: String = Ranks.NAMES[i]
		text += "   %d+ RP" % (i * Ranks.RP_PER_RANK)
		if i == rank:
			text += "   <- YOU"
		row.add_child(_label(text, 22, c if i != rank else Color.WHITE))
		board.add_child(row)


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
	b.add_theme_font_size_override("font_size", font)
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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://menu.tscn")
