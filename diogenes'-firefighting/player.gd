extends RigidBody2D


var strength = 1500.0
var aim_radius = 100.0
var fuel = 100.0
var max_fuel = 100.0
var fuel_drain = 25.0
var refill_rate = 35.0
var refill_delay = 2.0
var refill_timer = 0.0
var max_speed = 650.0

@onready var fuel_bar = $"../CanvasLayer/FuelBar"
@onready var extinguisher_pivot = $ExtinguisherPivot
@onready var extinguisher_collision = $ExtinguisherCollision
@onready var spray = $ExtinguisherPivot/Spray

func _physics_process(delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		refill_timer = 0.0
		if fuel > 0:
			fuel = maxf(0.0, fuel - fuel_drain * delta)
			var direction = get_global_mouse_position() - global_position
			direction = direction.limit_length(aim_radius) / aim_radius
			var power = direction.length()
			spray.spread = lerpf(50.0, 6.0, power)
			spray.initial_velocity_min = lerpf(80.0, 350.0, power)
			spray.initial_velocity_max = lerpf(120.0, 500.0, power)
			apply_central_force(direction * -strength)
	else:
		refill_timer += delta
		if refill_timer >= refill_delay:
			fuel = minf(max_fuel, fuel + refill_rate * delta)
	fuel_bar.value = fuel
	extinguisher_pivot.look_at(get_global_mouse_position())
	extinguisher_collision.rotation = extinguisher_pivot.rotation
	extinguisher_collision.position = Vector2(35, 0).rotated(extinguisher_pivot.rotation)
	spray.emitting = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and fuel > 0
