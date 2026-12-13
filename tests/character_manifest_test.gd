extends SceneTree
const Importer = preload("res://scripts/actors/character_manifest_importer.gd")
const Art = preload("res://scripts/actors/character_art.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, label: String) -> void:
	checks += 1
	if value: print("PASS: " + label)
	else:
		failures += 1
		printerr("FAIL: " + label)

func run() -> void:
	var root_path := ProjectSettings.globalize_path("res://.tools/manifest_import_test")
	DirAccess.make_dir_recursive_absolute(root_path.path_join("input"))
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.2, 0.4, 0.8, 1.0))
	var single_path := root_path.path_join("input/frame.png")
	image.save_png(single_path)
	var atlas := Image.create(16, 8, false, Image.FORMAT_RGBA8)
	atlas.blit_rect(image, Rect2i(0, 0, 8, 8), Vector2i.ZERO)
	atlas.blit_rect(image, Rect2i(0, 0, 8, 8), Vector2i(8, 0))
	var atlas_path := root_path.path_join("input/page.png")
	atlas.save_png(atlas_path)
	var manifest_path := root_path.path_join("input/manifest.json")
	_write_manifest(manifest_path)
	var blocked := Importer.import_manifest(manifest_path, root_path.path_join("blocked"), false)
	check(not blocked.ok, "draft manifest is rejected for production import")
	var first := Importer.import_manifest(manifest_path, root_path.path_join("preview"), true)
	check(first.ok, "draft manifest imports in preview mode")
	if first.ok:
		var generated: SpriteFrames = load(first.sprite_frames)
		check(Array(generated.get_animation_names()) == ["idle_s", "walk_s"], "animation names have deterministic lexical order")
		check(generated.get_frame_count("walk_s") == 2 and generated.get_animation_speed("walk_s") == 12.0, "frame count and timing preserved")
		check(generated.get_frame_texture("idle_s", 0).get_size() == Vector2(8, 8), "atlas region imports at original cell dimensions")
		check(generated.get_frame_texture("walk_s", 0).get_image().get_data() == image.get_data(), "individual PNG pixels preserved")
		var art: Resource = load(first.character_art)
		check(art.approval_status == "draft_reviewed" and not art.validate(true).is_empty(), "preview resource remains unapproved for production")
		check(art.frames != null and Array(art.frames.get_animation_names()) == ["idle_s", "walk_s"], "CharacterArt references the promoted SpriteFrames resource")
	var frame_bytes_before := FileAccess.get_file_as_bytes(first.sprite_frames) if first.ok else PackedByteArray()
	if first.ok:
		var text := FileAccess.get_file_as_string(first.sprite_frames)
		check(not text.contains("PackedByteArray") and text.contains("ext_resource"), "SpriteFrames stores external textures without pixel buffers")
		var cached: SpriteFrames = load(first.sprite_frames)
		check(cached.get_frame_texture("idle_s", 0).atlas == cached.get_frame_texture("walk_s", 1).atlas, "atlas regions share one external texture")
	var second := Importer.import_manifest(manifest_path, root_path.path_join("preview"), true)
	check(second.ok and FileAccess.get_file_as_bytes(second.sprite_frames) == frame_bytes_before, "SpriteFrames serialization is byte deterministic")
	check(second.ok and first.animation_names == second.animation_names, "repeated import has deterministic animation order")
	if first.ok and second.ok:
		var first_report := FileAccess.open(first.report, FileAccess.READ).get_as_text()
		var second_report := FileAccess.open(second.report, FileAccess.READ).get_as_text()
		check(first_report == second_report, "repeated import writes byte-identical report")
		var relocated := Importer.import_manifest(manifest_path, root_path.path_join("preview_copy"), true)
		check(relocated.ok and FileAccess.open(relocated.report, FileAccess.READ).get_as_text() == first_report, "report remains byte-identical across output directories")
		var prior_resource_hash := _sha256(first.sprite_frames)
		var invalid_before := _read_manifest(manifest_path)
		invalid_before.animations[0].frames[0].index = 3
		_write_data(manifest_path, invalid_before)
		var rejected_overwrite := Importer.import_manifest(manifest_path, root_path.path_join("preview"), true)
		check(not rejected_overwrite.ok and _sha256(first.sprite_frames) == prior_resource_hash, "invalid manifest leaves last good resource untouched")
		_write_manifest(manifest_path)
		var reordered := _read_manifest(manifest_path)
		reordered.animations.reverse()
		_write_data(manifest_path, reordered)
		var reordered_import := Importer.import_manifest(manifest_path, root_path.path_join("preview"), true)
		check(reordered_import.ok and FileAccess.get_file_as_string(reordered_import.report) == first_report, "JSON animation order does not change resource report")
	var invalid_text := FileAccess.open(manifest_path, FileAccess.READ).get_as_text().replace("\"index\": 2", "\"index\": 3")
	var bad_file := FileAccess.open(manifest_path, FileAccess.WRITE)
	bad_file.store_string(invalid_text)
	bad_file.close()
	var bad := Importer.import_manifest(manifest_path, root_path.path_join("bad"), true)
	check(not bad.ok, "non-contiguous indexes are rejected")
	var overlap_data := _read_manifest(manifest_path)
	overlap_data.animations[1].frames[0].region = [8, 0, 8, 8]
	_write_data(manifest_path, overlap_data)
	check(not Importer.import_manifest(manifest_path, root_path.path_join("overlap"), true).ok, "overlapping atlas cells are rejected")
	var traversal_data := _read_manifest(manifest_path)
	traversal_data.animations[0].frames[0].file = "../frame.png"
	_write_data(manifest_path, traversal_data)
	check(not Importer.import_manifest(manifest_path, root_path.path_join("traversal"), true).ok, "parent traversal asset paths are rejected")
	var hash_data := _read_manifest(manifest_path)
	hash_data.sha256 = {"frame.png": "0".repeat(64)}
	_write_data(manifest_path, hash_data)
	check(not Importer.import_manifest(manifest_path, root_path.path_join("hash"), true).ok, "declared SHA-256 mismatches are rejected")
	var approved_data := _read_manifest(manifest_path)
	approved_data.approval_status = "approved"
	approved_data.animations.clear()
	for state: String in ["idle", "walk", "run"]:
		for direction: String in Importer.DIRECTIONS:
			approved_data.animations.append({"name": state + "_" + direction, "action": state, "direction": direction, "frame_count": 1, "fps": 8, "loop": true, "frames": [{"index": 1, "file": "frame.png"}]})
	approved_data.sha256 = {"frame.png": _sha256(single_path)}
	_write_data(manifest_path, approved_data)
	var production := Importer.import_manifest(manifest_path, root_path.path_join("production"), false)
	check(production.ok, "approved manifest with hashed locomotion imports for production")
	if production.ok:
		var production_art: Resource = load(production.character_art)
		check(production_art.approval_status == "approved" and production_art.validate(true).is_empty(), "approved production resources pass production validator")
		var missing_locomotion := _read_manifest(manifest_path)
		missing_locomotion.animations.pop_back()
		_write_data(manifest_path, missing_locomotion)
		check(not Importer.import_manifest(manifest_path, root_path.path_join("missing_locomotion"), false).ok, "approved production manifest missing a locomotion direction is rejected")
		_write_data(manifest_path, approved_data)
		var rollback_dir := root_path.path_join("rollback_" + str(Time.get_ticks_usec()))
		var rollback_first := Importer.import_manifest(manifest_path, rollback_dir, false)
		check(rollback_first.ok, "rollback fixture imports its initial known-good bundle")
		if rollback_first.ok:
			var known_good_hash := _sha256(rollback_first.sprite_frames)
			var report_path: String = rollback_dir.path_join("shinchan/shinchan_import_report.json")
			DirAccess.remove_absolute(report_path)
			DirAccess.make_dir_recursive_absolute(report_path)
			var promotion_failure := Importer.import_manifest(manifest_path, rollback_dir, false)
			check(not promotion_failure.ok and _sha256(rollback_first.sprite_frames) == known_good_hash and DirAccess.dir_exists_absolute(report_path), "output path collision fails closed and preserves prior resources")
	var rgb_image := Image.create(8, 8, false, Image.FORMAT_RGB8)
	rgb_image.fill(Color(0.3, 0.2, 0.1))
	rgb_image.save_png(root_path.path_join("input/rgb.png"))
	var rgb_data := _read_manifest(manifest_path)
	rgb_data.approval_status = "draft_reviewed"
	rgb_data.animations[0].frames[0].file = "rgb.png"
	_write_data(manifest_path, rgb_data)
	check(not Importer.import_manifest(manifest_path, root_path.path_join("rgb"), true).ok, "RGB PNG without alpha is rejected")
	var bad_json := FileAccess.open(manifest_path, FileAccess.WRITE)
	bad_json.store_string("{not json")
	bad_json.close()
	check(not Importer.import_manifest(manifest_path, root_path.path_join("syntax"), true).ok, "malformed JSON is rejected cleanly")
	print("RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _write_manifest(path: String) -> void:
	_write_data(path, {
		"schema": "shinchan-character-art/v1", "character_id": "shinchan", "revision": "test",
		"approval_status": "draft_reviewed", "provenance": {"artist": "Synthetic test fixture", "source_license": "test only"},
		"canvas": {"frame_width": 8, "frame_height": 8, "channels": "RGBA8 straight alpha"},
		"pivot": {"x": 4, "y": 7}, "world_scale": 0.5,
		"direction_order": Importer.DIRECTIONS,
		"animations": [
			{"name": "walk_s", "action": "walk", "direction": "s", "frame_count": 2, "fps": 12, "loop": true,
				"frames": [{"index": 2, "atlas": "page.png", "region": [8, 0, 8, 8]}, {"index": 1, "file": "frame.png"}]},
			{"name": "idle_s", "action": "idle", "direction": "s", "frame_count": 1, "fps": 6, "loop": true,
				"frames": [{"index": 1, "atlas": "page.png", "region": [0, 0, 8, 8]}]}
		]
	})

func _read_manifest(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	return JSON.parse_string(file.get_as_text())

func _write_data(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "  "))
	file.close()

func _sha256(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(file.get_buffer(file.get_length()))
	return hashing.finish().hex_encode()
