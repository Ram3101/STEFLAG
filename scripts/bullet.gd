extends Area2D
## A bullet. Flies straight, hurts the other team, stops at walls.

const SPEED := 650.0
const DAMAGE := 25

var team := 0
var shooter = null   # who fired it (for the kill board)
var dir := Vector2.RIGHT
var life := 1.2


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 | 2   # units and walls
	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 3
	cs.shape = shape
	add_child(cs)
	body_entered.connect(_on_body_entered)
	z_index = 4
	add_to_group("bullets")


func _physics_process(delta: float) -> void:
	position += dir * SPEED * delta
	life -= delta
	if life <= 0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body is StaticBody2D:
		queue_free()
	elif body.has_method("take_hit") and body.team != team and body.alive:
		body.take_hit(DAMAGE, shooter)
		queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.5, Color(1, 0.95, 0.5) if team == 0 else Color(1, 0.7, 0.3))
