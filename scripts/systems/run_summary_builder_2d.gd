class_name RunSummaryBuilder2D
extends RefCounted


func build(reason: StringName, refs: Dictionary, context: Dictionary) -> Dictionary:
	var reward: Node = refs.get("reward")
	var progression: Node = refs.get("progression")
	var run_state: Node = refs.get("run_state")
	var route_segment: Node = refs.get("route_segment")
	var run_loot: Node = refs.get("run_loot")
	var upgrade_system: Node = refs.get("upgrade_system")
	var mission_system: Node = refs.get("mission_system")
	var catalog: Resource = refs.get("catalog")
	var selected_player_variant: Resource = context.get("selected_player_variant")
	var selected_route_map: Resource = context.get("selected_route_map")
	var skill_tree_ids: Array[StringName] = context.get("skill_tree_ids", [])
	return {
		"reason": String(reason),
		"score": reward.score if reward != null else 0.0,
		"best_score": progression.best_score if progression != null and "best_score" in progression else 0,
		"previous_best_score": progression.best_score if progression != null and "best_score" in progression else 0,
		"new_best_score": false,
		"coins": reward.coins if reward != null else 0,
		"settlement_coins": _settlement_coins(reward, progression),
		"wallet": progression.currency if progression != null and "currency" in progression else 0,
		"survival_time": run_state.survival_time if run_state != null else 0.0,
		"distance_meters": run_state.distance_meters if run_state != null and "distance_meters" in run_state else 0.0,
		"route_segment": route_segment.get_current_segment_state() if route_segment != null and route_segment.has_method("get_current_segment_state") else {},
		"route_loot": run_loot.get_run_loot_summary() if run_loot != null and run_loot.has_method("get_run_loot_summary") else {},
		"time_left": run_state.time_left if run_state != null else 0.0,
		"upgrade_level": upgrade_system.level if upgrade_system != null and "level" in upgrade_system else 0,
		"upgrade_count": upgrade_system.acquired_ids.size() if upgrade_system != null and "acquired_ids" in upgrade_system else 0,
		"best_combo": reward.best_combo_stacks if reward != null and "best_combo_stacks" in reward else reward.combo_stacks if reward != null else 0,
		"run_stats": reward.get_run_stats() if reward != null and reward.has_method("get_run_stats") else {},
		"upgrades": _acquired_upgrade_labels(upgrade_system, catalog),
		"missions_completed": mission_system.get_completed_count() if mission_system != null and mission_system.has_method("get_completed_count") else 0,
		"selected_player_variant_id": String(_resource_property(selected_player_variant, &"id", "")),
		"selected_route_map_id": String(_resource_property(selected_route_map, &"id", "")),
		"selected_route_map_name": String(_resource_property(selected_route_map, &"display_name", "")),
		"skill_tree_ids": _string_name_array_to_strings(skill_tree_ids),
	}


func _settlement_coins(reward: Node, progression: Node) -> int:
	if reward == null:
		return 0
	var multiplier := 1.0
	if progression != null and progression.has_method("get_settlement_coin_multiplier"):
		multiplier = progression.get_settlement_coin_multiplier()
	return int(round(float(reward.coins) * multiplier))


func _acquired_upgrade_labels(upgrade_system: Node, catalog: Resource) -> Array[String]:
	var result: Array[String] = []
	if upgrade_system == null or not ("acquired_ids" in upgrade_system):
		return result
	for upgrade_id in upgrade_system.acquired_ids:
		var upgrade := _upgrade_by_id(StringName(upgrade_id), catalog)
		if upgrade == null:
			result.append(String(upgrade_id))
			continue
		var display_name := String(_resource_property(upgrade, &"display_name", String(upgrade_id)))
		var tree_name := String(_resource_property(upgrade, &"tree_display_name", ""))
		var label := display_name
		if tree_name != "":
			label = "%s / %s" % [tree_name, display_name]
		result.append(label)
	return result


func _upgrade_by_id(upgrade_id: StringName, catalog: Resource) -> Resource:
	if catalog == null:
		return null
	var upgrades = catalog.get(&"upgrades")
	if not (upgrades is Array):
		return null
	for upgrade in upgrades:
		if upgrade != null and _resource_property(upgrade, &"id", &"") == upgrade_id:
			return upgrade
	return null


func _string_name_array_to_strings(values: Array[StringName]) -> Array[String]:
	var result: Array[String] = []
	for value in values:
		result.append(String(value))
	return result


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
