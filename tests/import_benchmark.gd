extends SceneTree
const Importer = preload("res://scripts/actors/character_manifest_importer.gd")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	var start := Time.get_ticks_msec()
	var result := Importer.import_manifest(args[0], "res://evidence/import-benchmark", true)
	if not result.ok:
		printerr(result)
		quit(1)
		return
	var imported := Time.get_ticks_msec() - start
	var memory_before := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	start = Time.get_ticks_msec()
	var frames: SpriteFrames = ResourceLoader.load(result.sprite_frames, "SpriteFrames", ResourceLoader.CACHE_MODE_IGNORE)
	var elapsed := Time.get_ticks_msec() - start
	var count := 0
	for clip in frames.get_animation_names():
		count += frames.get_frame_count(clip)
	await process_frame
	RenderingServer.force_sync()
	var output := {"frames": count, "import_ms": imported, "load_ms": elapsed, "sprite_frames_bytes": FileAccess.get_file_as_bytes(result.sprite_frames).size(), "texture_bytes": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) - memory_before, "renderer": DisplayServer.get_name()}
	print(JSON.stringify(output))
	var file := FileAccess.open("res://evidence/import-benchmark.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(output, "\t"))
	quit(0 if count == 160 else 1)
