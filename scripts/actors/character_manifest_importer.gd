extends RefCounted
## Deterministic, fail-closed importer for shinchan-character-art/v1 manifests.
const CharacterArt = preload("res://scripts/actors/character_art.gd")
const DIRECTIONS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]

static func import_manifest(manifest_path: String, output_dir: String, allow_draft: bool = false) -> Dictionary:
	var source := FileAccess.open(manifest_path, FileAccess.READ)
	if source == null:
		return _failure("Cannot open manifest: " + manifest_path)
	var parser := JSON.new()
	var parse_error := parser.parse(source.get_as_text())
	if parse_error != OK or not parser.data is Dictionary:
		return _failure("Manifest JSON is invalid: " + parser.get_error_message())
	var manifest: Dictionary = parser.data
	var validation := _validate(manifest, manifest_path, allow_draft)
	if not validation.errors.is_empty():
		return {"ok": false, "errors": validation.errors}
	var texture_dir := output_dir.path_join(String(manifest.character_id)).path_join("textures")
	var frames := _build_frames(manifest, validation.base, texture_dir, validation.hashes)
	if frames == null:
		return _failure("A source image failed to load after validation")
	var art = CharacterArt.new()
	art.character_id = StringName(manifest.character_id)
	art.approval_status = String(manifest.approval_status)
	art.provenance = String(manifest.provenance.artist) + " | " + String(manifest.provenance.source_license)
	art.frame_size = Vector2i(int(manifest.canvas.frame_width), int(manifest.canvas.frame_height))
	art.foot_anchor = Vector2(float(manifest.pivot.x), float(manifest.pivot.y))
	art.world_scale = float(manifest.world_scale)
	art.frames = frames
	if not allow_draft:
		var art_errors := art.validate(true)
		if not art_errors.is_empty():
			return {"ok": false, "errors": Array(art_errors)}
	var names := _sorted_names(manifest.animations)
	var directory := ProjectSettings.globalize_path(output_dir.path_join(String(manifest.character_id)))
	var frames_path := directory.path_join(String(manifest.character_id) + "_frames.tres")
	var art_path := directory.path_join(String(manifest.character_id) + "_art.tres")
	var report_path := directory.path_join(String(manifest.character_id) + "_import_report.json")
	var report := {"schema": "shinchan-character-import-report/v1", "character_id": String(manifest.character_id), "revision": String(manifest.revision), "approval_status": art.approval_status, "animation_names": names, "source_sha256": validation.hashes, "sprite_frames": frames_path.get_file(), "character_art": art_path.get_file()}
	var saved := _save_bundle(art, frames, directory, String(manifest.character_id), JSON.stringify(report, "  ") + "\n")
	if not saved.ok:
		return saved
	return {"ok": true, "character_id": String(manifest.character_id), "animation_names": names, "sprite_frames": saved.frames_path, "character_art": saved.art_path, "report": report_path, "approval_status": art.approval_status}

static func _validate(manifest: Dictionary, manifest_path: String, allow_draft: bool) -> Dictionary:
	var errors := PackedStringArray()
	if manifest.get("schema") != "shinchan-character-art/v1": errors.append("Unsupported schema")
	if manifest.get("character_id") not in ["shinchan", "shiro", "action_kamen"]: errors.append("Unknown character_id")
	if String(manifest.get("revision", "")).strip_edges().is_empty(): errors.append("revision is required")
	var status := String(manifest.get("approval_status", ""))
	if status != "approved" and not (allow_draft and status == "draft_reviewed"): errors.append("Approval status is not permitted for this import mode")
	var provenance: Dictionary = _dictionary(manifest.get("provenance", {}))
	if String(provenance.get("artist", "")).strip_edges().is_empty(): errors.append("provenance.artist is required")
	if String(provenance.get("source_license", "")).strip_edges().is_empty(): errors.append("provenance.source_license is required")
	var canvas: Dictionary = _dictionary(manifest.get("canvas", {}))
	var width := int(canvas.get("frame_width", 0))
	var height := int(canvas.get("frame_height", 0))
	if width <= 0 or height <= 0: errors.append("Positive frame dimensions are required")
	if canvas.get("channels") != "RGBA8 straight alpha": errors.append("canvas.channels must be RGBA8 straight alpha")
	if manifest.get("direction_order") != DIRECTIONS: errors.append("direction_order must be e,se,s,sw,w,nw,n,ne")
	var pivot: Dictionary = _dictionary(manifest.get("pivot", {}))
	var px := float(pivot.get("x", -1)); var py := float(pivot.get("y", -1))
	if not is_finite(px) or not is_finite(py) or px < 0 or py < 0 or px > width or py > height: errors.append("pivot must lie within frame canvas")
	var scale := float(manifest.get("world_scale", 0))
	if not is_finite(scale) or scale <= 0: errors.append("world_scale must be positive")
	var animations_value: Variant = manifest.get("animations")
	if not animations_value is Array or animations_value.is_empty():
		errors.append("animations must be a non-empty array")
		return {"errors": errors, "base": "", "hashes": {}}
	var animations: Array = animations_value
	var names := {}
	var assets := {}
	var regions_by_page := {}
	for value: Variant in animations:
		if not value is Dictionary:
			errors.append("Animation entries must be objects"); continue
		var animation: Dictionary = value
		var name := String(animation.get("name", ""))
		if not _valid_id(name) or names.has(name): errors.append("Animation name malformed or duplicated: " + name)
		names[name] = true
		var action := String(animation.get("action", "")); var direction := String(animation.get("direction", ""))
		if direction not in DIRECTIONS and not direction.begins_with("turn_"): errors.append(name + ": invalid direction")
		if action in ["idle", "walk", "run"]:
			if direction not in DIRECTIONS or name != action + "_" + direction: errors.append(name + ": locomotion name/action/direction mismatch")
			if not bool(animation.get("loop", false)): errors.append(name + ": locomotion must loop")
		if action == "turn" and bool(animation.get("loop", true)): errors.append(name + ": turn must be one-shot")
		var fps := float(animation.get("fps", 0))
		if not is_finite(fps) or fps <= 0: errors.append(name + ": fps must be finite and positive")
		if not animation.get("loop") is bool: errors.append(name + ": loop must be boolean")
		var clip_value: Variant = animation.get("frames")
		if not clip_value is Array or clip_value.is_empty(): errors.append(name + ": frames must be non-empty"); continue
		var clip: Array = clip_value
		if int(animation.get("frame_count", -1)) != clip.size(): errors.append(name + ": frame_count mismatch")
		var indexes: Array[int] = []
		for frame_value: Variant in clip:
			if not frame_value is Dictionary:
				errors.append(name + ": frame descriptor must be an object"); continue
			var frame: Dictionary = frame_value
			var frame_index: Variant = frame.get("index", -1)
			if not (frame_index is int or frame_index is float) or not is_finite(float(frame_index)) or float(frame_index) != float(int(frame_index)):
				errors.append(name + ": frame index must be an integer")
			indexes.append(int(frame_index))
			if frame.has("file") == frame.has("atlas"):
				errors.append(name + ": frame must specify exactly one file or atlas"); continue
			var rel := String(frame.get("file", frame.get("atlas", ""))).replace("\\", "/")
			if not _safe_png_path(rel):
				errors.append("Asset path must be a safe relative PNG: " + rel); continue
			assets[rel] = true
			if frame.has("atlas"):
				var region_value: Variant = frame.get("region")
				if not region_value is Array or not _valid_region(region_value, width, height):
					errors.append(name + ": region must be integer [x,y,width,height] with original cell size"); continue
				if not regions_by_page.has(rel): regions_by_page[rel] = []
				var page_regions: Array = regions_by_page[rel]
				for other: Array in page_regions:
					if _overlap(region_value, other): errors.append(name + ": atlas region overlaps another cell in " + rel); break
				page_regions.append(region_value)
		indexes.sort()
		for i: int in indexes.size():
			if indexes[i] != i + 1: errors.append(name + ": frame indexes must be unique/contiguous from 1"); break
	var base := ProjectSettings.globalize_path(manifest_path).get_base_dir()
	var actual_hashes := {}
	var sorted_asset_paths: Array = assets.keys()
	sorted_asset_paths.sort()
	for rel: String in sorted_asset_paths:
		var path := base.path_join(rel)
		if not FileAccess.file_exists(path): errors.append("Asset file missing: " + rel); continue
		var image := Image.new()
		if image.load(path) != OK: errors.append("Cannot decode PNG: " + rel); continue
		if image.get_format() != Image.FORMAT_RGBA8: errors.append("PNG must be RGBA8 with alpha: " + rel)
		if regions_by_page.has(rel):
			for region: Array in regions_by_page[rel]:
				if region[0] + region[2] > image.get_width() or region[1] + region[3] > image.get_height(): errors.append("Atlas region outside page: " + rel)
		else:
			if image.get_size() != Vector2i(width, height): errors.append("Standalone frame dimensions differ from canvas: " + rel)
		actual_hashes[rel] = _sha256(path)
	var hashes_value: Variant = manifest.get("sha256", {})
	var hashes: Dictionary = _dictionary(hashes_value)
	if manifest.has("sha256") and not hashes_value is Dictionary: errors.append("sha256 must be an object")
	if status == "approved":
		for rel: String in assets:
			if not hashes.has(rel): errors.append("Approved manifest must hash every runtime asset: " + rel)
	for key: Variant in hashes:
		var rel := String(key); var digest := String(hashes[key])
		if not assets.has(rel): errors.append("Hash references undeclared asset: " + rel)
		elif not _valid_digest(digest): errors.append("Malformed lowercase SHA-256 for " + rel)
		elif actual_hashes.has(rel) and actual_hashes[rel] != digest: errors.append("SHA-256 mismatch: " + rel)
	return {"errors": errors, "base": base, "hashes": actual_hashes}

static func _build_frames(manifest: Dictionary, base: String, texture_dir: String, hashes: Dictionary) -> SpriteFrames:
	# Immutable external import products keep previous bundles valid when source PNGs change.
	texture_dir = ProjectSettings.localize_path(ProjectSettings.globalize_path(texture_dir))
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(texture_dir)) != OK:
		return null
	var textures := {}
	var result := SpriteFrames.new()
	result.remove_animation("default")
	var animations: Array = manifest.animations.duplicate(true)
	animations.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a.name) < String(b.name))
	for animation: Dictionary in animations:
		var name := String(animation.name)
		result.add_animation(name)
		result.set_animation_speed(name, float(animation.fps))
		result.set_animation_loop(name, bool(animation.loop))
		var ordered: Array = animation.frames.duplicate(true)
		ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.index) < int(b.index))
		for frame: Dictionary in ordered:
			var rel := String(frame.get("file", frame.get("atlas", ""))).replace("\\", "/")
			var digest: String = hashes[rel]
			if not textures.has(digest):
				var path := texture_dir.path_join(digest + "_lossless_v1.res")
				if not FileAccess.file_exists(path):
					var image := Image.new()
					if image.load(base.path_join(rel)) != OK: return null
					var compressed := ImageTexture.create_from_image(image)
					var staged := path + ".tmp.res"
					if ResourceSaver.save(compressed, staged, ResourceSaver.FLAG_COMPRESS) != OK: return null
					if DirAccess.rename_absolute(ProjectSettings.globalize_path(staged), ProjectSettings.globalize_path(path)) != OK:
						_remove(staged)
						return null
				var external := ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_REUSE)
				if not external is Texture2D: return null
				textures[digest] = external
			var texture: Texture2D = textures[digest]
			if frame.has("file"):
				result.add_frame(name, texture)
			else:
				var atlas := AtlasTexture.new(); atlas.atlas = texture
				var region: Array = frame.region
				atlas.region = Rect2i(int(region[0]), int(region[1]), int(region[2]), int(region[3]))
				result.add_frame(name, atlas)
	return result

static func _save_bundle(art: Resource, frames: SpriteFrames, directory: String, id: String, report_contents: String) -> Dictionary:
	if DirAccess.make_dir_recursive_absolute(directory) != OK: return _failure("Cannot create output directory")
	var frame_path := directory.path_join(id + "_frames.tres")
	var art_path := directory.path_join(id + "_art.tres")
	var report_path := directory.path_join(id + "_import_report.json")
	var finals: Array[String] = [frame_path, art_path, report_path]
	var temps: Array[String] = [frame_path + ".import_tmp.tres", art_path + ".import_tmp.tres", report_path + ".import_tmp"]
	var backups: Array[String] = [frame_path + ".import_backup.tres", art_path + ".import_backup.tres", report_path + ".import_backup"]
	for path: String in finals:
		if DirAccess.dir_exists_absolute(path): return _failure("Output path is occupied by a directory: " + path)
	for path: String in temps + backups: _remove(path)
	var err := ResourceSaver.save(frames, temps[0])
	if err == OK: err = _canonicalize_ids(temps[0])
	if err != OK: return _failure("Could not stage SpriteFrames: " + error_string(err))
	frames.resource_path = frame_path; art.frames = frames
	err = ResourceSaver.save(art, temps[1])
	if err == OK: err = _canonicalize_ids(temps[1])
	if err != OK:
		for path: String in temps: _remove(path)
		return _failure("Could not stage CharacterArt: " + error_string(err))
	var report_file := FileAccess.open(temps[2], FileAccess.WRITE)
	if report_file == null:
		for path: String in temps: _remove(path)
		return _failure("Could not stage import report: " + error_string(FileAccess.get_open_error()))
	report_file.store_string(report_contents); report_file.flush(); err = report_file.get_error(); report_file.close()
	if err != OK:
		for path: String in temps: _remove(path)
		return _failure("Could not stage import report: " + error_string(err))
	var backed_up: Array[int] = []
	for index: int in finals.size():
		if FileAccess.file_exists(finals[index]):
			err = DirAccess.rename_absolute(finals[index], backups[index])
			if err != OK:
				for saved_index: int in backed_up: DirAccess.rename_absolute(backups[saved_index], finals[saved_index])
				for path: String in temps: _remove(path)
				return _failure("Could not preserve existing import output bundle")
			backed_up.append(index)
	var promoted: Array[int] = []
	for index: int in finals.size():
		err = DirAccess.rename_absolute(temps[index], finals[index])
		if err != OK: break
		promoted.append(index)
	if err != OK:
		for index: int in promoted: _remove(finals[index])
		for index: int in backed_up: DirAccess.rename_absolute(backups[index], finals[index])
		for path: String in temps: _remove(path)
		return _failure("Output promotion failed; previous bundle restored")
	for path: String in backups: _remove(path)
	return {"ok": true, "directory": directory, "frames_path": frame_path, "art_path": art_path, "report_path": report_path}

static func _canonicalize_ids(path: String) -> Error:
	var contents := FileAccess.get_file_as_string(path)
	var pattern := RegEx.new()
	pattern.compile('[ \\t]id="([^"]+)"')
	var number := 0
	for found in pattern.search_all(contents):
		number += 1
		var old := found.get_string(1)
		var stable := "resource_%04d" % number
		contents = contents.replace('id="' + old + '"', 'id="' + stable + '"')
		contents = contents.replace('ExtResource("' + old + '")', 'ExtResource("' + stable + '")')
		contents = contents.replace('SubResource("' + old + '")', 'SubResource("' + stable + '")')
	var output := FileAccess.open(path, FileAccess.WRITE)
	if output == null: return FileAccess.get_open_error()
	output.store_string(contents)
	output.flush()
	return output.get_error()

static func _safe_png_path(path: String) -> bool:
	if path.is_empty() or path.begins_with("/") or path.contains(":") or not path.to_lower().ends_with(".png"): return false
	for part: String in path.split("/"):
		if part.is_empty() or part == "." or part == "..": return false
	return true

static func _valid_region(region: Array, width: int, height: int) -> bool:
	if region.size() != 4: return false
	for value: Variant in region:
		if not (value is int or value is float) or not is_finite(float(value)) or float(value) != float(int(value)): return false
	return int(region[0]) >= 0 and int(region[1]) >= 0 and int(region[2]) == width and int(region[3]) == height

static func _overlap(a: Array, b: Array) -> bool:
	return a[0] < b[0] + b[2] and b[0] < a[0] + a[2] and a[1] < b[1] + b[3] and b[1] < a[1] + a[3]

static func _valid_id(value: String) -> bool:
	if value.is_empty(): return false
	for i: int in value.length():
		var c := value.unicode_at(i)
		if not ((c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95): return false
	return true

static func _valid_digest(value: String) -> bool:
	if value.length() != 64: return false
	for i: int in value.length():
		var c := value.unicode_at(i)
		if not ((c >= 48 and c <= 57) or (c >= 97 and c <= 102)): return false
	return true

static func _sha256(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return ""
	var hash := HashingContext.new()
	if hash.start(HashingContext.HASH_SHA256) != OK: return ""
	hash.update(file.get_buffer(file.get_length()))
	return hash.finish().hex_encode()

static func _sorted_names(animations: Array) -> Array[String]:
	var result: Array[String] = []
	for animation: Dictionary in animations: result.append(String(animation.name))
	result.sort(); return result

static func _dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}

static func _remove(path: String) -> void:
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)

static func _failure(message: String) -> Dictionary:
	return {"ok": false, "errors": [message]}
