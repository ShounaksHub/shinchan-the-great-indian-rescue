extends CharacterBody2D
const Combat := preload("res://scripts/combat/combat_controller.gd")
var combat := Combat.new()
var target: Node2D
var awake := false
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	collision_layer = 8
	collision_mask = 257
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16
	collision.shape = circle
	add_child(collision)
	combat.team = 1
	combat.definition.startup_ticks = 36
	combat.definition.cooldown_ticks = 120
	add_child(combat)
func _physics_process(_delta: float) -> void:
	if combat.owns_movement():
		velocity = combat.movement_velocity()
	else:
		velocity = Vector2.ZERO
		if awake and is_instance_valid(target) and position.distance_to(target.position) < 140:
			combat.request_attack(position.direction_to(target.position))
	move_and_slide()
func _draw() -> void:
	draw_arc(Vector2.ZERO, 16, 0, TAU, 24, Color.ORANGE, 3)
	draw_string(ThemeDB.fallback_font, Vector2(-60, -50), "COMBAT TEST", HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
