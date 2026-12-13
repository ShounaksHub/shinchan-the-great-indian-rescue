extends SceneTree
const Facing = preload("res://scripts/core/facing.gd")
const Bindings = preload("res://scripts/core/input_bindings.gd")
const Art = preload("res://scripts/actors/character_art.gd")
const Visual = preload("res://scripts/actors/character_visual.gd")
const Lab = preload("res://scenes/tests/movement_lab.tscn")
const CharacterPreview = preload("res://scenes/tests/character_preview.tscn")
const EngineeringRoute = preload("res://scenes/world/kolkata_engineering_route.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	# Independent watchdog remains active even if a test pauses the tree.
	create_timer(40.0, true).timeout.connect(func():
		printerr("FAIL: test watchdog expired")
		quit(2))
	call_deferred("run")

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + description)
	else:
		print("PASS: " + description)

func frames(count: int) -> void:
	for i: int in count:
		await physics_frame
	await process_frame

func release() -> void:
	Bindings.release_gameplay()

func run() -> void:
	Bindings.install()
	for action: StringName in Bindings.DEFAULTS:
		check(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(), "InputMap " + action)
	var left_has_dpad := false
	var left_has_stick := false
	for event: InputEvent in InputMap.action_get_events(&"move_left"):
		if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_DPAD_LEFT: left_has_dpad = true
		if event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_X and event.axis_value < 0: left_has_stick = true
	check(left_has_dpad and left_has_stick, "movement action includes D-pad and analog stick defaults")
	var count := InputMap.action_get_events(&"move_left").size()
	Bindings.install()
	check(InputMap.action_get_events(&"move_left").size() == count, "bindings install is idempotent")
	for i: int in 8:
		check(Facing.resolve(Vector2.RIGHT.rotated(i * PI / 4)) == Facing.NAMES[i], "facing sector %d" % i)
	check(Facing.resolve(Vector2.ZERO, &"nw") == &"nw", "idle preserves facing")
	test_art()
	test_character_preview()
	await test_engineering_route()
	var lab := Lab.instantiate()
	root.add_child(lab)
	await frames(3)
	var player: CharacterBody2D = lab.player
	check(player.motion_mode == CharacterBody2D.MOTION_MODE_FLOATING, "top-down floating motion")
	var pad_axis := InputEventJoypadMotion.new()
	pad_axis.device = 0
	pad_axis.axis = JOY_AXIS_LEFT_X
	pad_axis.axis_value = 1.0
	Input.parse_input_event(pad_axis)
	await frames(8)
	check(player.velocity.x > 0 and player.animation_state == &"walk", "synthetic gamepad stick drives player movement")
	pad_axis.axis_value = 0.0
	Input.parse_input_event(pad_axis)
	var pad_dpad := InputEventJoypadButton.new()
	pad_dpad.device = 0
	pad_dpad.button_index = JOY_BUTTON_DPAD_UP
	pad_dpad.pressed = true
	Input.parse_input_event(pad_dpad)
	await frames(6)
	check(player.velocity.y < 0 and player.facing == &"n", "synthetic gamepad D-pad drives directional movement")
	pad_dpad.pressed = false
	Input.parse_input_event(pad_dpad)
	var pad_button := InputEventJoypadButton.new()
	pad_button.device = 0
	pad_button.button_index = JOY_BUTTON_X
	pad_button.pressed = true
	Input.parse_input_event(pad_button)
	await process_frame
	check(Input.is_action_pressed(&"attack"), "gamepad face button drives named attack action")
	pad_button.pressed = false
	Input.parse_input_event(pad_button)
	await process_frame
	check(not Input.is_action_pressed(&"attack"), "gamepad button release clears named action")
	Bindings.release_gameplay()
	var pad_pause := InputEventJoypadButton.new()
	pad_pause.device = 0
	pad_pause.button_index = JOY_BUTTON_START
	pad_pause.pressed = true
	Input.parse_input_event(pad_pause)
	await frames(2)
	check(paused, "gamepad Start opens pause menu")
	pad_pause.pressed = false
	Input.parse_input_event(pad_pause)
	await frames(2)
	pad_pause.pressed = true
	Input.parse_input_event(pad_pause)
	await frames(2)
	check(not paused, "gamepad Start resumes and restores gameplay")
	pad_pause.pressed = false
	Input.parse_input_event(pad_pause)
	# Reproduce Windows injected input: correct logical key, unrelated scan code.
	var raw_key := InputEventKey.new()
	raw_key.keycode = KEY_D
	raw_key.physical_keycode = KEY_TAB
	raw_key.pressed = true
	Input.parse_input_event(raw_key)
	await frames(15)
	check(player.position.x > 720, "raw logical key drives movement despite synthetic scan code")
	raw_key.pressed = false
	Input.parse_input_event(raw_key)
	await frames(10)
	check(player.velocity.is_zero_approx(), "raw key release stops movement")
	raw_key.keycode = KEY_ESCAPE
	raw_key.pressed = true
	Input.parse_input_event(raw_key)
	await frames(2)
	check(paused, "raw Escape opens pause menu")
	raw_key.pressed = false
	Input.parse_input_event(raw_key)
	await frames(2)
	raw_key.pressed = true
	Input.parse_input_event(raw_key)
	await frames(2)
	check(not paused, "raw Escape resumes from focused pause menu")
	raw_key.pressed = false
	Input.parse_input_event(raw_key)
	lab.set_paused(false)
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN, Vector2(1,1), Vector2(-1,1), Vector2(1,-1), Vector2(-1,-1)]:
		player.position = Vector2(600, 1200)
		player.stop()
		player.reset_physics_interpolation()
		press_direction(direction)
		await frames(20)
		check(absf(player.velocity.length() - 240.0) < 0.1, "normalized walk speed " + str(direction))
		check(player.get_real_velocity().dot(direction.normalized()) > 239, "actual travel " + str(direction))
		release()
	await frames(10)
	check(player.velocity.is_zero_approx(), "release decelerates to rest")
	check(player.animation_state == &"idle", "idle state after stopping")
	player.position = Vector2(600, 1200)
	Input.action_press(&"move_right")
	Input.action_press(&"sprint")
	await frames(20)
	check(absf(player.velocity.length() - 360.0) < 0.1, "sprint speed")
	check(player.animation_state == &"run", "run animation state")
	release()
	player.position = Vector2(950, 650)
	player.stop()
	Input.action_press(&"move_right")
	await frames(45)
	check(player.position.x <= 984.1 and player.position.x > 980, "footprint cannot cross wall")
	check(player.animation_state == &"idle", "pushing wall does not animate sliding feet")
	Input.action_press(&"move_down")
	var before := player.position.y
	await frames(25)
	check(player.position.y > before + 30 and player.position.x <= 984.1, "diagonal slide along wall")
	release()
	player.position = Vector2(1120, 880)
	player.stop()
	press_direction(Vector2(-1, 1))
	await frames(40)
	check(player.position.x >= 1095.9 and player.position.y <= 904.1, "inside L-corner prevents penetration")
	release()
	press_direction(Vector2(1, -1))
	# Allow half a second for reversal acceleration before checking clear escape.
	await frames(30)
	print("Corner escape position: ", player.position, " velocity: ", player.velocity)
	check(player.position.x > 1130 and player.position.y < 870, "can escape corner without input lock")
	release()
	player.position = Vector2(1925, 330)
	player.stop()
	Input.action_press(&"move_down")
	await frames(120)
	check(player.position.y > 780 and absf(player.position.x - 1925) < 1, "50px passage traversable by 32px footprint")
	release()
	player.position = Vector2(45, 1200)
	player.stop()
	Input.action_press(&"move_left")
	await frames(30)
	check(player.position.x >= 15.9, "world boundary blocks movement")
	release()
	player.position = Vector2(600, 1200)
	player.stop()
	player.input_enabled = false
	Input.action_press(&"move_right")
	await frames(20)
	check(player.position.distance_to(Vector2(600, 1200)) < 0.01, "modal input lock blocks movement")
	player.input_enabled = true
	release()
	lab.set_paused(true)
	before = player.position.x
	Input.action_press(&"move_right")
	await frames(10)
	check(player.position.x == before and player.velocity.is_zero_approx(), "pause blocks gameplay movement")
	check(lab.resume_button.has_focus(), "pause gives keyboard focus to Resume")
	lab.set_paused(false)
	await frames(10)
	check(player.position.x == before, "resume clears held action without drift")
	Input.action_press(&"move_right")
	await frames(15)
	check(player.position.x > before + 20, "controls restored after pause")
	lab._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(paused and player.velocity.is_zero_approx(), "focus loss pauses and clears velocity")
	lab.set_paused(false)
	var camera: Camera2D = player.get_node("Camera2D")
	check(camera.limit_left == 0 and camera.limit_right == 3200 and camera.limit_bottom == 1800, "camera bounds configured")
	check(camera.position_smoothing_enabled, "camera smoothing configured")
	# Compare distance over the same physics duration at different render caps.
	var distances: Array[float] = []
	for cap: int in [30, 60, 120]:
		Engine.max_fps = cap
		player.position = Vector2(600, 1200)
		player.stop()
		Input.action_press(&"move_right")
		await frames(30)
		distances.append(player.position.x - 600)
		release()
	check(absf(distances.max() - distances.min()) < 8.1, "travel stable at 30/60/120 render caps")
	Engine.max_fps = 0
	release()
	lab.queue_free()
	await process_frame
	if "--force-failure" in OS.get_cmdline_user_args():
		check(false, "intentional harness exit-code probe")
	print("RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func press_direction(direction: Vector2) -> void:
	if direction.x != 0:
		Input.action_press(&"move_right" if direction.x > 0 else &"move_left")
	if direction.y != 0:
		Input.action_press(&"move_down" if direction.y > 0 else &"move_up")

func test_art() -> void:
	var art := Art.new()
	check(not art.validate().is_empty(), "missing art rejected")
	art.character_id = &"shinchan"
	art.provenance = "Synthetic test texture; NOT character artwork"
	art.frame_size = Vector2i(8, 8)
	art.foot_anchor = Vector2(4, 7)
	art.frames = SpriteFrames.new()
	var texture := GradientTexture2D.new()
	texture.width = 8
	texture.height = 8
	for state: String in ["idle", "walk", "run"]:
		for direction: StringName in Art.DIRECTIONS:
			var animation := StringName(state + "_" + String(direction))
			art.frames.add_animation(animation)
			art.frames.add_frame(animation, texture)
	check(art.validate(false).is_empty(), "complete engineering art contract accepted in preview mode")
	check(not art.validate(true).is_empty(), "unapproved art blocked in production mode")
	var visual := Visual.new()
	visual.art = art
	visual.require_approval = false
	root.add_child(visual)
	check(visual.ready_for_playback and visual.offset == -art.foot_anchor, "visual hook loads with foot anchor")
	visual.update_presentation(&"walk", &"nw")
	check(visual.animation == &"walk_nw" and not visual.flip_h, "explicit facing playback without mirroring")
	visual.queue_free()
	art.foot_anchor = Vector2(999, 7)
	check(not art.validate(false).is_empty(), "out-of-frame anchor rejected")
	art.foot_anchor = Vector2(4, 7)
	art.frames.set_animation_speed(&"walk_s", 0)
	check(not art.validate(false).is_empty(), "zero animation FPS rejected")
	art.frames.set_animation_speed(&"walk_s", 12)
	art.frames.set_animation_loop(&"walk_s", false)
	check(not art.validate(false).is_empty(), "non-looping locomotion rejected")
	art.frames.set_animation_loop(&"walk_s", true)
	texture.width = 16
	check(not art.validate(false).is_empty(), "wrong frame dimensions rejected")
	texture.width = 8
	art.frames.remove_animation(&"run_ne")
	check(not art.validate(false).is_empty(), "missing directional animation rejected")

func test_character_preview() -> void:
	var preview := CharacterPreview.instantiate()
	root.add_child(preview)
	await process_frame
	check(preview.get_node("GeneratedKolkataBackground").texture.get_size() == Vector2(1672, 941), "Kolkata concept background imported")
	check(preview.get_node("GeneratedKolkataBackground").scale.is_equal_approx(Vector2(1280.0/1672.0, 720.0/941.0)), "background fills logical viewport")
	check(preview.get_node("GeneratedKolkataBackground").position == Vector2.ZERO, "background composition uses no offset crop")
	check(preview.get_node("GeneratedKolkataBackground").texture.resource_path == "res://assets/environments/kolkata_lane_bg.png", "preview uses original generated environment art")
	preview.queue_free()
	await process_frame

func test_engineering_route() -> void:
	var route := EngineeringRoute.instantiate()
	root.add_child(route)
	await frames(3)
	check(route.name.contains("ENGINEERING TEST SCENE"), "route explicitly labels development geometry")
	# Native baking decomposes the connected area around obstacles into convex polygons.
	var detour: PackedVector2Array = await route.get_route_path(Vector2(1200, 680), Vector2(1510, 680))
	var connected := detour.size() >= 3 and detour[-1].distance_to(Vector2(1510, 680)) < 2
	for i in range(1, detour.size()):
		var ray := PhysicsRayQueryParameters2D.create(detour[i-1], detour[i], 1)
		if not route.get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			connected = false
	check(connected, "one connected route around the closed gate")
	var nav_path: PackedVector2Array = await route.get_route_path(Vector2(260, 630), Vector2(2050, 1190))
	check(nav_path.size() >= 2, "navigation connects lane to shop interior")
	check(route.player.position == Vector2(260, 630), "engineering actor starts in North lane")
	# The north-side building collision blocks the footprint at the edge of the lane.
	route.player.position = Vector2(700, 430)
	route.player.velocity = Vector2(0, -1200)
	route.player.move_and_slide()
	check(route.player.position.y >= 426.0, "lane collision prevents entry into building footprint")
	route.player.position = Vector2(790, 690)
	route.player.stop()
	route.interact()
	await frames(1)
	check(route.gate_open and route.gate_shape.disabled, "switch opens collision gate")
	route.player.stop()
	route.interact()
	await frames(1)
	check(not route.gate_open and not route.gate_shape.disabled, "switch closes collision gate")
	route.player.position = route.pushable.position + Vector2(-80, 0)
	var crate_before: Vector2 = route.pushable.position
	route.interact()
	for tick: int in 12:
		await physics_frame
	check(route.pushable.position.distance_to(crate_before) > 1.0, "nearby pushable responds to interaction")
	route.player.position = Vector2(2180, 920)
	route.interact()
	check(route.in_room and route.player.position == Vector2(2080, 1190), "door enters shop interior")
	route.interact()
	check(not route.in_room and route.player.position == Vector2(2180, 920), "shop exit returns to connected street route")
	route.queue_free()
	await process_frame
