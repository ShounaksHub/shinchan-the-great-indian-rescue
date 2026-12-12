extends RefCounted
## Deterministic importer for shinchan-character-art/v1 JSON manifests.
const CharacterArt = preload("res://scripts/actors/character_art.gd")
const DIRECTIONS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]

static func import_manifest(manifest_path: String, output_dir: String, allow_draft: bool = false) -> Dictionary:
	var file := FileAccess.open(manifest_path, FileAccess.READ)
	if file == null:
		return _failure("Cannot open manifest: " + manifest_path)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return _failure("Manifest root must be a JSON object")
	var data: Dictionary = parsed
	var errors := _validate(data, manifest_path, allow_draft)
	if not errors.is_empty():
		return {"ok": false, "errors": errors}
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var animations: Array = data.animations
	animations.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a.name) < String(b.name))
	for animation: Dictionary in animations:
		var name := String(animation.name)
		frames.add_animation(name)
		frames.set_animation_speed(name, float(animation.fps))
		frames.set_animation_loop(name, bool(animation.loop))
		var ordered: Array = animation.frames.duplicate(true)
		ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.index) < int(b.index))
		for frame: Dictionary in ordered:
			frames.add_frame(name, _load_frame(frame, manifest_path))
	var art := CharacterArt.new()
	art.character_id = StringName(data.character_id)
	art.approval_status = String(data.approval_status)
	art.provenance = String(data.provenance.artist) + " | " + String(data.provenance.source_license)
	art.frame_size = Vector2i(int(data.canvas.frame_width), int(data.canvas.frame_height))
	art.foot_anchor = Vector2(float(data.pivot.x), float(data.pivot.y))
	art.world_scale = float(data.world_scale)
	art.frames = frames
	if not allow_draft:
		var art_errors := art.validate(true)
		if not art_errors.is_empty():
			return {"ok": false, "errors": Array(art_errors)}
	var directory := output_dir.path_join(String(data.character_id))
	var dir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	if dir_error != OK:
		return _failure("Cannot create output directory: " + directory)
	var frames_path := directory.path_join(String(data.character_id) + "_frames.tres")
	var art_path := directory.path_join(String(data.character_id) + "_art.tres")
	var save_error := ResourceSaver.save(frames, frames_path)
	if save_error != OK:
		return _failure("Could not save SpriteFrames: " + str(save_error))
	save_error = ResourceSaver.save(art, art_path)
	if save_error != OK:
		return _failure("Could not save CharacterArt: " + str(save_error))
	return {"ok": true, "character_id": String(data.character_id), "animation_names": _sorted_animation_names(animations), "sprite_frames": frames_path, "character_art": art_path, "approval_status": art.approval_status}

static func _validate(data: Dictionary, manifest_path: String, allow_draft: bool) -> PackedStringArray:
	var errors := PackedStringArray()
	if data.get("schema") != "shinchan-character-art/v1": errors.append("Unsupported schema")
	if data.get("character_id") not in ["shinchan", "shiro", "action_kamen"]: errors.append("Unknown character_id")
	var approval := String(data.get("approval_status", ""))
	if approval not in (["approved"] if not allow_draft else ["approved", "draft_reviewed"]): errors.append("Approval status is not permitted for this import mode")
	var provenance: Dictionary = data.get("provenance", {})
	if String(provenance.get("artist", "")).strip_edges().is_empty(): errors.append("provenance.artist is required")
	var canvas: Dictionary = data.get("canvas", {})
	var width := int(canvas.get("frame_width", 0))
	var height := int(canvas.get("frame_height", 0))
	if width <= 0 or height <= 0: errors.append("Positive canvas frame dimensions are required")
	if canvas.get("channels") != "RGBA8 straight alpha": errors.append("canvas.channels must be RGBA8 straight alpha")
	if data.get("direction_order") != DIRECTIONS: errors.append("direction_order must use canonical e,se,s,sw,w,nw,ne order")
	var pivot: Dictionary = data.get("pivot", {})
	if float(pivot.get("x", -1)) < 0 or float(pivot.get("y", -1)) < 0 or float(pivot.get("x", width + 1)) > width or float(pivot.get("y", height + 1)) > height: errors.append("pivot must lie within frame canvas")
	if not is_finite(float(data.get("world_scale", 0))) or float(data.get("world_scale", 0)) <= 0: errors.append("world_scale must be positive")
	var animations: Variant = data.get("animations")
	if not animations is Array or animations.is_empty():
		errors.append("animations must be a non-empty array")
		return errors
	var names := {}
	for animation: Variant in animations:
		if not animation is Dictionary:
			errors.append("Animation entries must be objects")
			continue
		var a: Dictionary = animation
		var name := String(a.get("name", ""))
		if name.is_empty() or names.has(name): errors.append("Animation name is empty or duplicated: " + name)
		names[name] = true
		if float(a.get("fps", 0)) <= 0: errors.append(name + ": fps must be positive")
		var clip_frames: Variant = a.get("frames")
		if not clip_frames is Array or clip_frames.is_empty():
			errors.append(name + ": frames must be non-empty")
			continue
		if int(a.get("frame_count", -1)) != clip_frames.size(): errors.append(name + ": frame_count mismatch")
		var indexes: Array[int] = []
		for frame: Variant in clip_frames:
			if not frame is Dictionary:
				errors.append(name + ": frame descriptor must be object")
				continue
			indexes.append(int(frame.get("index", -1)))
			if not frame.has("file") and not frame.has("atlas"): errors.append(name + ": frame requires file or atlas region")
		indexes.sort()
		for i: int in indexes.size():
			if indexes[i] != i + 1:
				errors.append(name + ": frame indexes must be contiguous from 1")
				break
		var direction := String(a.get("direction", ""))
		if direction not in DIRECTIONS and not direction.begins_with("turn_"): errors.append(name + ": invalid direction")
		if (name.begins_with("idle_") or name.begins_with("walk_") or name.begins_with("run_")) and not bool(a.get("loop", false)): errors.append(name + ": locomotion clips must loop")
		if name.begins_with("turn_") and bool(a.get("loop", true)): errors.append(name + ": turn clips must be one-shot")
	var base := ProjectSettings.globalize_path(manifest_path).get_base_dir()
	for animation: Dictionary in animations:
		if not animation.get("frames") is Array: continue
		for frame: Dictionary in animation.frames:
			var rel := String(frame.get("file", frame.get("atlas", ""))).replace("\\", "/")
			if rel.is_empty() or rel.is_absolute_path() or ".." in rel.split("/"):
				errors.append("Asset path must stay relative to manifest: " + rel)
				continue
			var image := Image.new()
			var image_error := image.load(base.path_join(rel))
			if image_error != OK:
				errors.append("Cannot decode asset PNG: " + rel)
				continue
			if image.get_format() != Image.FORMAT_RGBA8: errors.append("Asset must decode as RGBA8: " + rel)
			if frame.has("file") and image.get_size() != Vector2i(width, height): errors.append("Frame dimensions differ from canvas: " + rel)
			if frame.has("atlas"):
				var region: Variant = frame.get("region")
				if not region is Array or region.size() != 4:
					errors.append("Atlas frame requires [x,y,width,height] region: " + String(animation.name))
					continue
				if int(region[2]) != width or int(region[3]) != height or int(region[0]) < 0 or int(region[1]) < 0 or int(region[0]) + width > image.get_width() or int(region[1]) + height > image.get_height(): errors.append("Atlas region is out of bounds or wrong cell size: " + String(animation.name))
	return errors

static func _load_frame(frame: Dictionary, manifest_path: String) -> Texture2D:
	var base := ProjectSettings.globalize_path(manifest_path).get_base_dir()
	var rel := String(frame.get("file", frame.get("atlas", "")))
	var image := Image.new()
	image.load(base.path_join(rel))
	var texture := ImageTexture.create_from_image(image)
	if frame.has("file"): return texture
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	var region: Array = frame.region
	atlas.region = Rect2i(int(region[0]), int(region[1]), int(region[2]), int(region[3]))
	return atlas

static func _sorted_animation_names(animations: Array) -> Array[String]:
	var result: Array[String] = []
	for a: Dictionary in animations: result.append(String(a.name))
	result.sort()
	return result

static func _failure(message: String) -> Dictionary:
	return {"ok": false, "errors": [message]}
