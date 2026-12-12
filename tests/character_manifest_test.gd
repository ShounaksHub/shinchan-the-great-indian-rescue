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
	if not first.ok: print("Import diagnostics: ", first.errors)
	check(first.ok, "draft manifest imports in preview mode")
	if first.ok:
		var generated: SpriteFrames = load(first.sprite_frames)
		check(Array(generated.get_animation_names()) == ["idle_s", "walk_s"], "animation names have deterministic lexical order")
		check(generated.get_frame_count("walk_s") == 2 and generated.get_animation_speed("walk_s") == 12.0, "frame count and timing preserved")
		check(generated.get_frame_texture("idle_s", 0).get_size() == Vector2(8, 8), "atlas region imports at original cell dimensions")
		check(generated.get_frame_texture("walk_s", 0).get_image().get_data() == image.get_data(), "individual PNG pixels preserved")
		var art: Resource = load(first.character_art)
		check(art.approval_status == "draft_reviewed" and not art.validate(true).is_empty(), "preview resource remains unapproved for production")
	var second := Importer.import_manifest(manifest_path, root_path.path_join("preview"), true)
	check(second.ok and first.animation_names == second.animation_names, "repeated import has deterministic manifest order")
	var invalid_text := FileAccess.open(manifest_path, FileAccess.READ).get_as_text().replace("\"index\": 2", "\"index\": 3")
	var bad_file := FileAccess.open(manifest_path, FileAccess.WRITE)
	bad_file.store_string(invalid_text)
	bad_file.close()
	var bad := Importer.import_manifest(manifest_path, root_path.path_join("bad"), true)
	check(not bad.ok, "non-contiguous indexes are rejected")
	print("RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _write_manifest(path: String) -> void:
	var data := {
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
	}
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "  "))
	file.close()
