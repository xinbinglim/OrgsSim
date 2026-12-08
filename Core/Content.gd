extends Node

func load_folder(path: String) -> Array:
	var items := []
	for file in DirAccess.get_files_at(path):
		var clean := file.trim_suffix(".remap")
		if clean.ends_with(".tres"):
			items.append(load(path.path_join(clean)))
	return items
