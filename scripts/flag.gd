extends Node2D
## A team flag. state is "base", "carried" or "dropped".

var team := 0
var color := Color.WHITE
var state := "base"
var carrier = null
var home := Vector2.ZERO
var return_t := 0.0


func _ready() -> void:
	z_index = 3


func _process(_delta: float) -> void:
	if state == "carried" and carrier:
		global_position = carrier.global_position + Vector2(6, -10)
	queue_redraw()


func _draw() -> void:
	draw_line(Vector2(0, 10), Vector2(0, -18), Color(0.9, 0.9, 0.9), 3)
	draw_colored_polygon(PackedVector2Array([Vector2(1, -18), Vector2(22, -12), Vector2(1, -5)]), color)
	draw_polyline(PackedVector2Array([Vector2(1, -18), Vector2(22, -12), Vector2(1, -5)]), Color.BLACK, 1.5)
	if state == "dropped":
		# Ring that shrinks until the flag goes home by itself.
		draw_arc(Vector2(0, -4), 22, -PI / 2, -PI / 2 + TAU * return_t / 12.0, 32, Color(color, 0.9), 3)
