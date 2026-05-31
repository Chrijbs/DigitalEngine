class_name LoadoutResolver2D
extends RefCounted

const FALLBACK_SKILL_TREE_IDS: Array[StringName] = [&"slow", &"burst"]


func resolve(catalog: Resource, progression: Node, progression_config: Resource = null) -> Dictionary:
	var result := {
		"run_modifiers": {},
		"player_variant": null,
		"skill_tree_ids": [],
	}
	if progression == null:
		result["skill_tree_ids"] = FALLBACK_SKILL_TREE_IDS.duplicate()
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
	if progression.has_method("get_equipped_skill_tree_ids"):
		var tree_ids: Array[StringName] = []
		for id in progression.get_equipped_skill_tree_ids():
			tree_ids.append(StringName(id))
		result["skill_tree_ids"] = tree_ids
	if result["skill_tree_ids"].is_empty():
		result["skill_tree_ids"] = FALLBACK_SKILL_TREE_IDS.duplicate()
	return result
