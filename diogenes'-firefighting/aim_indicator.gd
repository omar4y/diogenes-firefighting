extends Node2D

@export var radius = 100.0
@export var dot_radius = 6.0
@onready var player = get_parent()

func _process(_delta):
	queue_redraw()

func _draw():
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	
	draw_circle(Vector2.ZERO, radius, Color(1, 1, 1, 0.08))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color(1, 1, 1, 0.35), 2.0)
	
	var offset = get_local_mouse_position()
	var clamped_offset = offset.limit_length(radius - dot_radius)

	var fuel_ratio = player.fuel / player.max_fuel
	var dot_color = Color.from_hsv(fuel_ratio / 3.0, 0.85, 1.0)
	draw_circle(clamped_offset, dot_radius, dot_color)
