extends Node2D
const Attack := preload("res://scripts/combat/attack_definition.gd")
signal health_changed(value: int)
signal phase_changed(phase: StringName)
signal impact(target: Node2D)
var body: CharacterBody2D
var team := 0
var max_health := 5
var health := 5
var definition: Resource = Attack.new()
var phase: StringName = &"idle"
var direction := Vector2.DOWN
var elapsed := 0
var cooldown := 0
var dodge_cooldown := 0
var dodge_ticks := 0
var stun_ticks := 0
var freeze_ticks := 0
var assist_cooldown := 0
var knockback := Vector2.ZERO
var hit_targets := {}
var hurtbox := Area2D.new()
var hitbox := Area2D.new()
var hit_shape := CircleShape2D.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	process_physics_priority = -10
	body = get_parent()
	add_to_group("combatants")
	hurtbox.collision_layer = 512
	hurtbox.collision_mask = 0
	hurtbox.set_meta("receiver", self)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 17
	shape.shape = circle
	hurtbox.add_child(shape)
	add_child(hurtbox)
	hitbox.collision_layer = 0
	hitbox.collision_mask = 0
	hitbox.monitoring = false
	var attack_collider := CollisionShape2D.new()
	attack_collider.shape = hit_shape
	hitbox.add_child(attack_collider)
	add_child(hitbox)

func request_attack(facing: Vector2) -> bool:
	if get_tree().paused or phase != &"idle" or health <= 0 or cooldown > 0 or stun_ticks > 0 or dodge_ticks > 0 or freeze_ticks > 0 or not definition.valid():
		return false
	direction = facing.normalized() if not facing.is_zero_approx() else direction
	phase = &"anticipation"
	elapsed = 0
	cooldown = definition.cooldown_ticks
	hit_targets.clear()
	phase_changed.emit(phase)
	return true

func reset_combat() -> void:
	health = max_health
	phase = &"idle"
	elapsed = 0
	cooldown = 0
	dodge_cooldown = 0
	dodge_ticks = 0
	stun_ticks = 0
	freeze_ticks = 0
	assist_cooldown = 0
	knockback = Vector2.ZERO
	hit_targets.clear()
	health_changed.emit(health)

func request_dodge(facing: Vector2) -> bool:
	if get_tree().paused or health <= 0 or phase != &"idle" or dodge_cooldown > 0 or stun_ticks > 0 or freeze_ticks > 0:
		return false
	direction = facing.normalized() if not facing.is_zero_approx() else direction
	dodge_ticks = 16
	dodge_cooldown = 60
	return true

func owns_movement() -> bool:
	return health <= 0 or freeze_ticks > 0 or stun_ticks > 0 or dodge_ticks > 0 or phase != &"idle"

func movement_velocity() -> Vector2:
	if health <= 0 or freeze_ticks > 0: return Vector2.ZERO
	if dodge_ticks > 0: return direction * 400
	return knockback

func receive_hit(attack: Resource, from: Vector2) -> bool:
	if attack == null or not attack.has_method("valid") or not attack.valid():
		return false
	if get_tree().paused or health <= 0 or dodge_ticks > 6:
		return false
	health = clampi(health - attack.damage, 0, max_health)
	phase = &"idle"
	dodge_ticks = 0
	stun_ticks = maxi(stun_ticks, attack.hitstun_ticks)
	freeze_ticks = maxi(freeze_ticks, attack.hitstop_ticks)
	knockback = from.normalized() * clampf(attack.knockback, 0, 600)
	health_changed.emit(health)
	return true

func companion_assist(companion: Node2D) -> int:
	if get_tree().paused or health <= 0 or assist_cooldown > 0 or not is_instance_valid(companion):
		return 0
	assist_cooldown = 180
	var affected := 0
	for target in get_tree().get_nodes_in_group("combatants"):
		if target.team == team or target.health <= 0 or companion.global_position.distance_to(target.global_position) > 160:
			continue
		var ray := PhysicsRayQueryParameters2D.create(companion.global_position, target.global_position, 1)
		if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty(): continue
		target.stun_ticks = maxi(target.stun_ticks, 45)
		target.phase = &"idle"
		affected += 1
	return affected

func _physics_process(delta: float) -> void:
	queue_redraw()
	if freeze_ticks > 0:
		freeze_ticks -= 1
		return
	cooldown = maxi(0, cooldown - 1)
	dodge_cooldown = maxi(0, dodge_cooldown - 1)
	assist_cooldown = maxi(0, assist_cooldown - 1)
	dodge_ticks = maxi(0, dodge_ticks - 1)
	stun_ticks = maxi(0, stun_ticks - 1)
	knockback = knockback.move_toward(Vector2.ZERO, 900 * delta)
	if health <= 0 or phase == &"idle": return
	elapsed += 1
	var next_phase: StringName = &"anticipation"
	if elapsed >= definition.startup_ticks + definition.active_ticks + definition.recovery_ticks:
		next_phase = &"idle"
	elif elapsed >= definition.startup_ticks + definition.active_ticks:
		next_phase = &"recovery"
	elif elapsed >= definition.startup_ticks:
		next_phase = &"active"
	if next_phase != phase:
		phase = next_phase
		phase_changed.emit(phase)
	if phase == &"active": _hit_query()

func _hit_query() -> void:
	hit_shape.radius = definition.radius
	hitbox.position = direction * definition.reach
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = hit_shape
	query.transform = hitbox.global_transform
	query.collide_with_bodies = false
	query.collide_with_areas = true
	query.collision_mask = 512
	for result in get_world_2d().direct_space_state.intersect_shape(query, 32):
		var target = result.collider.get_meta("receiver", null)
		if target == null or target.team == team or hit_targets.has(target.get_instance_id()): continue
		var ray := PhysicsRayQueryParameters2D.create(global_position, target.global_position, 1)
		if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty(): continue
		hit_targets[target.get_instance_id()] = true
		if target.receive_hit(definition, direction):
			freeze_ticks = maxi(freeze_ticks, definition.hitstop_ticks)
			impact.emit(target)

func _draw() -> void:
	# Development telegraph only. Replace presentation after art approval.
	if phase in [&"anticipation", &"active"]:
		draw_arc(direction * definition.reach, definition.radius, 0, TAU, 24, Color.YELLOW if phase == &"anticipation" else Color.ORANGE, 3)
	draw_string(ThemeDB.fallback_font, Vector2(-22, -30), "%d HP" % health, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
