class_name ResourceUtil
extends RefCounted

static func load_tres_dir(dir_path: String) -> Array:
	var result: Array = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_warning("ResourceUtil: Cannot open %s" % dir_path)
		return result
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".tres"):
			var resource := load(dir_path.path_join(file_name))
			if resource != null:
				result.append(resource)
		file_name = dir.get_next()
	dir.list_dir_end()
	return result