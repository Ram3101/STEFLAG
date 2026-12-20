extends Area2D
## A bullet. Flies straight, hurts the other team, stops at walls.

const SPEED := 650.0
const DAMAGE := 25

var team := 0
var shooter = null   # who fired it (for the kill board)
var dir := Vector2.RIGHT
var life := 1.2
var air := false     # KAI's X: air blast that locks the enemy's gun for 5 s
const AIR_SPEED := 480.0
const LOCK_TIME := 5.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 | 2   # units and walls
	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12 if air else 3
	cs.shape = shape
	add_child(cs)
	body_entered.connect(_on_body_entered)
	z_index = 4
	add_to_group("bullets")


func _physics_process(delta: float) -> void:
	position += dir * (AIR_SPEED if air else SPEED) * delta
	if air:
		queue_redraw()
	life -= delta
	if life <= 0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body is StaticBody2D:
		queue_free()
	elif body.has_method("take_hit") and body.team != team and body.alive and not body.in_air():
		if air:
			if body.shield_t <= 0:
				body.lock_t = LOCK_TIME
		else:
			body.take_hit(DAMAGE, shooter)
		queue_free()


func _draw() -> void:
	if air:
		draw_air(self, Vector2.ZERO, life)
		return
	draw_circle(Vector2.ZERO, 3.5, Color(1, 0.95, 0.5) if team == 0 else Color(1, 0.7, 0.3))


## The swirling air ball (also used to draw it on friends' screens).
static func draw_air(ci: CanvasItem, c: Vector2, spin: float) -> void:
	ci.draw_circle(c, 13, Color(0.75, 0.95, 1.0, 0.3))
	for i in 3:
		var a := spin * 9.0 + i * TAU / 3
		ci.draw_arc(c, 10 - i * 2, a, a + 2.2, 10, Color(0.85, 1.0, 1.0, 0.9), 2.5)
