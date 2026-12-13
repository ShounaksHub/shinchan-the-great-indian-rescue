extends RigidBody2D
const Layers := preload("res://scripts/interaction/collision_layers.gd")
## Native ground-plane prop. Visual height never moves the collision footprint.
signal impacted(speed: float)
signal broken
@export var durability := 3
@export var breakable := false
var carrier: Node2D
var height := 0.0
var vertical_speed := 0.0
var flight := false
var destroyed := false
var prior_speed := 0.0
var push_cooldown := 0.0
var was_carried := false
const MAX_SPEED := 600.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	gravity_scale = 0.0
	lock_rotation = true
	collision_layer = Layers.PROPS
	collision_mask = Layers.SOLID | Layers.PLAYER
	linear_damp = 3.0
	can_sleep = true
	continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE
	contact_monitor = true
	max_contacts_reported = 8
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.8
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(40, 40)
	shape.shape = rectangle
	add_child(shape)
	body_entered.connect(_on_contact)

func push(direction: Vector2, impulse := 240.0) -> void:
	if destroyed or is_instance_valid(carrier) or get_tree().paused or push_cooldown > 0:
		return
	push_cooldown = 0.15
	sleeping = false
	apply_central_impulse(direction.normalized() * clampf(impulse, 0, 600))

func pick_up(actor: Node2D) -> bool:
	if not is_instance_valid(actor):
		return false
	if destroyed or flight or is_instance_valid(carrier) or get_tree().paused:
		return false
	if global_position.distance_to(actor.global_position) > 100:
		return false
	var ray := PhysicsRayQueryParameters2D.create(actor.global_position, global_position, 1)
	if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
		return false
	carrier = actor
	was_carried = true
	freeze = true
	linear_velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	height = 40
	queue_redraw()
	return true

func throw_from_carrier(direction: Vector2) -> bool:
	if not is_instance_valid(carrier) or get_tree().paused or direction.is_zero_approx():
		return false
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = get_child(0).shape
	query.transform = Transform2D(0, carrier.global_position)
	query.collision_mask = 1 | 256
	query.exclude = [get_rid()]
	if not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
		return false
	global_position = carrier.global_position
	carrier = null
	was_carried = false
	freeze = false
	collision_layer = 256
	collision_mask = 1 | 256
	linear_damp = 0.0
	linear_velocity = direction.normalized() * 480
	vertical_speed = 180
	flight = true
	sleeping = false
	return true

func _physics_process(delta: float) -> void:
	var old_height := height
	push_cooldown = maxf(0, push_cooldown - delta)
	if was_carried and not is_instance_valid(carrier):
		was_carried = false
		freeze = false
		height = 0
		collision_layer = 256
		collision_mask = 1 | 2 | 256
	if is_instance_valid(carrier):
		global_position = carrier.global_position
	elif flight:
		vertical_speed -= 720 * delta
		height = maxf(0, height + vertical_speed * delta)
		if height <= 0:
			flight = false
			linear_damp = 3.0
			collision_mask = 1 | 2 | 256
	prior_speed = linear_velocity.length()
	if old_height != height:
		queue_redraw()

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if state.linear_velocity.length_squared() > MAX_SPEED * MAX_SPEED:
		state.linear_velocity = state.linear_velocity.limit_length(MAX_SPEED)

func _on_contact(_body: Node) -> void:
	var impact_speed := prior_speed
	if _body is RigidBody2D:
		impact_speed = maxf(impact_speed, _body.linear_velocity.length())
		if _body.has_method("throw_from_carrier"):
			impact_speed = maxf(impact_speed, _body.prior_speed)
	impacted.emit(impact_speed)
	if breakable and impact_speed > 160 and not destroyed:
		durability -= 1
		if durability <= 0:
			destroyed = true
			broken.emit()
			set_deferred("collision_layer", 0)
			set_deferred("collision_mask", 0)
			set_deferred("freeze", true)
			hide()

func _draw() -> void:
	# Engineering fixture only; production artwork is supplied externally.
	draw_circle(Vector2.ZERO, 20, Color(0, 0, 0, 0.25))
	draw_rect(Rect2(Vector2(-20, -20 - height), Vector2(40, 40)), Color("b69162"))
	draw_string(ThemeDB.fallback_font, Vector2(-18, -25 - height), "TEST", HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
