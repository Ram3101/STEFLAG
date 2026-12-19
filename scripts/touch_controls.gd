extends CanvasLayer
## Phone / iPad controls, shown only on a touch screen.
## Left: move pad (8 bars). Drag your thumb on it to walk that way.
## Right: gun button. Drag from it to aim and shoot that way. Tap = shoot straight.
## Above the gun: TAKE (= hold E), SCORE (= hold Q) and RUN (= hold Shift). Top: BOARD (= Tab) and EXIT (= Esc).

## What the touch controls want right now. unit.gd reads this.
static var state := {"dir": Vector2.ZERO, "aim": Vector2.ZERO, "fire": false,
		"take": false, "score": false, "board": false, "run": false, "skill": false}
static var active := false

const PAD_C := Vector2(170, 540)      # middle of the move pad
const PAD_R := 120.0                  # how far your thumb can go
const GUN_C := Vector2(1100, 560)     # middle of the gun button
const GUN_R := 62.0
const AIM_R := 130.0                  # drag ring around the gun button
const TAKE_C := Vector2(920, 560)
const SCORE_C := Vector2(960, 440)
const RUN_C := Vector2(1100, 390)
const SKILL_C := Vector2(1200, 290)
const SMALL_R := 46.0
const BOARD_RECT := Rect2(1150, 70, 110, 44)
const EXIT_RECT := Rect2(1150, 14, 110, 44)

signal exit_pressed

var pad_touch := -1
var pad_pos := PAD_C
var gun_touch := -1
var gun_pos := GUN_C
var take_touch := -1
var score_touch := -1
var board_touch := -1
var run_touch := -1
var skill_touch := -1
var view: Control


func _init() -> void:
	layer = 20


func _ready() -> void:
	state = {"dir": Vector2.ZERO, "aim": Vector2.ZERO, "fire": false,
			"take": false, "score": false, "board": false, "run": false, "skill": false}
	# Phones and iPads show them at once; any other screen after the first touch.
	active = OS.has_feature("mobile") or Engine.get_meta("force_touch", false)
	view = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.draw.connect(_draw_controls)
	add_child(view)
	view.visible = active


func _input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	if not active:
		active = true
		view.visible = true
	var i: int = event.index
	var p: Vector2 = event.position
	if event is InputEventScreenTouch and event.pressed:
		if EXIT_RECT.has_point(p):
			get_viewport().set_input_as_handled()
			exit_pressed.emit.call_deferred()
			return
		elif BOARD_RECT.has_point(p):
			board_touch = i
		elif p.distance_to(TAKE_C) < SMALL_R + 10:
			take_touch = i
		elif p.distance_to(SCORE_C) < SMALL_R + 10:
			score_touch = i
		elif p.distance_to(RUN_C) < SMALL_R + 10:
			run_touch = i
		elif p.distance_to(SKILL_C) < SMALL_R + 10:
			skill_touch = i
		elif p.distance_to(GUN_C) < AIM_R:
			gun_touch = i
			gun_pos = p
		elif p.x < 640 and pad_touch == -1:
			pad_touch = i
			pad_pos = p
		else:
			return
	elif event is InputEventScreenTouch:   # finger lifted
		if i == pad_touch:
			pad_touch = -1
			pad_pos = PAD_C
		if i == gun_touch:
			gun_touch = -1
			gun_pos = GUN_C
		if i == take_touch:
			take_touch = -1
		if i == score_touch:
			score_touch = -1
		if i == board_touch:
			board_touch = -1
		if i == run_touch:
			run_touch = -1
		if i == skill_touch:
			skill_touch = -1
	else:   # finger moved
		if i == pad_touch:
			pad_pos = p
		elif i == gun_touch:
			gun_pos = p
		else:
			return
	_update_state()
	view.queue_redraw()
	get_viewport().set_input_as_handled()


func _update_state() -> void:
	var d := Vector2.ZERO
	if pad_touch != -1:
		var off := pad_pos - PAD_C
		if off.length() > 18:
			# 8 directions, like the 8 bars on the pad
			d = Vector2.RIGHT.rotated(snappedf(off.angle(), PI / 4))
	state.dir = d
	var aim := Vector2.ZERO
	if gun_touch != -1:
		var off := gun_pos - GUN_C
		if off.length() > 14:
			aim = off.normalized()
	state.aim = aim
	state.fire = gun_touch != -1
	state.take = take_touch != -1
	state.score = score_touch != -1
	state.board = board_touch != -1
	state.run = run_touch != -1
	state.skill = skill_touch != -1


func _draw_controls() -> void:
	var bar := Color(0.78, 0.82, 0.88, 0.55)
	var lit := Color(1, 1, 1, 0.9)
	var dir: Vector2 = state.dir
	# Move pad: 8 bars pointing out from the middle.
	for k in 8:
		var a := k * PI / 4
		var on := dir != Vector2.ZERO and absf(angle_difference(dir.angle(), a)) < 0.1
		var pts := PackedVector2Array()
		var fwd := Vector2.RIGHT.rotated(a)
		var side := fwd.orthogonal()
		var c := PAD_C + fwd * 72
		for s in [Vector2(-34, -17), Vector2(34, -17), Vector2(34, 17), Vector2(-34, 17)]:
			pts.append(c + fwd * s.x + side * s.y)
		view.draw_colored_polygon(pts, lit if on else bar)
	view.draw_circle(pad_pos if pad_touch != -1 else PAD_C, 26, Color(1, 1, 1, 0.35))

	# Gun button (drag to aim).
	if gun_touch != -1:
		view.draw_arc(GUN_C, AIM_R, 0, TAU, 48, Color(1, 1, 1, 0.25), 3)
		var aim: Vector2 = state.aim
		if aim != Vector2.ZERO:
			view.draw_line(GUN_C, GUN_C + aim * AIM_R, Color(1, 0.4, 0.3, 0.8), 5)
	view.draw_circle(GUN_C, GUN_R, Color(0.7, 0.7, 0.7, 0.85 if gun_touch != -1 else 0.6))
	_draw_gun(GUN_C)

	_small_button(TAKE_C, "TAKE", "E", take_touch != -1, Color(0.3, 0.6, 1.0))
	_small_button(SCORE_C, "SCORE", "Q", score_touch != -1, Color(0.3, 0.85, 0.4))
	_small_button(RUN_C, "RUN", "Shift", run_touch != -1, Color(1.0, 0.75, 0.15))
	_small_button(SKILL_C, "SKILL", "F", skill_touch != -1, Color(0.75, 0.45, 1.0))
	_rect_button(BOARD_RECT, "BOARD", board_touch != -1)
	_rect_button(EXIT_RECT, "MENU", false)


func _draw_gun(c: Vector2) -> void:
	# A simple rifle made of boxes, pointing up-right.
	var t := Transform2D(-0.6, c)
	var col := Color(0.08, 0.08, 0.08)
	var parts := [Rect2(-34, -6, 50, 12), Rect2(16, -3, 26, 6), Rect2(-44, -8, 14, 18),
			Rect2(-6, 4, 9, 18), Rect2(6, 4, 7, 14)]
	for r in parts:
		var pts := PackedVector2Array([t * r.position, t * Vector2(r.end.x, r.position.y),
				t * r.end, t * Vector2(r.position.x, r.end.y)])
		view.draw_colored_polygon(pts, col)


func _small_button(c: Vector2, text: String, key: String, down: bool, col: Color) -> void:
	view.draw_circle(c, SMALL_R, Color(col, 0.85 if down else 0.5))
	var f := ThemeDB.fallback_font
	view.draw_string(f, c + Vector2(-SMALL_R, 2), text, HORIZONTAL_ALIGNMENT_CENTER, SMALL_R * 2, 17, Color.WHITE)
	view.draw_string(f, c + Vector2(-SMALL_R, 22), key, HORIZONTAL_ALIGNMENT_CENTER, SMALL_R * 2, 14, Color(1, 1, 1, 0.7))


func _rect_button(r: Rect2, text: String, down: bool) -> void:
	view.draw_rect(r, Color(0.15, 0.15, 0.2, 0.85 if down else 0.6))
	view.draw_string(ThemeDB.fallback_font, r.position + Vector2(0, 29), text,
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18, Color.WHITE)
