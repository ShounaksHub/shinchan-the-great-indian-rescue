extends SceneTree
var frames: Array[float] = []
var physics: Array[float] = []
var sampling := false
var last_usec := 0
func _initialize() -> void:
	call_deferred("run")
func _process(_delta: float) -> bool:
	var now := Time.get_ticks_usec()
	if sampling and last_usec:
		frames.append((now - last_usec) / 1000.0)
		physics.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000)
	last_usec = now
	return false
func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	Engine.max_fps = 60
	# Avoid two independent frame limiters (VSync plus max_fps) halving cadence.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var route = load("res://scenes/world/kolkata_engineering_route.tscn").instantiate()
	root.add_child(route)
	var results: Array[Dictionary] = []
	for size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = size
		await create_timer(2).timeout
		frames.clear()
		physics.clear()
		sampling = true
		for segment in 8:
			Input.action_press("move_right" if segment % 2 == 0 else "move_left")
			await create_timer(1).timeout
			Input.action_release("move_right")
			Input.action_release("move_left")
		sampling = false
		frames.sort()
		physics.sort()
		results.append({"resolution": str(size), "frame_p50_ms": frames[int(frames.size() * 0.5)], "frame_p95_ms": frames[int(frames.size() * 0.95)], "frame_p99_ms": frames[int(frames.size() * 0.99)], "physics_p95_ms": physics[int(physics.size() * 0.95)], "samples": frames.size(), "static_memory": OS.get_static_memory_usage()})
	var report := {"cpu": OS.get_processor_name(), "gpu": RenderingServer.get_video_adapter_name(), "os": OS.get_name(), "engine": Engine.get_version_info(), "results": results, "scope": "8 seconds sustained synthetic movement per resolution after 2 seconds warmup; engineering route only"}
	var file := FileAccess.open("res://evidence/p05-profile.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	print(JSON.stringify(report))
	quit()
