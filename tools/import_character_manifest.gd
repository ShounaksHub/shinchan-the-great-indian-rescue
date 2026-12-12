extends SceneTree
const Importer = preload("res://scripts/actors/character_manifest_importer.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Usage: godot --headless --path . --script res://tools/import_character_manifest.gd -- <manifest.json> <output-dir> [--preview-draft]")
		quit(2)
		return
	var result := Importer.import_manifest(args[0], args[1], "--preview-draft" in args)
	if not result.ok:
		printerr("IMPORT FAILED: " + JSON.stringify(result.errors))
		quit(1)
		return
	print("IMPORT OK: " + JSON.stringify(result))
	quit(0)
