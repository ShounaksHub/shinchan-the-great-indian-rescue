extends SceneTree
var failures := 0
var checks := 0
var rendered := false
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	rendered = "--render" in OS.get_cmdline_user_args()
	if rendered and DisplayServer.get_name() == "headless":
		quit(1)
		return
	var route = load("res://scenes/world/kolkata_engineering_route.tscn").instantiate()
	root.add_child(route)
	await physics_frame
	route.player.input_enabled = false
	check(route.pushable.mass > route.parcel.mass, "different masses")
	check(route.parcel.continuous_cd == RigidBody2D.CCD_MODE_CAST_SHAPE, "shape CCD enabled")
	route.player.position = route.parcel.position + Vector2(-65, 0)
	route.player.stop()
	await physics_frame
	route.interact()
	check(route.held_item and route.parcel.freeze, "carry acquires parcel")
	check(not route.parcel.pick_up(route.player), "duplicate pickup rejected")
	if rendered:
		await capture("carrying")
	paused = true
	route.interact()
	check(route.held_item, "pause blocks throw")
	var before: Vector2 = route.player.position
	await create_timer(0.1).timeout
	check(route.player.position == before, "pause holds player")
	paused = false
	route.player.facing = &"e"
	route.interact()
	check(not route.held_item and route.parcel.flight, "throw starts flight")
	if rendered:
		await create_timer(0.2).timeout
		await capture("throwing")
	for tick in 90:
		await physics_frame
	check(not route.parcel.flight and is_zero_approx(route.parcel.height), "throw lands")
	check(route.parcel.position.x < 1330, "thrown parcel cannot tunnel through gate")
	route.player.position = Vector2(1500, 550)
	await physics_frame
	await physics_frame
	check(route.player.surface_speed_multiplier == 0.55, "mud modifier")
	route.player.position = Vector2(1850, 550)
	await physics_frame
	await physics_frame
	check(route.player.surface_speed_multiplier == 0.7, "water modifier")
	route.player.position = Vector2(2000, 650)
	await physics_frame
	await physics_frame
	check(route.player.surface_speed_multiplier == 1.0, "surface exit restores movement")
	# The earlier thrown parcel rests against the gate; clear it for the actor-only case.
	route.parcel.freeze = true
	route.parcel.collision_layer = 0
	route.parcel.collision_mask = 0
	route.parcel.position = Vector2(500, 500)
	await physics_frame
	await physics_frame
	route.player.position = Vector2(790, 690)
	route.interact()
	check(route.gate_open, "gate opens")
	var blocker := CharacterBody2D.new()
	blocker.collision_layer = 4
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 16
	blocker.add_child(shape)
	blocker.position = route.gate_body.position
	root.add_child(blocker)
	await physics_frame
	await physics_frame
	route.interact()
	check(route.gate_open, "gate refuses to close over actor")
	blocker.queue_free()
	await process_frame
	await process_frame
	await physics_frame
	await physics_frame
	route.interact()
	check(not route.gate_open, "gate closes after obstruction clears")
	var fragile = route.get_node("BreakableEngineeringProp")
	# Courtyard divider at x=1740 begins below y=820; drive into it from the lane.
	fragile.linear_damp = 0.0
	fragile.push(Vector2(1, 1), 600)
	for tick in 240:
		await physics_frame
	check(fragile.destroyed and fragile.collision_layer == 0, "impact breaks prop and removes blocking collision")
	check(route.pushable.sleeping, "idle pushable sleeps")
	if rendered:
		root.size = Vector2i(1280, 720)
		await capture("route-720p")
		root.size = Vector2i(1920, 1080)
		await capture("route-1080p")
	route.queue_free()
	await process_frame
	print("PHYSICS PROPS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func capture(label: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("res://evidence/p05-%s.png" % label)
	check(error == OK, "rendered capture %s" % label)
