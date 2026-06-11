class_name LoadoutResolver2D
extends RefCounted


func resolve(catalog: Resource, progression: Node, progression_config: Resource = null) -> Dictionary:
	var result := {
		"run_modifiers": {},
		"player_variant": null,
		"route_map": null,
		"skill_tree_ids": [],
	}
	if progression == null:
		return result
	if progression.has_method("configure"):
		if progression_config != null:
			progression.configure(catalog, progression_config)
		else:
			progression.configure(catalog)
	if progression.has_method("build_run_modifiers"):
		result["run_modifiers"] = progression.build_run_modifiers()
	if progression.has_method("get_selected_player_variant"):
		result["player_variant"] = progression.get_selected_player_variant()
	if progression.has_method("get_selected_route_map"):
		result["route_map"] = progression.get_selected_route_map()
	return result
