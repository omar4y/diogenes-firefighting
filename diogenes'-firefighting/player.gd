extends RigidBody2D

var previous_velocity = Vector2.ZERO
var strength = 1500.0
var aim_radius = 100.0
var fuel = 100.0
var max_fuel = 100.0
var fuel_drain = 25.0
var refill_rate = 35.0
var refill_delay = 2.0
var refill_timer = 0.0
var max_speed = 650.0
var max_fall_speed = 1400.0

var health = 100.0
var max_health = 100.0
var safe_speed = 450.0
var lethal_speed = 1200.0
var collision_cooldown = 0.0
var collision_cooldown_time = 0.2
var is_dead = false
var has_won = false

@onready var win_screen = $"../CanvasLayer/WinScreen"
@onready var fuel_bar = $"../CanvasLayer/FuelBar"
@onready var extinguisher_pivot = $ExtinguisherPivot
@onready var extinguisher_collision = $ExtinguisherCollision
@onready var spray = $ExtinguisherPivot/Spray
@onready var health_bar = $"../CanvasLayer/HealthBar"
@onready var death_screen = $"../CanvasLayer/DeathScreen"
@onready var damage_low = $DamageLow
@onready var damage_medium = $DamageMedium
@onready var death_sound = $DeathSound
@onready var win_sound = $WinSound
@onready var spray_sound = $SpraySound

func _physics_process(delta):
	if is_dead or has_won:
		fuel_bar.value = fuel
		return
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
	if spray.emitting:
		if not spray_sound.playing:
			spray_sound.play()
	else:
		spray_sound.stop()
	health_bar.value = health
	if collision_cooldown > 0:
		collision_cooldown -= delta
	check_impact_damage()
	previous_velocity = linear_velocity
	
func _ready():
	contact_monitor = true
	max_contacts_reported = 8
	
func die():
	if is_dead:
		return
	spray_sound.stop()

	is_dead = true
	health = 0.0
	health_bar.value = health

	damage_low.stop()
	damage_medium.stop()
	death_sound.play()

	spray.emitting = false
	death_screen.visible = true

	linear_velocity = Vector2.ZERO
	freeze = true
	
func check_impact_damage():
	if is_dead:
		return
	
	if collision_cooldown > 0:
		return
	
	if get_contact_count() <= 0:
		return
	
	var speed = (previous_velocity - linear_velocity).length()
	
	if speed < safe_speed:
		return
	
	if speed >= lethal_speed:
		die()
		return
	
	var damage_ratio = clampf((speed - safe_speed) / (lethal_speed - safe_speed), 0.0, 1.0)
	var damage = pow(damage_ratio, 2.0) * 100.0
	
	health = maxf(0.0, health - damage)
	collision_cooldown = collision_cooldown_time
	
	if health <= 0:
		die()
	elif damage >= 25.0:
		damage_low.stop()
		damage_medium.play()
	elif damage >= 1.0:
		damage_medium.stop()
		damage_low.play()


func _on_restart_button_pressed():
	get_tree().reload_current_scene()

func _integrate_forces(state):
	state.linear_velocity.x = clampf(state.linear_velocity.x, -max_speed, max_speed)
	state.linear_velocity.y = clampf(state.linear_velocity.y, -max_speed, max_fall_speed)
	
func _input(event):
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_R:
			get_tree().reload_current_scene()

func win():
	if has_won or is_dead:
		return
	spray_sound.stop()
	has_won = true
	win_screen.visible = true
	spray.emitting = false
	linear_velocity = Vector2.ZERO
	freeze = true
	win_sound.play()
