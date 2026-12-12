extends Resource
## Editable import contract. Nothing is approved merely because validation passes.
@export var character_id: StringName
@export var approval_status: String = "pending"
@export var provenance: String = ""
@export var frame_size: Vector2i = Vector2i(512, 512)
@export var foot_anchor: Vector2 = Vector2(256, 448)
@export var world_scale: float = 0.5
@export var frames: SpriteFrames
const DIRECTIONS: Array[StringName] = [&"n", &"ne", &"e", &"se", &"s", &"sw", &"w", &"nw"]

func validate(require_approval: bool = true) -> PackedStringArray:
	var errors := PackedStringArray()
	if character_id not in [&"shinchan", &"shiro", &"action_kamen"]:
		errors.append("Unknown priority character ID")
	if require_approval and approval_status != "approved":
		errors.append("Owner approval is required for production art")
	if provenance.strip_edges().is_empty():
		errors.append("Source/provenance is required")
	if frame_size.x <= 0 or frame_size.y <= 0 or not is_finite(world_scale) or world_scale <= 0:
		errors.append("Invalid dimensions or world scale")
	if not foot_anchor.is_finite() or foot_anchor.x < 0 or foot_anchor.y < 0 or foot_anchor.x > frame_size.x or foot_anchor.y > frame_size.y:
		errors.append("Foot anchor must lie inside frame")
	if frames == null:
		errors.append("No animation frames supplied")
		return errors
	for state: String in ["idle", "walk", "run"]:
		for direction: StringName in DIRECTIONS:
			var animation := StringName(state + "_" + String(direction))
			if not frames.has_animation(animation) or frames.get_frame_count(animation) == 0:
				errors.append("Missing animation: " + animation)
				continue
			if frames.get_animation_speed(animation) <= 0 or not frames.get_animation_loop(animation):
				errors.append("Locomotion requires positive FPS and looping: " + animation)
			for index: int in frames.get_frame_count(animation):
				var texture := frames.get_frame_texture(animation, index)
				if texture == null or texture.get_size() != Vector2(frame_size):
					errors.append("Missing/wrong-sized frame: %s[%d]" % [animation, index])
	return errors
