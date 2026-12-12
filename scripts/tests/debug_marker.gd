extends Node2D
## Deliberately non-character diagnostic marker. Never attach in production scenes.
var direction := Vector2.DOWN

func _draw() -> void:
	draw_circle(Vector2.ZERO, 16.0, Color("78ddca"))
	draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 48, Color("c6fff0"), 2.0, true)
	draw_line(Vector2.ZERO, direction * 38.0, Color.WHITE, 3.0, true)
	draw_line(Vector2(-7, 0), Vector2(7, 0), Color("172b33"), 2.0)
	draw_line(Vector2(0, -7), Vector2(0, 7), Color("172b33"), 2.0)

func update_presentation(_state: StringName, facing: StringName) -> void:
	var names: Array[StringName] = [&"e", &"se", &"s", &"sw", &"w", &"nw", &"n", &"ne"]
	direction = Vector2.RIGHT.rotated(names.find(facing) * PI / 4.0)
	queue_redraw()
