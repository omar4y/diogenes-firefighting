extends RigidBody2D


var strength = 1800.0

func _physics_process(delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var direction = get_global_mouse_position() - global_position
		global_position
		direction.normalized()
		apply_central_force(direction * -15)
