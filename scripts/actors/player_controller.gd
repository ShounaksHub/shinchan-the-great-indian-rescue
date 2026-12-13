extends CharacterBody2D
const Facing = preload("res://scripts/core/facing.gd")
signal presentation_changed(state: StringName, direction: StringName)

@export var walk_speed: float = 240.0
@export var run_speed: float = 360.0
@export var acceleration: float = 2400.0
@export var deceleration: float = 3200.0
var input_enabled: bool = true
var facing: StringName = &"s"
var animation_state: StringName = &"idle"
var surface_speed_multiplier := 1.0
var surface_acceleration_multiplier := 1.0
var combat: Node

func _physics_process(delta: float) -> void:
	if is_instance_valid(combat) and combat.owns_movement():
		velocity = combat.movement_velocity()
		move_and_slide()
		return
	var intent := Vector2.ZERO
	if input_enabled:
		intent = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	step_movement(intent, input_enabled and Input.is_action_pressed(&"sprint"), delta)

func step_movement(intent: Vector2, sprinting: bool, delta: float) -> void:
	intent = intent.limit_length(1.0)
	var speed := run_speed if sprinting else walk_speed
	var rate := deceleration if intent.is_zero_approx() else acceleration
	speed *= surface_speed_multiplier
	rate *= surface_acceleration_multiplier
	velocity = velocity.move_toward(intent * speed, rate * delta)
	move_and_slide()
	facing = Facing.resolve(intent, facing)
	var moving := get_real_velocity().length_squared() > 1.0
	animation_state = (&"run" if sprinting else &"walk") if moving else &"idle"
	presentation_changed.emit(animation_state, facing)

func stop() -> void:
	velocity = Vector2.ZERO
	animation_state = &"idle"
	presentation_changed.emit(animation_state, facing)
