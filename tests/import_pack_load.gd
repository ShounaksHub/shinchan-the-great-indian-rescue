extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var start := Time.get_ticks_msec()
	var frames: SpriteFrames = load("res://evidence/import-benchmark/shinchan/shinchan_frames.tres")
	var elapsed := Time.get_ticks_msec() - start
	var count := 0
	for clip in frames.get_animation_names():
		count += frames.get_frame_count(clip)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.position = Vector2(320, 300)
	sprite.scale = Vector2(0.5, 0.5)
	root.add_child(sprite)
	sprite.play("walk_s")
	await process_frame
	RenderingServer.force_draw()
	print("PACK LOAD frames=%d load_ms=%d texture_bytes=%d" % [count, elapsed, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)])
	quit(0 if count == 160 else 1)
