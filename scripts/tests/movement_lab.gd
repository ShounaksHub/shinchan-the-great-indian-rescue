extends Node2D
const Bindings = preload("res://scripts/core/input_bindings.gd")
const PlayerScene = preload("res://scenes/actors/player.tscn")
const DebugMarker = preload("res://scripts/tests/debug_marker.gd")
var player: CharacterBody2D
var pause_panel: PanelContainer
var resume_button: Button
var status: Label
var obstacles: Array[Rect2] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Bindings.install()
	var world := Node2D.new()
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.y_sort_enabled = true
	add_child(world)
	for rect: Rect2 in [Rect2(-40, -40, 3280, 40), Rect2(-40, 1800, 3280, 40),
		Rect2(-40, 0, 40, 1800), Rect2(3200, 0, 40, 1800),
		Rect2(1000, 500, 80, 500), Rect2(1080, 920, 500, 80),
		Rect2(1800, 400, 100, 360), Rect2(1950, 400, 100, 360)]:
		add_wall(world, rect)
	player = PlayerScene.instantiate()
	player.position = Vector2(700, 600)
	world.add_child(player)
	var marker := DebugMarker.new()
	player.get_node("Visual").add_child(marker)
	player.presentation_changed.connect(marker.update_presentation)
	build_ui()
	queue_redraw()

func add_wall(parent: Node, rect: Rect2) -> void:
	obstacles.append(rect)
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	body.collision_layer = 1
	body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 3200, 1800), Color("17212b"))
	for rect: Rect2 in obstacles:
		draw_rect(rect, Color("3b4b5a"))
		draw_rect(rect, Color("8da0b2"), false, 2.0)
	draw_circle(Vector2(700, 600), 48, Color("324e58"), false, 2.0, true)

func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(32, 24)
	layer.add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	panel.add_child(rows)
	for line: String in ["CHARACTER & MOVEMENT LAB  /  ENGINEERING ONLY",
		"No character art loaded. Shapes are collision fixtures, not game graphics.",
		"WASD / arrows: move    Shift: sprint    Esc: pause    Close window: exit",
		"Test the L-corner and the 50 px passage to the east. Other actions are reserved."]:
		var label := Label.new()
		label.text = line
		label.add_theme_font_size_override("font_size", 24)
		rows.add_child(label)
	status = Label.new()
	status.add_theme_font_size_override("font_size", 22)
	rows.add_child(status)
	pause_panel = PanelContainer.new()
	pause_panel.position = Vector2(760, 450)
	pause_panel.custom_minimum_size = Vector2(400, 180)
	layer.add_child(pause_panel)
	var pause_rows := VBoxContainer.new()
	pause_panel.add_child(pause_rows)
	var title := Label.new()
	title.text = "Paused — movement stopped"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	pause_rows.add_child(title)
	resume_button = Button.new()
	resume_button.text = "Resume (Esc)"
	resume_button.add_theme_font_size_override("font_size", 24)
	resume_button.pressed.connect(func(): set_paused(false))
	pause_rows.add_child(resume_button)
	var exit_button := Button.new()
	exit_button.text = "Exit lab"
	exit_button.add_theme_font_size_override("font_size", 24)
	exit_button.pressed.connect(func(): get_tree().quit())
	pause_rows.add_child(exit_button)
	pause_panel.hide()

func _process(_delta: float) -> void:
	status.text = "Foot anchor (%d, %d)    Facing %s    State %s" % [
		player.position.x, player.position.y, player.facing, player.animation_state]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not event.is_echo():
		set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if "--input-trace" in OS.get_cmdline_user_args() and event is InputEventKey:
		print("LAB KEY: ", event.as_text(), " pressed=", event.pressed,
			" physical=", event.physical_keycode, " logical=", event.keycode,
			" move_right=", event.is_action(&"move_right"), " pause=", event.is_action(&"pause"))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(player):
		set_paused(true)

func set_paused(value: bool) -> void:
	Bindings.release_gameplay()
	player.stop()
	get_tree().paused = value
	pause_panel.visible = value
	if value:
		resume_button.grab_focus()
