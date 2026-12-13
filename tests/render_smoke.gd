extends SceneTree
## Automated rendered evidence, not a substitute for manual feel/art review.
const Preview = preload("res://scenes/tests/character_preview.tscn")
const EngineeringRoute = preload("res://scenes/world/kolkata_engineering_route.tscn")
const Bindings = preload("res://scripts/core/input_bindings.gd")

func _initialize() -> void:
	create_timer(20.0, true).timeout.connect(func(): quit(2))
	call_deferred("run")

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Rendered smoke requires a windowed display")
		quit(1)
		return
	var lab := Preview.instantiate()
	root.add_child(lab)
	await create_timer(1.0).timeout
	# Focus can be stolen during automation; explicitly resume the test fixture.
	var player := CharacterBody2D.new()
	player.set_script(load("res://scripts/actors/player_controller.gd"))
	player.position = Vector2(900, 700)
	var shape := CircleShape2D.new()
	shape.radius = 16
	var collider := CollisionShape2D.new()
	collider.shape = shape
	player.add_child(collider)
	var camera := Camera2D.new()
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	player.add_child(camera)
	lab.add_child(player)
	Bindings.install()
	var start: Vector2 = player.position
	Input.action_press(&"move_right")
	await create_timer(0.6).timeout
	Bindings.release_gameplay()
	await create_timer(0.2).timeout
	if player.position.x <= start.x + 50:
		printerr("FAIL: rendered input did not move player (check window focus)")
		quit(1)
		return
	var pad_axis := InputEventJoypadMotion.new()
	pad_axis.device = 0
	pad_axis.axis = JOY_AXIS_LEFT_X
	pad_axis.axis_value = 1.0
	var pad_start: Vector2 = player.position
	Input.parse_input_event(pad_axis)
	await create_timer(0.4).timeout
	pad_axis.axis_value = 0.0
	Input.parse_input_event(pad_axis)
	await create_timer(0.15).timeout
	if player.position.x <= pad_start.x + 50:
		printerr("FAIL: rendered synthetic gamepad input did not move player")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://evidence")
	var error := root.get_texture().get_image().save_png("res://evidence/lab-render.png")
	if error != OK:
		printerr("FAIL: screenshot save error ", error)
		quit(1)
		return
	paused = true
	await RenderingServer.frame_post_draw
	error = root.get_texture().get_image().save_png("res://evidence/lab-paused.png")
	if error != OK:
		quit(1)
		return
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	await process_frame
	await RenderingServer.frame_post_draw
	error = root.get_texture().get_image().save_png("res://evidence/kolkata-preview-720.png")
	if error != OK:
		quit(1)
		return
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	await process_frame
	await RenderingServer.frame_post_draw
	error = root.get_texture().get_image().save_png("res://evidence/kolkata-preview-1080.png")
	if error != OK:
		quit(1)
		return
	print("RENDER SMOKE: Kolkata background, keyboard and synthetic gamepad movement, pause, 720p/1080p; renderer=", RenderingServer.get_video_adapter_name())
	paused = false
	lab.queue_free()
	await process_frame
	await render_engineering_route()
	quit(0)

func render_engineering_route() -> void:
	var route := EngineeringRoute.instantiate()
	root.add_child(route)
	await create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://evidence/route-prototype-start.png") != OK:
		push_error("Could not save route start capture")
		quit(1)
		return
	# Sustain actual input-driven movement through the connected route, opening the
	# switch gate on the way; this is engineering geometry, not character artwork.
	Input.action_press(&"move_right")
	await create_timer(2.2).timeout
	Bindings.release_gameplay()
	await create_timer(0.2).timeout
	if route.player.position.distance_to(Vector2(790, 690)) > 105.0:
		printerr("FAIL: sustained route movement did not reach switch fixture: ", route.player.position)
		quit(1)
		return
	route.interact()
	await create_timer(0.2).timeout
	Input.action_press(&"move_right")
	await create_timer(5.4).timeout
	Bindings.release_gameplay()
	await create_timer(0.2).timeout
	if route.player.position.x < 1800.0:
		printerr("FAIL: sustained movement did not traverse the opened lane: ", route.player.position)
		quit(1)
		return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://evidence/route-prototype-traversal.png") != OK:
		push_error("Could not save route traversal capture")
		quit(1)
		return
	Input.action_press(&"move_down")
	await create_timer(1.15).timeout
	Bindings.release_gameplay()
	Input.action_press(&"move_right")
	await create_timer(0.65).timeout
	Bindings.release_gameplay()
	await create_timer(0.2).timeout
	if route.player.position.distance_to(Vector2(2180, 920)) > 100.0:
		printerr("FAIL: route movement did not reach shop entrance: ", route.player.position)
		quit(1)
		return
	route.interact()
	await create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://evidence/route-prototype-shop.png") != OK:
		push_error("Could not save shop interior capture")
		quit(1)
		return
	print("ROUTE RENDER: sustained keyboard traversal, switch gate, courtyard approach and shop entrance; engineering geometry only")
	route.queue_free()
	await process_frame
