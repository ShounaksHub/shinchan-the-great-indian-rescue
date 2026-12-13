extends CharacterBody2D
## Engineering companion controller; presentation is replaceable and owns no AI truth.
signal clue_detected(clue_id: StringName)
signal recovery_started
signal presentation_changed(state: StringName, direction: Vector2)
var leader: Node2D
var mode: StringName = &"follow"
var agent := NavigationAgent2D.new()
var clues: Array[Node2D] = []
var discovered: Dictionary = {}
var decision_clock := 0.0
var stuck_clock := 0.0
var recovery_clock := 0.0
var command_clock := 0.0
var path_requests := 0
var recoveries := 0
var best_gap := INF
var tracked_goal := Vector2.INF
var follow_distance := 85.0
var max_speed := 290.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	collision_layer = 4
	collision_mask = 1 | 256
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12
	collider.shape = shape
	add_child(collider)
	agent.path_desired_distance = 15
	agent.target_desired_distance = 12
	agent.radius = 12
	add_child(agent)
	add_to_group("engineering_companions")

func command_wait() -> bool:
	if get_tree().paused or command_clock > 0:
		return false
	mode = &"wait"
	velocity = Vector2.ZERO
	command_clock = 0.2
	return true

func command_return() -> bool:
	if get_tree().paused or command_clock > 0:
		return false
	mode = &"return"
	decision_clock = 0
	command_clock = 0.2
	return true

func _physics_process(delta: float) -> void:
	command_clock = maxf(0, command_clock - delta)
	if not is_instance_valid(leader):
		velocity = Vector2.ZERO
		return
	decision_clock -= delta
	if decision_clock <= 0:
		decision_clock = 0.25
		_scan_clues()
		if mode != &"wait" and NavigationServer2D.map_get_iteration_id(agent.get_navigation_map()) > 0:
			var goal := leader.global_position
			if mode == &"recovery":
				var side := global_position.direction_to(goal).orthogonal()
				goal = global_position + side * (96 if recoveries % 2 else -96)
			agent.target_position = NavigationServer2D.map_get_closest_point(agent.get_navigation_map(), goal)
			path_requests += 1
	var desired := Vector2.ZERO
	var gap := global_position.distance_to(leader.global_position)
	if mode != &"wait" and NavigationServer2D.map_get_iteration_id(agent.get_navigation_map()) > 0:
		var next := agent.get_next_path_position()
		var direct := _clear_to(leader.global_position)
		if gap > follow_distance or not direct:
			var speed := minf(max_speed, maxf(0, gap - follow_distance + 10) * 3) if direct else max_speed
			desired = global_position.direction_to(next) * speed
		elif mode == &"return":
			mode = &"follow"
		if gap < 45:
			desired += leader.global_position.direction_to(global_position) * (45 - gap) * 5
		for other in get_tree().get_nodes_in_group("engineering_companions"):
			if other == self:
				continue
			var offset: Vector2 = global_position - other.global_position
			if offset.length() < 40:
				desired += (offset.normalized() if offset.length() > 0.01 else Vector2.RIGHT) * 80
		desired = _avoid(desired.limit_length(max_speed), delta)
	velocity = velocity.move_toward(desired, 1000 * delta)
	move_and_slide()
	# Sideways oscillation against a barrier is movement but makes no progress.
	if mode in [&"wait", &"recovery"] or gap <= follow_distance or tracked_goal.distance_to(leader.global_position) > 64 or gap < best_gap - 6:
		tracked_goal = leader.global_position
		best_gap = gap
		stuck_clock = 0
	else:
		stuck_clock += delta
	if stuck_clock > 1.5:
		mode = &"recovery"
		recoveries += 1
		recovery_started.emit()
		stuck_clock = 0
		recovery_clock = 0.75
		decision_clock = 0
	if mode == &"recovery":
		recovery_clock -= delta
		if recovery_clock <= 0:
			mode = &"return"
	presentation_changed.emit(mode, velocity.normalized())

func _clear_to(point: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters2D.create(global_position, point, 1 | 256)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func _avoid(desired: Vector2, delta: float) -> Vector2:
	if desired.is_zero_approx():
		return desired
	var lookahead := maxf(30, desired.length() * delta * 3)
	for angle in [0.0, 0.6, -0.6, 1.2, -1.2, 1.8, -1.8]:
		var direction := desired.normalized().rotated(angle)
		if not test_move(global_transform, direction * lookahead):
			return direction * desired.length()
	return Vector2.ZERO

func _scan_clues() -> void:
	for clue in clues:
		if not is_instance_valid(clue):
			continue
		var id: StringName = clue.get_meta("clue_id", clue.name)
		if not discovered.has(id) and global_position.distance_to(clue.global_position) <= 130 and _clear_to(clue.global_position):
			discovered[id] = true
			clue_detected.emit(id)

func _draw() -> void:
	draw_arc(Vector2.ZERO, 12, 0, TAU, 24, Color("73d4bd"), 2)
	draw_string(ThemeDB.fallback_font, Vector2(-50, -22), "COMPANION TEST", HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
