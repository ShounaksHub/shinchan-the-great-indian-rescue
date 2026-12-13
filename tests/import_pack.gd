extends SceneTree
func _initialize() -> void:
	var pack := PCKPacker.new()
	var path := "res://evidence/import-benchmark/shinchan/shinchan_frames.tres"
	var pending: Array[String] = [path]
	var seen := {}
	assert(pack.pck_start("res://evidence/import-benchmark.pck") == OK)
	while not pending.is_empty():
		var item: String = pending.pop_back()
		if seen.has(item): continue
		seen[item] = true
		assert(pack.add_file(item, item) == OK)
		for dependency in ResourceLoader.get_dependencies(item):
			pending.append(String(dependency).split("::")[-1])
	assert(pack.add_file("res://project.godot", "res://project.godot") == OK)
	assert(pack.add_file("res://tests/import_pack_load.gd", "res://tests/import_pack_load.gd") == OK)
	assert(pack.flush() == OK)
	print("Packed external dependency count ", seen.size())
	quit()
