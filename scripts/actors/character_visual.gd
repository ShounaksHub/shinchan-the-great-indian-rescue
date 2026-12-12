extends AnimatedSprite2D
## Attach to Player/Visual only after providing a validated CharacterArt resource.
const CharacterArt = preload("res://scripts/actors/character_art.gd")
@export var art: CharacterArt
@export var require_approval: bool = true
var ready_for_playback := false

func _ready() -> void:
	if art == null:
		push_error("Character visual requires an art definition")
		hide()
		return
	var errors := art.validate(require_approval)
	if not errors.is_empty():
		push_error("Invalid character art: " + "; ".join(errors))
		hide()
		return
	sprite_frames = art.frames
	centered = false
	offset = -art.foot_anchor
	scale = Vector2.ONE * art.world_scale
	ready_for_playback = true
	update_presentation(&"idle", &"s")

func update_presentation(state: StringName, direction: StringName) -> void:
	if not ready_for_playback:
		return
	var next := StringName(String(state) + "_" + String(direction))
	if animation != next:
		play(next)
