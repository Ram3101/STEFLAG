extends CharacterBody2D

func _draw():
	draw_circle(Vector2.ZERO, 16, Color.BLUE)

func _physics_process(delta):
	var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * 200
	move_and_slide()
