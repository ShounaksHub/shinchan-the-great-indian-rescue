extends SceneTree
const Route := preload("res://scenes/world/kolkata_engineering_route.tscn")
var failures := 0
var checks := 0
var rendered := false
func _initialize() -> void:
	create_timer(55, true).timeout.connect(func(): push_error("Companion test timeout"); quit(1))
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	checks += 1
	print("PASS: " if ok else "FAIL: ", label)
	if not ok:
		failures += 1
func ticks(count: int) -> void:
	for i in count:
		await physics_frame
func run() -> void:
	rendered = "--render" in OS.get_cmdline_user_args()
	if rendered and DisplayServer.get_name() == "headless":
		quit(1)
		return
	var route = Route.instantiate()
	root.add_child(route)
	await ticks(5)
	route.player.input_enabled = false
	var dog = route.companion
	check(dog.agent is NavigationAgent2D, "native NavigationAgent2D owns pathfinding")
	route.player.position = Vector2(1050, 630)
	await ticks(260)
	check(dog.global_position.distance_to(route.player.position) < 120, "follows leader along lane")
	check(dog.global_position.distance_to(route.player.position) > 35, "comfortable separation")
	check(dog.path_requests < 24, "path requests throttled to four per second")
	check(dog.command_wait(), "wait accepted")
	var wait_position: Vector2 = dog.position
	route.player.position = Vector2(1650, 630)
	await ticks(60)
	check(dog.position.distance_to(wait_position) < 1, "wait holds position")
	check(dog.command_return(), "return accepted")
	check(not dog.command_wait(), "command spam cooldown")
	await ticks(300)
	check(dog.position.distance_to(route.player.position) < 125, "returns around closed collision gate")
	check(dog.position.x > 1400, "obstacle route actually crossed gate region")
	var stopped: Vector2 = dog.position
	paused = true
	check(not dog.command_wait(), "commands rejected while paused")
	await create_timer(0.2, true).timeout
	check(dog.position == stopped, "companion pauses")
	paused = false
	var clue := Node2D.new()
	clue.position = dog.position + Vector2(0, 40)
	clue.set_meta("clue_id", &"test_scent")
	route.add_child(clue)
	dog.clues.append(clue)
	await ticks(30)
	check(dog.discovered.has(&"test_scent"), "nearby visible clue detected")
	var count: int = dog.discovered.size()
	await ticks(30)
	check(dog.discovered.size() == count, "clue detection idempotent")
	route.player.position = Vector2(2180, 920)
	route.interact()
	check(route.in_room, "shop entry while following")
	await ticks(360)
	check(dog.position.distance_to(route.player.position) < 130, "companion reaches courtyard interior")
	if rendered:
		await process_frame
		RenderingServer.force_draw()
		check(root.get_texture().get_image().save_png("res://evidence/p04-companion-route.png") == OK, "rendered companion route capture")
	# Unreachable destination must trigger bounded recovery without teleporting through a wall.
	route.player.position = Vector2(500, 200)
	var largest_step := 0.0
	for tick in 600:
		var previous: Vector2 = dog.position
		await physics_frame
		largest_step = maxf(largest_step, dog.position.distance_to(previous))
	check(largest_step < 10, "recovery never teleports")
	check(dog.recoveries > 0, "unreachable target triggers recovery")
	check(dog.position.is_finite(), "recovery stays finite")
	check(dog.path_requests < 125, "recovery navigation requests remain bounded")
	route.player.position = Vector2(855, 565)
	await ticks(480)
	check(dog.position.distance_to(route.player.position) < 125, "rejoins after reachable reversal")
	var requests: int = dog.path_requests
	check(requests < 157, "recovery navigation requests remain bounded including eight seconds of reversal")
	route.player.position = Vector2(2080, 1190)
	route.interact()
	route.player.position = Vector2(790, 690)
	route.interact()
	await ticks(8)
	var path: PackedVector2Array = await route.get_route_path(Vector2(1200, 680), Vector2(1510, 680))
	check(route.gate_open and path.size() == 2, "opened gate provides a direct route")
	route.queue_free()
	await process_frame
	print("COMPANION: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
