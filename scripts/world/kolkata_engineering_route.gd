extends Node2D
## Engineering geometry is intentionally not production environment art.
const PlayerScene := preload("res://scenes/actors/player.tscn")
const Bindings := preload("res://scripts/core/input_bindings.gd")
const PhysicsProp := preload("res://scripts/interaction/physics_prop.gd")

const MAP_SIZE := Vector2(2600.0, 1700.0)
const STREET := Rect2(100.0, 420.0, 2350.0, 390.0)
const COURTYARD := Rect2(1050.0, 800.0, 1350.0, 690.0)
const ROOM := Rect2(1760.0, 1040.0, 590.0, 390.0)

var player: CharacterBody2D
var status_label: Label
var gate_body: StaticBody2D
var gate_shape: CollisionShape2D
var pushable: RigidBody2D
var parcel: RigidBody2D
var in_room := false
var gate_open := false
var held_item := false
var active_interaction := ""
var nav_region: NavigationRegion2D

func _ready() -> void:
	name = "North Kolkata Route — ENGINEERING TEST SCENE"
	process_mode = Node.PROCESS_MODE_ALWAYS
	y_sort_enabled = true
	Bindings.install()
	build_world()
	build_navigation()
	build_foreground_occluder()
	player = PlayerScene.instantiate()
	player.position = Vector2(260.0, 630.0)
	player.get_node("Camera2D").limit_left = 0
	player.get_node("Camera2D").limit_top = 0
	player.get_node("Camera2D").limit_right = int(MAP_SIZE.x)
	player.get_node("Camera2D").limit_bottom = int(MAP_SIZE.y)
	player.get_node("Camera2D").position_smoothing_enabled = false
	var marker := preload("res://scripts/tests/debug_marker.gd").new()
	player.get_node("Visual").add_child(marker)
	add_child(player)
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	build_hud()
	queue_redraw()

func build_foreground_occluder() -> void:
	var foreground := Node2D.new()
	foreground.name = "DepthSortedForegroundCanopy"
	foreground.position = Vector2(0, 754)
	var canopy := Polygon2D.new()
	canopy.name = "EngineeringOccluder"
	canopy.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(1050, 0), Vector2(1040, 26),
		Vector2(890, 42), Vector2(460, 36), Vector2(0, 25)
	])
	canopy.color = Color("8e6550")
	foreground.add_child(canopy)
	add_child(foreground)

func build_world() -> void:
	var bounds := [Rect2(0, 0, 2600, 26), Rect2(0, 1674, 2600, 26),
		Rect2(0, 0, 26, 1700), Rect2(2574, 0, 26, 1700)]
	# Buildings frame the public lane. Openings connect the lane, courtyard and shop room.
	var walls := [
		Rect2(100, 160, 1250, 250), Rect2(1370, 160, 1080, 250),
		Rect2(100, 820, 1030, 560), Rect2(1050, 1430, 1380, 100),
		Rect2(2410, 820, 100, 710), Rect2(1740, 820, 40, 160),
		Rect2(2320, 820, 50, 220), Rect2(1740, 1430, 50, 100),
		Rect2(2320, 1430, 50, 100)
	]
	for rect: Rect2 in bounds + walls:
		_add_wall(rect)
	# A closed side gate creates a meaningful switch interaction and alternate route.
	gate_body = StaticBody2D.new()
	gate_body.name = "SwitchControlledGate"
	gate_body.collision_layer = 1
	gate_body.collision_mask = 0
	gate_body.position = Vector2(1360, 680)
	gate_shape = CollisionShape2D.new()
	var gate_rect := RectangleShape2D.new()
	gate_rect.size = Vector2(22, 170)
	gate_shape.shape = gate_rect
	gate_body.add_child(gate_shape)
	add_child(gate_body)
	# Interactable fixture: a movable crate, explicitly a physics test prop.
	pushable = PhysicsProp.new()
	pushable.mass = 3.0
	pushable.name = "PushableEngineeringFixture"
	pushable.position = Vector2(1100, 742)
	pushable.collision_layer = 256
	pushable.collision_mask = 0
	add_child(pushable)
	parcel = PhysicsProp.new()
	parcel.name = "CarryThrowEngineeringParcel"
	parcel.position = Vector2(1120, 620)
	parcel.mass = 1.0
	add_child(parcel)
	var fragile := PhysicsProp.new()
	fragile.name = "BreakableEngineeringProp"
	fragile.position = Vector2(1600, 730)
	fragile.breakable = true
	fragile.durability = 1
	add_child(fragile)

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = "WorldCollision"
	body.position = rect.get_center()
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func build_navigation() -> void:
	nav_region = NavigationRegion2D.new()
	nav_region.name = "WalkableRouteNavigation"
	var polygon := NavigationPolygon.new()
	# One connected concave polygon: lane -> courtyard neck -> courtyard -> shop.
	polygon.vertices = PackedVector2Array([
		Vector2(120, 440), Vector2(2430, 440), Vector2(2430, 790), Vector2(2370, 790),
		Vector2(2370, 1010), Vector2(2310, 1010), Vector2(2310, 1420),
		Vector2(1800, 1420), Vector2(1800, 1490), Vector2(1080, 1490),
		Vector2(1080, 830), Vector2(120, 830)
	])
	polygon.add_polygon(PackedInt32Array(range(polygon.vertices.size())))
	nav_region.navigation_polygon = polygon
	add_child(nav_region)

func get_route_path(from_position: Vector2, to_position: Vector2) -> PackedVector2Array:
	# NavigationServer2D synchronizes regions at the end of physics frames.
	# A newly entered scene can return an empty first query, so retry boundedly.
	for attempt: int in 8:
		var path := NavigationServer2D.map_get_path(
			nav_region.get_navigation_map(), from_position, to_position, true, 1)
		if path.size() >= 2:
			return path
		await get_tree().physics_frame
	return PackedVector2Array()

func build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "EngineeringInstructions"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 16)
	panel.modulate = Color(0.88, 0.93, 0.96, 0.96)
	layer.add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 3)
	panel.add_child(rows)
	for line: String in ["NORTH KOLKATA ROUTE  /  ENGINEERING TEST SCENE",
		"All drawn buildings and props are development geometry, NOT production art.",
		"WASD / arrows move · E interact · Shift run · Esc pause",
		"Street → courtyard → shop interior. Toggle the side gate with the switch."]:
		var label := Label.new()
		label.text = line
		label.add_theme_font_size_override("font_size", 18)
		rows.add_child(label)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 18)
	rows.add_child(status_label)

func _process(_delta: float) -> void:
	queue_redraw()
	if is_instance_valid(player):
		status_label.text = "Area: %s   Foot anchor: (%d, %d)   Gate: %s" % [
			"Shop interior" if in_room else "North lane / courtyard",
			roundi(player.global_position.x), roundi(player.global_position.y),
			"open" if gate_open else "closed"]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and not event.is_echo():
		interact()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"pause") and not event.is_echo():
		get_tree().paused = not get_tree().paused
		get_viewport().set_input_as_handled()

func interact() -> void:
	if get_tree().paused:
		return
	var pos := player.global_position
	if held_item:
		var direction := Vector2.DOWN
		match player.facing:
			&"n": direction = Vector2.UP
			&"e": direction = Vector2.RIGHT
			&"w": direction = Vector2.LEFT
			&"ne": direction = Vector2(1, -1).normalized()
			&"nw": direction = Vector2(-1, -1).normalized()
			&"se": direction = Vector2(1, 1).normalized()
			&"sw": direction = Vector2(-1, 1).normalized()
		held_item = not parcel.throw_from_carrier(direction)
		active_interaction = "Threw test parcel"
	elif not in_room and pos.distance_to(Vector2(790, 690)) < 84.0:
		if gate_open:
			var query := PhysicsShapeQueryParameters2D.new()
			query.shape = gate_shape.shape
			query.transform = gate_shape.global_transform
			query.collision_mask = 2 | 4 | 8 | 256
			var blockers := get_world_2d().direct_space_state.intersect_shape(query, 1)
			if not blockers.is_empty():
				active_interaction = "Gate blocked"
				return
		gate_open = not gate_open
		gate_shape.disabled = gate_open
		active_interaction = "Gate opened" if gate_open else "Gate closed"
	elif not in_room and pos.distance_to(pushable.position) < 100.0:
		var direction := (pushable.position - pos).normalized()
		pushable.push(direction)
		active_interaction = "Pushable crate moved"
	elif not in_room and pos.distance_to(Vector2(2180, 920)) < 95.0:
		in_room = true
		player.position = Vector2(2080, 1190)
		player.reset_physics_interpolation()
		active_interaction = "Entered courtyard shop"
	elif in_room and pos.distance_to(Vector2(2080, 1190)) < 110.0:
		in_room = false
		player.position = Vector2(2180, 920)
		player.reset_physics_interpolation()
		active_interaction = "Returned to lane"
	elif not in_room and pos.distance_to(parcel.position) < 90.0:
		held_item = parcel.pick_up(player)
		if held_item:
			active_interaction = "Picked up test parcel"
		else:
			active_interaction = "Threw test parcel"
	else:
		active_interaction = "No nearby interaction"
	status_label.text = active_interaction

func _physics_process(_delta: float) -> void:
	if get_tree().paused or not is_instance_valid(player):
		return
	var mud := Rect2(1450, 490, 180, 150).has_point(player.position)
	var water := Rect2(1800, 490, 180, 150).has_point(player.position)
	player.surface_speed_multiplier = 0.55 if mud else (0.7 if water else 1.0)
	player.surface_acceleration_multiplier = 0.6 if mud or water else 1.0

func _draw() -> void:
	# Layered color fields and outlines are engineering layout cues, not authored art.
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color("9aaf9b"))
	draw_rect(Rect2(0, 0, 2600, 420), Color("c9b99e"))
	draw_rect(Rect2(0, 820, 2600, 880), Color("c9b99e"))
	draw_rect(STREET, Color("777a78"))
	draw_rect(Rect2(1450, 490, 180, 150), Color("796448"))
	draw_rect(Rect2(1800, 490, 180, 150), Color("68858d"))
	draw_rect(Rect2(100, 420, 2350, 52), Color("b9a98d"))
	draw_rect(Rect2(100, 758, 2350, 52), Color("b9a98d"))
	draw_rect(COURTYARD, Color("b6a982"))
	draw_rect(ROOM, Color("d0c1a4"))
	# Shop and lane frontage, with depth layers separated for y-sort proof.
	for building: Dictionary in [
		{"rect": Rect2(120, 180, 550, 210), "fill": Color("a76d54"), "label": "TEA SHOP  /  ENGINEERING SET"},
		{"rect": Rect2(700, 180, 620, 210), "fill": Color("bd8763"), "label": "MARKET FRONTAGE"},
		{"rect": Rect2(1390, 180, 1040, 210), "fill": Color("9f6f5e"), "label": "ROW HOUSES"},
		{"rect": Rect2(140, 930, 720, 350), "fill": Color("b58d68"), "label": "COURTYARD EDGE"},
		{"rect": Rect2(1800, 1080, 510, 310), "fill": Color("c8a07a"), "label": "SHOP INTERIOR"}]:
		draw_rect(building.rect, building.fill)
		draw_rect(building.rect, Color("574d45"), false, 5.0)
		draw_string(ThemeDB.fallback_font, building.rect.position + Vector2(20, 36), building.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("302c29"))
	# Street divisions and quiet material bands establish scale without a tile grid.
	for x: float in range(160, 2400, 220):
		draw_line(Vector2(x, 448), Vector2(x + 110, 448), Color("ddd3bd"), 3.0)
	for i: int in 8:
		var x := 175.0 + float(i) * 285.0
		draw_rect(Rect2(x, 485, 6, 265), Color(0.61, 0.61, 0.56, 0.6))
	draw_rect(Rect2(130, 165, 2310, 26), Color("7e5548"))
	# Doors, fixtures, signboards and foreground awnings are depth-sorted under actors.
	var actor_y := player.position.y if is_instance_valid(player) else 630.0
	for y: float in [actor_y - 1.0, actor_y + 1.0]:
		if y > actor_y:
			draw_rect(Rect2(2180, 430, 190, 92), Color("b85a47"))
			draw_rect(Rect2(2180, 430, 190, 92), Color("594940"), false, 3.0)
	draw_rect(Rect2(2160, 864, 90, 70), Color("5b463c"))
	draw_rect(Rect2(2168, 872, 74, 62), Color("cf9c62"))
	if not gate_open:
		draw_rect(Rect2(1348, 585, 24, 190), Color("78543e"))
	else:
		draw_line(Vector2(1360, 680), Vector2(1460, 680), Color("846347"), 9)
	draw_circle(Vector2(790, 690), 20, Color("d8a844"))
	draw_circle(Vector2(790, 690), 7, Color("503f32"))
	var crate := Rect2(pushable.position - Vector2(32, 32), Vector2(64, 64)) if is_instance_valid(pushable) else Rect2()
	draw_rect(crate, Color("9a6942"))
	draw_rect(crate, Color("4e4035"), false, 3)
	draw_line(crate.position, crate.end, Color("d0a878"), 3)
	draw_line(Vector2(crate.end.x, crate.position.y), Vector2(crate.position.x, crate.end.y), Color("d0a878"), 3)
	for point: Vector2 in [Vector2(320, 655), Vector2(1130, 620), Vector2(2180, 920), Vector2(2080, 1190)]:
		draw_circle(point, 28, Color(0.95, 0.82, 0.5, 0.18))
	# HUD identifies the geometry as engineering-only; this world has no character artwork.
