extends SceneTree
const Prop := preload("res://scripts/interaction/physics_prop.gd")
const Route := preload("res://scenes/world/kolkata_engineering_route.tscn")
var failures := 0
var checks := 0
var samples: Array[float] = []
var physics_ms: Array[float] = []
var last_usec := 0
var rendered := false

func _initialize() -> void:
	create_timer(120, true).timeout.connect(func(): push_error("Physics stress watchdog expired"); quit(1))
	call_deferred("run")

func _process(_delta: float) -> bool:
	var now := Time.get_ticks_usec()
	if last_usec > 0:
		samples.append((now - last_usec) / 1000.0)
	last_usec = now
	physics_ms.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000)
	return false

func check(ok: bool, message: String) -> void:
	checks += 1
	print("PASS: " if ok else "FAIL: ", message)
	if not ok:
		failures += 1

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func prop(parent: Node, point: Vector2, weight := 1.0) -> RigidBody2D:
	var item := Prop.new()
	item.position = point
	item.mass = weight
	parent.add_child(item)
	return item

func wall(parent: Node, point: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = point
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)

func run() -> void:
	rendered = "--render" in OS.get_cmdline_user_args()
	if rendered and DisplayServer.get_name() == "headless":
		quit(1)
		return
	var world := Node2D.new()
	root.add_child(world)
	wall(world, Vector2(650, 350), Vector2(2, 600))
	var light := prop(world, Vector2(100, 100))
	var heavy := prop(world, Vector2(100, 220), 3)
	await ticks(3)
	check(light.collision_layer == 256 and light.collision_mask == 259, "ground prop collision matrix: world/player/props")
	check(not light.pick_up(null), "invalid carrier rejected")
	light.push(Vector2.RIGHT)
	heavy.push(Vector2.RIGHT)
	await ticks(20)
	check(light.position.x > heavy.position.x + 15, "equal impulses produce mass-dependent motion")
	for i in 50:
		light.push(Vector2.RIGHT, 600)
	await ticks(2)
	check(light.linear_velocity.length() <= 600.1, "repeated same-tick interaction bounded")
	var crowd: Array[RigidBody2D] = []
	for i in 32:
		var item := prop(world, Vector2(160 + (i % 8) * 48, 310 + (i / 8) * 48))
		crowd.append(item)
	await ticks(3)
	for item in crowd:
		item.linear_damp = 0
		item.push(Vector2.RIGHT, 600)
	await ticks(90)
	var contained := true
	for item in crowd:
		contained = contained and item.position.x < 633 and item.position.is_finite() and item.linear_velocity.length() <= 600.1
	check(contained, "32 simultaneous bodies stay finite and cannot tunnel through 2-unit wall")
	var actor := Node2D.new()
	actor.position = Vector2(100, 700)
	world.add_child(actor)
	var blocked := prop(world, Vector2(680, 500))
	actor.position = Vector2(620, 500)
	await ticks(3)
	check(not blocked.pick_up(actor), "pickup cannot cross wall")
	actor.position = Vector2(680, 500)
	check(blocked.pick_up(actor), "pickup on same wall side")
	actor.position = Vector2(645, 500)
	check(not blocked.throw_from_carrier(Vector2.LEFT), "throw refuses overlapping launch footprint")
	blocked.queue_free()
	actor.position = Vector2(100, 700)
	await process_frame
	var rules = load("res://scripts/interaction/interaction_rules.gd")
	var candidates: Array[Dictionary] = [{"id": "first", "enabled": true, "position": Vector2.ZERO, "radius": 10}, {"id": "second", "enabled": true, "position": Vector2.ZERO, "radius": 10}]
	check(rules.choose(Vector2.ZERO, candidates) == "first", "simultaneous interactions use stable priority")
	for cycle in 12:
		var item := prop(world, actor.position + Vector2(50, 0))
		await ticks(2)
		check(item.pick_up(actor), "repeat carry %d" % cycle)
		check(not item.pick_up(actor), "duplicate carry rejected %d" % cycle)
		check(item.throw_from_carrier(Vector2.RIGHT), "repeat throw %d" % cycle)
		await ticks(65)
		check(not item.flight and item.height == 0, "repeat landing %d" % cycle)
		item.queue_free()
		await process_frame
	var held := prop(world, actor.position + Vector2(50, 0))
	await ticks(3)
	check(held.pick_up(actor), "owner-removal fixture pickup")
	actor.queue_free()
	await process_frame
	await ticks(3)
	check(not held.freeze and held.height == 0 and held.collision_layer == 256, "removed carrier restores physical prop")
	var runner := prop(world, Vector2(100, 900))
	await ticks(3)
	runner.push(Vector2.RIGHT)
	await ticks(5)
	var position_before: Vector2 = runner.position
	paused = true
	runner.push(Vector2.RIGHT, 600)
	await create_timer(0.25, true).timeout
	check(runner.position == position_before, "pause freezes moving props and ignores impulses")
	paused = false
	await ticks(5)
	check(runner.position.x > position_before.x, "resume restores momentum")
	var distances: Array[float] = []
	for fps in [30, 60, 120]:
		Engine.max_fps = fps
		var item := prop(world, Vector2(100, 1100))
		await ticks(3)
		item.push(Vector2.RIGHT)
		await ticks(60)
		distances.append(item.position.x - 100)
		item.queue_free()
		await process_frame
	check(distances.max() - distances.min() < 5, "physics travel consistent at 30/60/120 render caps: %s" % [distances])
	Engine.max_fps = 60
	world.queue_free()
	await process_frame
	await process_frame
	var memory: Array[int] = []
	var node_counts: Array[int] = []
	for cycle in 16:
		var route = Route.instantiate()
		root.add_child(route)
		await ticks(4)
		route.player.input_enabled = false
		route.player.position = Vector2(2180, 920)
		route.player.velocity = Vector2(200, 0)
		route.interact()
		check(route.in_room and route.player.velocity == Vector2.ZERO, "interior transition clears momentum %d" % cycle)
		route.interact()
		check(not route.in_room, "exterior return %d" % cycle)
		if rendered and cycle in [0, 1]:
			root.size = Vector2i(1280, 720) if cycle == 0 else Vector2i(1920, 1080)
			await process_frame
			RenderingServer.force_draw()
			check(root.get_texture().get_image().save_png("res://evidence/p05-stress-%d.png" % cycle) == OK, "render capture")
		route.queue_free()
		await process_frame
		await process_frame
		memory.append(OS.get_static_memory_usage())
		node_counts.append(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	check(node_counts[-1] == node_counts[2], "scene reloads release nodes: %s" % [node_counts])
	check(memory[-1] - memory[2] < 2 * 1024 * 1024, "post-warmup allocator growth below 2 MiB: %s" % [memory])
	samples.sort()
	physics_ms.sort()
	var report := {"checks": checks, "failures": failures, "rendered": rendered, "frame_ms_p50": percentile(samples, 0.5), "frame_ms_p95": percentile(samples, 0.95), "frame_ms_p99": percentile(samples, 0.99), "physics_ms_p95": percentile(physics_ms, 0.95), "static_memory_bytes": memory, "node_counts": node_counts, "travel": distances, "note": "Mixed 30/60/120 cap stress harness, not a production 60 FPS benchmark"}
	var file := FileAccess.open("res://evidence/p05-stress-report.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	print(JSON.stringify(report))
	quit(1 if failures else 0)

func percentile(values: Array[float], fraction: float) -> float:
	return values[mini(values.size() - 1, int(values.size() * fraction))] if not values.is_empty() else 0
