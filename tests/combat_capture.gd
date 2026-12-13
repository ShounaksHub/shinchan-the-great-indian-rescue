extends SceneTree
# Rendered engineering encounter recording, separate from deterministic assertions.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var route = load("res://scenes/world/kolkata_engineering_route.tscn").instantiate()
	root.add_child(route)
	route.player.input_enabled = false
	route.player.position = Vector2(2080, 1190)
	route.opponent.position = Vector2(2144, 1190)
	for frame in 360:
		if frame == 60: route.player.combat.request_attack(Vector2.RIGHT)
		if frame == 120: route.opponent.awake = true
		if frame == 180: route.player.combat.request_dodge(Vector2.DOWN)
		if frame == 240:
			route.companion.position = route.opponent.position + Vector2(50, 0)
			route.player.combat.companion_assist(route.companion)
		await process_frame
	route.queue_free()
	await process_frame
	quit()
