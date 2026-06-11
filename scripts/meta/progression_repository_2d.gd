class_name ProgressionRepository2D
extends Node

signal changed()

@export var progression_config: Resource = preload("res://data/config/meta_progression_default.tres")
@export_range(0, 3, 1) var save_slot_index := 0

var catalog: Resource
var mission_config: Resource
var currency := 0
var best_score := 0
var tutorial_completed := false
var unlocked_module_ids: PackedStringArray = []
var owned_player_variant_ids: PackedStringArray = ["standard"]
var selected_player_variant_id := "standard"
var selected_route_map_id := ""
var unlocked_route_map_ids: PackedStringArray = []
var unlocked_skill_tree_ids: PackedStringArray = []
var equipped_skill_tree_ids: PackedStringArray = []
var unlocked_skill_tree_slot_count := 0
var permanent_upgrade_levels := {}
var active_mission_ids: PackedStringArray = []
var mission_progress := {}
var pilot_xp := 0
var facility_levels := {}
var player_variant_mastery := {}
var skill_tree_mastery := {}
var meta_goal_progress := {}
var completed_meta_goal_ids: PackedStringArray = []
var resource_inventory := {}
var last_meta_gains := {}
var pending_hub_returns := {}
var onboarding_hub_guidance_pending := false
var onboarding_hub_guidance_completed := false


func configure(p_catalog: Resource, p_progression_config: Resource = null) -> void:
	catalog = p_catalog
	if p_progression_config != null:
		progression_config = p_progression_config
	mission_config = _mission_config()
	if unlocked_skill_tree_slot_count <= 0:
		unlocked_skill_tree_slot_count = _default_skill_tree_slots()
	load_state()
	_apply_catalog_defaults()


func set_save_slot(slot_index: int) -> void:
	save_slot_index = clampi(slot_index, 1, SaveSlotManager2D.SLOT_COUNT)


func load_state() -> void:
	var config_file := ConfigFile.new()
	if config_file.load(_save_path()) != OK:
		return
	currency = int(config_file.get_value("progression", "currency", currency))
	best_score = int(config_file.get_value("progression", "best_score", best_score))
	tutorial_completed = bool(config_file.get_value("progression", "tutorial_completed", tutorial_completed))
	unlocked_module_ids = _to_packed(config_file.get_value("progression", "unlocked_module_ids", unlocked_module_ids))
	owned_player_variant_ids = _to_packed(config_file.get_value("progression", "owned_player_variant_ids", owned_player_variant_ids))
	selected_player_variant_id = String(config_file.get_value("progression", "selected_player_variant_id", selected_player_variant_id))
	selected_route_map_id = String(config_file.get_value("progression", "selected_route_map_id", selected_route_map_id))
	unlocked_route_map_ids = _to_packed(config_file.get_value("progression", "unlocked_route_map_ids", unlocked_route_map_ids))
	unlocked_skill_tree_ids = _to_packed(config_file.get_value("progression", "unlocked_skill_tree_ids", unlocked_skill_tree_ids))
	equipped_skill_tree_ids = _to_packed(config_file.get_value("progression", "equipped_skill_tree_ids", equipped_skill_tree_ids))
	unlocked_skill_tree_slot_count = int(config_file.get_value("progression", "unlocked_skill_tree_slot_count", unlocked_skill_tree_slot_count))
	permanent_upgrade_levels = config_file.get_value("progression", "permanent_upgrade_levels", permanent_upgrade_levels)
	if not (permanent_upgrade_levels is Dictionary):
		permanent_upgrade_levels = {}
	active_mission_ids = _to_packed(config_file.get_value("progression", "active_mission_ids", active_mission_ids))
	mission_progress = config_file.get_value("progression", "mission_progress", mission_progress)
	if not (mission_progress is Dictionary):
		mission_progress = {}
	pilot_xp = int(config_file.get_value("meta_hub", "pilot_xp", pilot_xp))
	facility_levels = config_file.get_value("meta_hub", "facility_levels", facility_levels)
	if not (facility_levels is Dictionary):
		facility_levels = {}
	player_variant_mastery = config_file.get_value("meta_hub", "player_variant_mastery", player_variant_mastery)
	if not (player_variant_mastery is Dictionary):
		player_variant_mastery = {}
	skill_tree_mastery = config_file.get_value("meta_hub", "skill_tree_mastery", skill_tree_mastery)
	if not (skill_tree_mastery is Dictionary):
		skill_tree_mastery = {}
	meta_goal_progress = config_file.get_value("meta_hub", "meta_goal_progress", meta_goal_progress)
	if not (meta_goal_progress is Dictionary):
		meta_goal_progress = {}
	completed_meta_goal_ids = _to_packed(config_file.get_value("meta_hub", "completed_meta_goal_ids", completed_meta_goal_ids))
	resource_inventory = config_file.get_value("meta_hub", "resource_inventory", resource_inventory)
	if not (resource_inventory is Dictionary):
		resource_inventory = {}
	last_meta_gains = config_file.get_value("meta_hub", "last_meta_gains", last_meta_gains)
	if not (last_meta_gains is Dictionary):
		last_meta_gains = {}
	pending_hub_returns = config_file.get_value("meta_hub", "pending_hub_returns", pending_hub_returns)
	if not (pending_hub_returns is Dictionary):
		pending_hub_returns = {}
	onboarding_hub_guidance_pending = bool(config_file.get_value("meta_hub", "onboarding_hub_guidance_pending", onboarding_hub_guidance_pending))
	onboarding_hub_guidance_completed = bool(config_file.get_value("meta_hub", "onboarding_hub_guidance_completed", onboarding_hub_guidance_completed))


func save_state() -> void:
	var config_file := ConfigFile.new()
	config_file.set_value("progression", "currency", currency)
	config_file.set_value("progression", "best_score", best_score)
	config_file.set_value("progression", "tutorial_completed", tutorial_completed)
	config_file.set_value("progression", "unlocked_module_ids", unlocked_module_ids)
	config_file.set_value("progression", "owned_player_variant_ids", owned_player_variant_ids)
	config_file.set_value("progression", "selected_player_variant_id", selected_player_variant_id)
	config_file.set_value("progression", "selected_route_map_id", selected_route_map_id)
	config_file.set_value("progression", "unlocked_route_map_ids", unlocked_route_map_ids)
	config_file.set_value("progression", "unlocked_skill_tree_ids", unlocked_skill_tree_ids)
	config_file.set_value("progression", "equipped_skill_tree_ids", equipped_skill_tree_ids)
	config_file.set_value("progression", "unlocked_skill_tree_slot_count", unlocked_skill_tree_slot_count)
	config_file.set_value("progression", "permanent_upgrade_levels", permanent_upgrade_levels)
	config_file.set_value("progression", "active_mission_ids", active_mission_ids)
	config_file.set_value("progression", "mission_progress", mission_progress)
	config_file.set_value("meta_hub", "pilot_xp", pilot_xp)
	config_file.set_value("meta_hub", "facility_levels", facility_levels)
	config_file.set_value("meta_hub", "player_variant_mastery", player_variant_mastery)
	config_file.set_value("meta_hub", "skill_tree_mastery", skill_tree_mastery)
	config_file.set_value("meta_hub", "meta_goal_progress", meta_goal_progress)
	config_file.set_value("meta_hub", "completed_meta_goal_ids", completed_meta_goal_ids)
	config_file.set_value("meta_hub", "resource_inventory", resource_inventory)
	config_file.set_value("meta_hub", "last_meta_gains", last_meta_gains)
	config_file.set_value("meta_hub", "pending_hub_returns", pending_hub_returns)
	config_file.set_value("meta_hub", "onboarding_hub_guidance_pending", onboarding_hub_guidance_pending)
	config_file.set_value("meta_hub", "onboarding_hub_guidance_completed", onboarding_hub_guidance_completed)
	config_file.set_value("meta", "updated_at_unix", Time.get_unix_time_from_system())
	config_file.save(_save_path())
	changed.emit()


func reset_to_new_save() -> void:
	currency = 0
	best_score = 0
	tutorial_completed = false
	unlocked_module_ids = PackedStringArray()
	owned_player_variant_ids = PackedStringArray(["standard"])
	selected_player_variant_id = "standard"
	selected_route_map_id = ""
	unlocked_route_map_ids = PackedStringArray()
	unlocked_skill_tree_ids = PackedStringArray()
	equipped_skill_tree_ids = PackedStringArray()
	unlocked_skill_tree_slot_count = _default_skill_tree_slots()
	permanent_upgrade_levels = {}
	active_mission_ids = PackedStringArray()
	mission_progress = {}
	pilot_xp = 0
	facility_levels = {}
	player_variant_mastery = {}
	skill_tree_mastery = {}
	meta_goal_progress = {}
	completed_meta_goal_ids = PackedStringArray()
	resource_inventory = {}
	last_meta_gains = {}
	pending_hub_returns = {}
	onboarding_hub_guidance_pending = false
	onboarding_hub_guidance_completed = false
	_apply_catalog_defaults()
	save_state()


func mark_tutorial_completed() -> void:
	if tutorial_completed:
		return
	tutorial_completed = true
	save_state()


func mark_onboarding_hub_guidance_pending() -> void:
	if onboarding_hub_guidance_pending:
		return
	onboarding_hub_guidance_pending = true
	save_state()


func complete_onboarding_hub_guidance() -> void:
	if not onboarding_hub_guidance_pending:
		return
	onboarding_hub_guidance_pending = false
	onboarding_hub_guidance_completed = true
	save_state()


func is_onboarding_hub_guidance_pending() -> bool:
	return onboarding_hub_guidance_pending


func is_onboarding_hub_guidance_completed() -> bool:
	return onboarding_hub_guidance_completed


func record_run(score: int, coins: int, summary := {}) -> Dictionary:
	var adjusted_coins := int(round(float(maxi(0, coins)) * get_settlement_coin_multiplier()))
	currency += adjusted_coins
	best_score = maxi(best_score, score)
	var summary_data: Dictionary = summary.duplicate(true) if summary is Dictionary else {}
	summary_data["score"] = score
	summary_data["coins"] = coins
	summary_data["settlement_coins"] = adjusted_coins
	var meta_gains := _apply_meta_run_gains(score, adjusted_coins, summary_data)
	var goal_gains := _apply_meta_goal_progress(summary_data)
	if not goal_gains.is_empty():
		meta_gains["meta_goals_completed"] = goal_gains
	var route_unlocks := _sync_route_map_unlocks()
	if not route_unlocks.is_empty():
		meta_gains["route_maps_unlocked"] = route_unlocks
	meta_gains["next_goal"] = get_next_goal_hint()
	var route_loot_gains := _route_loot_items(summary_data)
	if not route_loot_gains.is_empty():
		meta_gains["route_loot"] = route_loot_gains
		meta_gains["loot_packs"] = _route_loot_pack_rows(route_loot_gains)
		meta_gains["route_loot_applied"] = false
	meta_gains["settlement_coins"] = adjusted_coins
	meta_gains["score"] = score
	meta_gains["missions_completed"] = int(summary_data.get("missions_completed", 0))
	var run_stats: Dictionary = summary_data.get("run_stats", {}) if summary_data.get("run_stats", {}) is Dictionary else {}
	meta_gains["mission_reward_coins"] = int(round(float(run_stats.get("mission_reward_coins", 0.0))))
	meta_gains["return_loot_claimed"] = false
	meta_gains["mission_reward_feedback_claimed"] = int(meta_gains.get("missions_completed", 0)) <= 0
	_append_pending_hub_return(meta_gains)
	last_meta_gains = meta_gains.duplicate(true)
	save_state()
	return meta_gains


func select_player_variant(id: StringName) -> bool:
	if not is_player_variant_owned(id):
		return false
	selected_player_variant_id = String(id)
	save_state()
	return true


func select_route_map(id: StringName) -> bool:
	if catalog == null or not catalog.has_method("find_route_map"):
		return false
	var route_map: Resource = catalog.find_route_map(id)
	if route_map == null:
		return false
	if not is_route_map_unlocked(id):
		return false
	selected_route_map_id = String(id)
	save_state()
	return true


func set_equipped_skill_trees(ids: PackedStringArray) -> void:
	var result := PackedStringArray()
	var limit := get_skill_tree_slot_count()
	for id in ids:
		if result.size() >= limit:
			break
		if is_skill_tree_unlocked(StringName(id)) and not result.has(id):
			result.append(id)
	equipped_skill_tree_ids = result
	save_state()


func purchase_player_variant(id: StringName) -> bool:
	if is_player_variant_owned(id):
		return false
	var variant: Resource = catalog.find_player_variant(id) if catalog != null and catalog.has_method("find_player_variant") else null
	if variant == null:
		return false
	if not is_shop_item_unlocked(variant):
		return false
	if not _spend(get_player_variant_purchase_cost(id)):
		return false
	owned_player_variant_ids.append(String(id))
	save_state()
	return true


func purchase_skill_tree(id: StringName) -> bool:
	if is_skill_tree_unlocked(id):
		return false
	var tree: Resource = catalog.find_skill_tree(id) if catalog != null and catalog.has_method("find_skill_tree") else null
	if tree == null:
		return false
	if not is_shop_item_unlocked(tree):
		return false
	if not _spend(get_skill_tree_purchase_cost(id)):
		return false
	unlocked_skill_tree_ids.append(String(id))
	save_state()
	return true


func purchase_skill_tree_slot() -> bool:
	var next_slot := get_skill_tree_slot_count() + 1
	if next_slot > _max_skill_tree_slots():
		return false
	var cost := _slot_cost(next_slot)
	if not _spend(_discounted_cost(cost, _facility_effect_float(&"skill_slot_price_discount", 0.0))):
		return false
	unlocked_skill_tree_slot_count = next_slot
	save_state()
	return true


func purchase_permanent_upgrade(id: StringName) -> bool:
	var upgrade: Resource = catalog.find_permanent_upgrade(id) if catalog != null and catalog.has_method("find_permanent_upgrade") else null
	if upgrade == null:
		return false
	if not is_shop_item_unlocked(upgrade):
		return false
	var current := get_permanent_upgrade_level(id)
	var max_level := _resource_int(upgrade, &"max_level", 5)
	if current >= max_level:
		return false
	var coin_cost := get_permanent_upgrade_purchase_cost(id)
	var resource_costs := _resource_costs(upgrade, current)
	if currency < coin_cost or not _can_afford_resource_costs(resource_costs):
		return false
	_spend(coin_cost)
	_spend_resource_costs(resource_costs)
	permanent_upgrade_levels[String(id)] = current + 1
	save_state()
	return true


func is_player_variant_owned(id: StringName) -> bool:
	return owned_player_variant_ids.has(String(id))


func is_skill_tree_unlocked(id: StringName) -> bool:
	return unlocked_skill_tree_ids.has(String(id))


func get_skill_tree_slot_count() -> int:
	return clampi(unlocked_skill_tree_slot_count, _default_skill_tree_slots(), _max_skill_tree_slots())


func get_max_skill_tree_slots() -> int:
	return _max_skill_tree_slots()


func get_next_skill_tree_slot_cost() -> int:
	var next_slot := get_skill_tree_slot_count() + 1
	return _discounted_cost(_slot_cost(next_slot), _facility_effect_float(&"skill_slot_price_discount", 0.0)) if next_slot <= _max_skill_tree_slots() else 0


func get_player_variant_purchase_cost(id: StringName) -> int:
	var variant: Resource = catalog.find_player_variant(id) if catalog != null and catalog.has_method("find_player_variant") else null
	if variant == null:
		return 0
	return _discounted_cost(_resource_int(variant, &"price", 0), _facility_effect_float(&"ship_price_discount", 0.0))


func get_skill_tree_purchase_cost(id: StringName) -> int:
	var tree: Resource = catalog.find_skill_tree(id) if catalog != null and catalog.has_method("find_skill_tree") else null
	if tree == null:
		return 0
	return _discounted_cost(_resource_int(tree, &"price", 0), _facility_effect_float(&"skill_tree_price_discount", 0.0))


func get_permanent_upgrade_purchase_cost(id: StringName) -> int:
	var upgrade: Resource = catalog.find_permanent_upgrade(id) if catalog != null and catalog.has_method("find_permanent_upgrade") else null
	if upgrade == null:
		return 0
	var current := get_permanent_upgrade_level(id)
	var max_level := _resource_int(upgrade, &"max_level", 5)
	if current >= max_level:
		return 0
	var cost := 0
	if upgrade.has_method("cost_for_next_level"):
		cost = upgrade.cost_for_next_level(current)
	else:
		var base := _resource_int(upgrade, &"base_cost", 100)
		var growth := _resource_float(upgrade, &"cost_growth", 1.65)
		cost = int(round(float(base) * pow(growth, float(current))))
	return _discounted_cost(cost, _facility_effect_float(&"permanent_upgrade_price_discount", 0.0))


func get_permanent_upgrade_resource_cost_states(id: StringName) -> Array[Dictionary]:
	var upgrade: Resource = catalog.find_permanent_upgrade(id) if catalog != null and catalog.has_method("find_permanent_upgrade") else null
	var current := get_permanent_upgrade_level(id)
	return _resource_cost_states(_resource_costs(upgrade, current))


func can_purchase_permanent_upgrade(id: StringName) -> bool:
	var upgrade: Resource = catalog.find_permanent_upgrade(id) if catalog != null and catalog.has_method("find_permanent_upgrade") else null
	if upgrade == null or not is_shop_item_unlocked(upgrade):
		return false
	var current := get_permanent_upgrade_level(id)
	if current >= _resource_int(upgrade, &"max_level", 5):
		return false
	return currency >= get_permanent_upgrade_purchase_cost(id) and _can_afford_resource_costs(_resource_costs(upgrade, current))


func get_permanent_upgrade_level(id: StringName) -> int:
	return int(permanent_upgrade_levels.get(String(id), 0))


func get_permanent_effect_value(effect_key: StringName) -> float:
	var total := 0.0
	if catalog == null:
		return total
	for upgrade in catalog.permanent_upgrades:
		if upgrade == null or StringName(upgrade.get(&"effect_key")) != effect_key:
			continue
		var level := get_permanent_upgrade_level(StringName(upgrade.get(&"id")))
		if upgrade.has_method("value_at_level"):
			total += upgrade.value_at_level(level)
		else:
			total += float(upgrade.get(&"value_per_level") if upgrade.get(&"value_per_level") != null else 0.0) * float(level)
	return total


func get_settlement_coin_multiplier() -> float:
	return maxf(0.0, 1.0 + get_permanent_effect_value(&"settlement_coin_multiplier"))


func get_mission_reward_multiplier() -> float:
	return maxf(0.0, _facility_effect_float(&"mission_reward_multiplier", 1.0))


func get_selected_player_variant() -> Resource:
	if catalog == null or not catalog.has_method("find_player_variant"):
		return null
	var variant: Resource = catalog.find_player_variant(StringName(selected_player_variant_id))
	if variant != null:
		return variant
	return catalog.find_player_variant(catalog.default_player_variant_id()) if catalog.has_method("default_player_variant_id") else null


func get_selected_route_map() -> Resource:
	if catalog == null or not catalog.has_method("find_route_map"):
		return null
	var route_map: Resource = catalog.find_route_map(StringName(selected_route_map_id))
	if route_map != null and is_route_map_unlocked(_resource_id(route_map)):
		return route_map
	var default_id := _default_unlocked_route_map_id()
	return catalog.find_route_map(default_id) if default_id != &"" else null


func is_route_map_unlocked(id: StringName) -> bool:
	if catalog == null or not catalog.has_method("find_route_map"):
		return false
	var route_map: Resource = catalog.find_route_map(id)
	if route_map == null:
		return false
	return bool(get_route_map_unlock_state(route_map).get("unlocked", true))


func get_route_map_unlock_state(route_map: Resource) -> Dictionary:
	var state := get_shop_unlock_state(route_map)
	var id := _resource_id(route_map)
	if id != &"" and unlocked_route_map_ids.has(String(id)):
		state["unlocked"] = true
	return state


func get_equipped_skill_tree_ids() -> PackedStringArray:
	if equipped_skill_tree_ids.is_empty():
		return _default_equipped_skill_trees()
	var result := PackedStringArray()
	for id in equipped_skill_tree_ids:
		if is_skill_tree_unlocked(StringName(id)):
			result.append(id)
	return result


func get_active_mission_ids() -> PackedStringArray:
	return active_mission_ids.duplicate()


func get_mission_progress() -> Dictionary:
	return mission_progress.duplicate(true)


func get_active_mission_states() -> Array:
	var result: Array = []
	for id in active_mission_ids:
		var mission := _mission_by_id(StringName(id))
		if mission == null:
			continue
		result.append(_mission_state(mission, float(mission_progress.get(String(id), 0.0))))
	return result


func get_resource_inventory() -> Dictionary:
	return resource_inventory.duplicate(true)


func get_resource_amount(id: StringName) -> int:
	return int(resource_inventory.get(String(id), 0))


func get_pilot_level() -> int:
	var hub := _meta_hub_config()
	if hub != null and hub.has_method("pilot_level_for_xp"):
		return int(hub.pilot_level_for_xp(pilot_xp))
	return 1


func get_pilot_level_state() -> Dictionary:
	var hub := _meta_hub_config()
	if hub != null and hub.has_method("pilot_level_state"):
		return hub.pilot_level_state(pilot_xp)
	return {
		"level": 1,
		"xp": pilot_xp,
		"current_level_xp": 0,
		"next_level_xp": pilot_xp,
		"progress": 1.0,
	}


func get_facility_level(id: StringName) -> int:
	return int(facility_levels.get(String(id), 0))


func get_facility_effect_value(effect_key: StringName, fallback: Variant = 0.0) -> Variant:
	for facility in _facility_pool():
		if facility == null:
			continue
		var effects = _resource_property(facility, &"effects", {})
		if not (effects is Dictionary):
			continue
		var value = _dictionary_value(effects, effect_key, null)
		if value == null:
			continue
		return _level_effect_value(value, get_facility_level(_resource_id(facility)), fallback)
	return fallback


func get_facility_states() -> Array:
	var result: Array = []
	for facility in _facility_pool():
		if facility == null:
			continue
		var id := _resource_id(facility)
		var level := get_facility_level(id)
		var max_level := int(_resource_property(facility, &"max_level", 1))
		result.append({
			"id": id,
			"display_name": String(_resource_property(facility, &"display_name", "")),
			"description": String(_resource_property(facility, &"description", "")),
			"level": level,
			"max_level": max_level,
			"next_cost": int(facility.cost_for_next_level(level)) if facility.has_method("cost_for_next_level") else 0,
			"next_resource_costs": _resource_cost_states(_resource_costs(facility, level)),
			"unlocked": get_pilot_level() >= int(_resource_property(facility, &"unlock_pilot_level", 1)),
			"unlock_pilot_level": int(_resource_property(facility, &"unlock_pilot_level", 1)),
			"effects": _resource_property(facility, &"effects", {}),
			"sort_order": int(_resource_property(facility, &"sort_order", 0)),
		})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("sort_order", 0)) < int(b.get("sort_order", 0))
	)
	return result


func get_meta_goal_states() -> Array:
	var result: Array = []
	for goal in _meta_goal_pool():
		if goal == null:
			continue
		var id := _resource_id(goal)
		var target := maxf(1.0, _resource_float(goal, &"target_value", 1.0))
		var progress := clampf(get_meta_goal_progress(id), 0.0, target)
		result.append({
			"id": id,
			"display_name": String(_resource_property(goal, &"display_name", "")),
			"description": String(_resource_property(goal, &"description", "")),
			"category": String(_resource_property(goal, &"category", "stage")),
			"progress": progress,
			"target": target,
			"completed": is_meta_goal_completed(id),
			"unlocked": _meta_goal_prerequisites_met(goal),
			"required_goal_ids": _meta_goal_required_ids(goal),
			"required_goal_names": _meta_goal_required_names(goal),
			"sort_order": _resource_int(goal, &"sort_order", 0),
		})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("sort_order", 0)) < int(b.get("sort_order", 0))
	)
	return result


func get_meta_goal_progress(id: StringName) -> float:
	if is_meta_goal_completed(id):
		var goal := _meta_goal_by_id(id)
		return _resource_float(goal, &"target_value", 1.0) if goal != null else 1.0
	return float(meta_goal_progress.get(String(id), 0.0))


func is_meta_goal_completed(id: StringName) -> bool:
	return completed_meta_goal_ids.has(String(id))


func purchase_facility_level(id: StringName) -> bool:
	var facility := _facility_by_id(id)
	if facility == null:
		return false
	if get_pilot_level() < int(_resource_property(facility, &"unlock_pilot_level", 1)):
		return false
	var current := get_facility_level(id)
	var max_level := int(_resource_property(facility, &"max_level", 1))
	if current >= max_level:
		return false
	var cost := int(facility.cost_for_next_level(current)) if facility.has_method("cost_for_next_level") else 0
	var coin_cost := _discounted_cost(cost)
	var resource_costs := _resource_costs(facility, current)
	if currency < coin_cost or not _can_afford_resource_costs(resource_costs):
		return false
	_spend(coin_cost)
	_spend_resource_costs(resource_costs)
	facility_levels[String(id)] = current + 1
	save_state()
	return true


func can_purchase_facility_level(id: StringName) -> bool:
	var facility := _facility_by_id(id)
	if facility == null:
		return false
	if get_pilot_level() < int(_resource_property(facility, &"unlock_pilot_level", 1)):
		return false
	var current := get_facility_level(id)
	if current >= int(_resource_property(facility, &"max_level", 1)):
		return false
	var cost := int(facility.cost_for_next_level(current)) if facility.has_method("cost_for_next_level") else 0
	return currency >= _discounted_cost(cost) and _can_afford_resource_costs(_resource_costs(facility, current))


func get_player_variant_mastery(id: StringName) -> int:
	return int(round(float(player_variant_mastery.get(String(id), 0.0))))


func get_skill_tree_mastery(id: StringName) -> int:
	return int(round(float(skill_tree_mastery.get(String(id), 0.0))))


func get_mastery_display_state(points: int) -> Dictionary:
	var step := maxi(1, int(_config_property(&"mastery_points_per_level", 100)))
	var min_level := maxi(1, int(_config_property(&"mastery_min_level", 1)))
	var safe_points := maxi(0, points)
	var level := min_level + int(floor(float(safe_points) / float(step)))
	var current := safe_points % step
	return {
		"points": safe_points,
		"level": level,
		"current": current,
		"target": step,
	}


func get_player_variant_mastery_state(id: StringName) -> Dictionary:
	return get_mastery_display_state(get_player_variant_mastery(id))


func get_skill_tree_mastery_state(id: StringName) -> Dictionary:
	return get_mastery_display_state(get_skill_tree_mastery(id))


func get_meta_hub_state() -> Dictionary:
	return {
		"pilot": get_pilot_level_state(),
		"facilities": get_facility_states(),
		"meta_goals": get_meta_goal_states(),
		"next_goal": get_next_goal_hint(),
		"resource_inventory": get_resource_inventory(),
		"selected_ship_mastery": get_player_variant_mastery(StringName(selected_player_variant_id)),
		"equipped_skill_tree_mastery": 0,
		"last_meta_gains": last_meta_gains.duplicate(true),
		"pending_hub_returns": pending_hub_returns.duplicate(true),
	}


func get_hub_core_state() -> Dictionary:
	var pilot := get_pilot_level_state()
	return {
		"level": int(pilot.get("level", 1)),
		"xp": int(pilot.get("xp", 0)),
		"current": int(pilot.get("xp", 0)) - int(pilot.get("current_level_xp", 0)),
		"target": maxi(1, int(pilot.get("next_level_xp", 1)) - int(pilot.get("current_level_xp", 0))),
		"progress": float(pilot.get("progress", 0.0)),
		"next_goal": get_next_goal_hint(),
	}


func get_next_goal_hint() -> Dictionary:
	var best := {}
	var best_goal_progress := -1.0
	for state in get_meta_goal_states():
		if not (state is Dictionary):
			continue
		if bool(state.get("completed", false)) or not bool(state.get("unlocked", true)):
			continue
		var target := maxf(1.0, float(state.get("target", 1.0)))
		var progress := clampf(float(state.get("progress", 0.0)), 0.0, target)
		var score := progress / target
		if score > best_goal_progress:
			best_goal_progress = score
			best = state.duplicate(true)
	return best


func get_pending_return_loot_state() -> Dictionary:
	var gains := _pending_hub_return_source()
	var route_items: Array = gains.get("route_loot", []) if gains.get("route_loot", []) is Array else []
	var loot_packs: Array = gains.get("loot_packs", []) if gains.get("loot_packs", []) is Array else _route_loot_pack_rows(route_items)
	var settlement_coins := int(gains.get("settlement_coins", 0))
	var mission_reward_coins := int(gains.get("mission_reward_coins", 0))
	var has_payload := settlement_coins > 0 or not route_items.is_empty()
	return {
		"claimable": has_payload and not bool(gains.get("return_loot_claimed", true)),
		"settlement_coins": settlement_coins,
		"mission_reward_coins": mission_reward_coins,
		"route_loot": route_items,
		"loot_packs": loot_packs,
		"score": int(gains.get("score", 0)),
	}


func mark_return_loot_claimed() -> void:
	claim_return_loot()


func claim_return_loot() -> Dictionary:
	var reveal_payload := get_pending_return_loot_state()
	if not bool(reveal_payload.get("claimable", false)):
		reveal_payload["route_loot"] = []
		reveal_payload["loot_packs"] = []
		return reveal_payload
	var had_pending := not pending_hub_returns.is_empty()
	if not had_pending and (last_meta_gains.is_empty() or bool(last_meta_gains.get("return_loot_claimed", false))):
		return reveal_payload
	if had_pending:
		if not bool(pending_hub_returns.get("route_loot_applied", true)):
			_apply_route_loot_items(pending_hub_returns.get("route_loot", []))
		pending_hub_returns["route_loot_applied"] = true
		pending_hub_returns["settlement_coins"] = 0
		pending_hub_returns["route_loot"] = []
		pending_hub_returns["loot_packs"] = []
		pending_hub_returns["return_loot_claimed"] = true
		_clear_empty_pending_hub_returns()
	if not last_meta_gains.is_empty():
		if not had_pending and not bool(last_meta_gains.get("route_loot_applied", true)):
			_apply_route_loot_items(last_meta_gains.get("route_loot", []))
		last_meta_gains["route_loot_applied"] = true
		last_meta_gains["return_loot_claimed"] = true
	var route_unlocks := _sync_route_map_unlocks()
	if not route_unlocks.is_empty():
		reveal_payload["route_maps_unlocked"] = route_unlocks
		if not last_meta_gains.is_empty():
			last_meta_gains["route_maps_unlocked"] = route_unlocks
	save_state()
	return reveal_payload


func get_pending_mission_reward_feedback_state() -> Dictionary:
	var gains := _pending_hub_return_source()
	var completed := int(gains.get("missions_completed", 0))
	var coins := int(gains.get("mission_reward_coins", 0))
	return {
		"claimable": completed > 0 and not bool(gains.get("mission_reward_feedback_claimed", true)),
		"missions_completed": completed,
		"coins": coins,
	}


func mark_mission_reward_feedback_claimed() -> void:
	var had_pending := not pending_hub_returns.is_empty()
	if not had_pending and (last_meta_gains.is_empty() or bool(last_meta_gains.get("mission_reward_feedback_claimed", false))):
		return
	if had_pending:
		pending_hub_returns["mission_reward_coins"] = 0
		pending_hub_returns["missions_completed"] = 0
		pending_hub_returns["mission_reward_feedback_claimed"] = true
		_clear_empty_pending_hub_returns()
	if not last_meta_gains.is_empty():
		last_meta_gains["mission_reward_feedback_claimed"] = true
	save_state()


func _append_pending_hub_return(gains: Dictionary) -> void:
	var settlement_coins := maxi(0, int(gains.get("settlement_coins", 0)))
	var mission_reward_coins := maxi(0, int(gains.get("mission_reward_coins", 0)))
	var missions_completed := maxi(0, int(gains.get("missions_completed", 0)))
	var route_items: Array = gains.get("route_loot", []) if gains.get("route_loot", []) is Array else []
	if settlement_coins <= 0 and mission_reward_coins <= 0 and route_items.is_empty():
		return
	var pending := pending_hub_returns.duplicate(true) if pending_hub_returns is Dictionary else {}
	pending["settlement_coins"] = maxi(0, int(pending.get("settlement_coins", 0))) + settlement_coins
	pending["mission_reward_coins"] = maxi(0, int(pending.get("mission_reward_coins", 0))) + mission_reward_coins
	pending["missions_completed"] = maxi(0, int(pending.get("missions_completed", 0))) + missions_completed
	pending["score"] = maxi(0, int(pending.get("score", 0))) + maxi(0, int(gains.get("score", 0)))
	pending["runs"] = maxi(0, int(pending.get("runs", 0))) + 1
	var existing_route_items: Array = pending.get("route_loot", []) if pending.get("route_loot", []) is Array else []
	pending["route_loot"] = _merged_route_loot_items(existing_route_items, route_items)
	var pending_route_items: Array = pending.get("route_loot", []) if pending.get("route_loot", []) is Array else []
	pending["loot_packs"] = _route_loot_pack_rows(pending_route_items)
	pending["route_loot_applied"] = bool(pending.get("route_loot_applied", true)) and bool(gains.get("route_loot_applied", route_items.is_empty()))
	pending["return_loot_claimed"] = not (int(pending.get("settlement_coins", 0)) > 0 or not pending_route_items.is_empty())
	pending["mission_reward_feedback_claimed"] = int(pending.get("missions_completed", 0)) <= 0
	pending_hub_returns = pending


func _pending_hub_return_source() -> Dictionary:
	if not pending_hub_returns.is_empty():
		return pending_hub_returns.duplicate(true)
	return last_meta_gains.duplicate(true)


func _clear_empty_pending_hub_returns() -> void:
	if pending_hub_returns.is_empty():
		return
	var route_items: Array = pending_hub_returns.get("route_loot", []) if pending_hub_returns.get("route_loot", []) is Array else []
	if int(pending_hub_returns.get("settlement_coins", 0)) > 0:
		return
	if int(pending_hub_returns.get("mission_reward_coins", 0)) > 0:
		return
	if not route_items.is_empty():
		return
	pending_hub_returns = {}


func _merged_route_loot_items(existing_items: Array, added_items: Array) -> Array:
	var merged := {}
	var order: Array[String] = []
	for source in [existing_items, added_items]:
		for item in source:
			if not (item is Dictionary):
				continue
			var id := String(item.get("id", item.get("display_name", "")))
			var amount := maxi(0, int(item.get("amount", 0)))
			if id == "" or amount <= 0:
				continue
			if not merged.has(id):
				var copy: Dictionary = item.duplicate(true)
				copy["amount"] = amount
				merged[id] = copy
				order.append(id)
			else:
				var current: Dictionary = merged[id]
				current["amount"] = maxi(0, int(current.get("amount", 0))) + amount
				merged[id] = current
	var result: Array = []
	for id in order:
		result.append(merged[id])
	return result


func is_shop_item_unlocked(item: Resource) -> bool:
	return bool(get_shop_unlock_state(item).get("unlocked", true))


func get_shop_unlock_state(item: Resource) -> Dictionary:
	var requirements: Array[Dictionary] = []
	for condition in _unlock_conditions(item):
		if condition == null:
			continue
		_append_pilot_requirement(requirements, condition)
		_append_player_mastery_requirement(requirements, condition)
		_append_skill_tree_mastery_requirement(requirements, condition)
		_append_meta_goal_requirement(requirements, condition)
		_append_resource_requirements(requirements, condition)
	var unlocked := true
	for requirement in requirements:
		if not bool(requirement.get("satisfied", true)):
			unlocked = false
			break
	return {
		"unlocked": unlocked,
		"requirements": requirements,
	}


func _sync_route_map_unlocks() -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if catalog == null:
		return unlocked
	var route_maps = catalog.get(&"route_maps")
	if not (route_maps is Array):
		return unlocked
	for route_map in route_maps:
		if route_map == null:
			continue
		var id := _resource_id(route_map)
		if id == &"" or unlocked_route_map_ids.has(String(id)):
			continue
		var state := get_shop_unlock_state(route_map)
		if not bool(state.get("unlocked", true)):
			continue
		unlocked_route_map_ids.append(String(id))
		unlocked.append({
			"id": id,
			"display_name": String(_resource_property(route_map, &"display_name", String(id))),
		})
	return unlocked


func set_mission_state(ids: PackedStringArray, progress: Dictionary, save := true) -> void:
	active_mission_ids = ids.duplicate()
	mission_progress = progress.duplicate(true)
	if save:
		save_state()
	else:
		changed.emit()


func build_run_modifiers() -> Dictionary:
	var variant := get_selected_player_variant()
	var modifiers := {
		"move_speed_multiplier": 1.0 + get_permanent_effect_value(&"move_speed_multiplier"),
		"lives_bonus": int(round(get_permanent_effect_value(&"lives_bonus"))),
		"coin_magnet_multiplier": _variant_float(variant, &"coin_magnet_multiplier", 1.0) + get_permanent_effect_value(&"coin_magnet_multiplier"),
		"time_shard_magnet_multiplier": _variant_float(variant, &"time_shard_magnet_multiplier", 1.0),
		"start_time_bonus": _variant_float(variant, &"start_time_bonus", 0.0) + get_permanent_effect_value(&"start_time_bonus"),
		"max_time_bonus": get_permanent_effect_value(&"max_time_bonus"),
		"time_shard_bonus_add": get_permanent_effect_value(&"time_shard_bonus_add"),
		"invulnerable_bonus": get_permanent_effect_value(&"invulnerable_bonus"),
		"upgrade_choice_bonus": _facility_effect_int(&"upgrade_choice_bonus", 0),
	}
	_apply_variant_rule_modifiers(modifiers, variant)
	return modifiers


func _apply_variant_rule_modifiers(modifiers: Dictionary, variant: Resource) -> void:
	if variant == null:
		return
	var rule_id := StringName(_resource_property(variant, &"variant_rule_id", &""))
	if rule_id == &"":
		return
	modifiers["variant_rule_id"] = rule_id
	var params = _resource_property(variant, &"variant_rule_params", {})
	if params is Dictionary:
		for key in params.keys():
			modifiers[String(key)] = params[key]


func _apply_meta_run_gains(score: int, settlement_coins: int, summary: Dictionary) -> Dictionary:
	var hub := _meta_hub_config()
	if hub == null:
		return {}
	var survival_time := float(summary.get("survival_time", 0.0))
	var xp_gain := _run_xp_gain(hub, score, settlement_coins, survival_time)
	if xp_gain > 0:
		pilot_xp += xp_gain
	var ship_id := StringName(String(summary.get("selected_player_variant_id", selected_player_variant_id)))
	var ship_mastery_before := get_player_variant_mastery(ship_id)
	var ship_mastery_gain := _ship_mastery_gain(hub, score, survival_time)
	if ship_id != &"" and ship_mastery_gain > 0:
		_add_progress(player_variant_mastery, ship_id, ship_mastery_gain)
	var ship_mastery_after := get_player_variant_mastery(ship_id)
	var ship_mastery_state := get_player_variant_mastery_state(ship_id)
	var skill_tree_rows: Array[Dictionary] = []
	return {
		"pilot_xp": xp_gain,
		"pilot_level": get_pilot_level(),
		"ship_id": String(ship_id),
		"ship_mastery": int(round(ship_mastery_gain)),
		"ship_mastery_state": {
			"id": String(ship_id),
			"display_name": _player_variant_display_name(ship_id),
			"gain": maxi(0, ship_mastery_after - ship_mastery_before),
			"points": int(ship_mastery_state.get("points", ship_mastery_after)),
			"level": int(ship_mastery_state.get("level", 1)),
			"current": int(ship_mastery_state.get("current", 0)),
			"target": int(ship_mastery_state.get("target", 100)),
		},
		"skill_tree_ids": PackedStringArray(),
		"skill_tree_mastery": 0,
		"skill_tree_mastery_rows": skill_tree_rows,
	}


func _run_xp_gain(hub: Resource, score: int, settlement_coins: int, survival_time: float) -> int:
	if score <= 0 and settlement_coins <= 0 and survival_time <= 0.0:
		return 0
	var gain := float(_resource_property(hub, &"run_xp_minimum", 0))
	gain += float(score) / maxf(1.0, float(_resource_property(hub, &"run_xp_score_divisor", 12000.0)))
	gain += float(settlement_coins) * float(_resource_property(hub, &"run_xp_coin_multiplier", 0.0))
	gain += survival_time * float(_resource_property(hub, &"run_xp_survival_multiplier", 0.0))
	return maxi(0, int(round(gain)))


func _ship_mastery_gain(hub: Resource, score: int, survival_time: float) -> float:
	var gain := float(score) / maxf(1.0, float(_resource_property(hub, &"ship_mastery_score_divisor", 18000.0)))
	gain += survival_time * float(_resource_property(hub, &"ship_mastery_survival_multiplier", 0.0))
	return maxf(0.0, gain * _facility_effect_float(&"ship_mastery_multiplier", 1.0))


func _skill_tree_mastery_gain(hub: Resource, score: int, upgrade_count: int) -> float:
	var gain := float(score) / maxf(1.0, float(_resource_property(hub, &"skill_tree_mastery_score_divisor", 22000.0)))
	gain += float(upgrade_count) * float(_resource_property(hub, &"skill_tree_mastery_upgrade_multiplier", 0.0))
	return maxf(0.0, gain * _facility_effect_float(&"skill_tree_mastery_multiplier", 1.0))


func _summary_tree_ids(summary: Dictionary) -> PackedStringArray:
	var value = summary.get("skill_tree_ids", summary.get("allowed_skill_tree_ids", get_equipped_skill_tree_ids()))
	var result := PackedStringArray()
	if value is PackedStringArray:
		return value.duplicate()
	if value is Array:
		for item in value:
			result.append(String(item))
	return result


func _apply_meta_goal_progress(summary: Dictionary) -> Array:
	var completed: Array[Dictionary] = []
	for goal in _meta_goal_pool():
		if goal == null:
			continue
		var id := _resource_id(goal)
		if id == &"" or is_meta_goal_completed(id):
			continue
		if not _meta_goal_prerequisites_met(goal):
			continue
		var value := _meta_goal_run_value(goal, summary)
		if value <= 0.0:
			continue
		var mode := String(_resource_property(goal, &"progress_mode", "best"))
		var current := float(meta_goal_progress.get(String(id), 0.0))
		var next := maxf(current, value) if mode == "best" else current + value
		var target := maxf(1.0, _resource_float(goal, &"target_value", 1.0))
		if next >= target:
			next = target
			completed_meta_goal_ids.append(String(id))
			completed.append({
				"id": id,
				"display_name": String(_resource_property(goal, &"display_name", String(id))),
			})
		meta_goal_progress[String(id)] = next
	return completed


func _route_loot_items(summary: Dictionary) -> Array:
	var route_loot: Dictionary = summary.get("route_loot", {}) if summary.get("route_loot", {}) is Dictionary else {}
	var items: Array = route_loot.get("items", []) if route_loot.get("items", []) is Array else []
	var gains: Array[Dictionary] = []
	for item in items:
		if not (item is Dictionary):
			continue
		var id := String(_dictionary_value(item, &"id", ""))
		var amount := int(item.get("amount", 0))
		if id == "" or amount <= 0:
			continue
		gains.append(item.duplicate(true))
	return gains


func _apply_route_loot_items(items: Variant) -> void:
	if not (items is Array):
		return
	for item in items:
		if not (item is Dictionary):
			continue
		var id := String(_dictionary_value(item, &"id", ""))
		var amount := int(item.get("amount", 0))
		if id == "" or amount <= 0:
			continue
		resource_inventory[id] = int(resource_inventory.get(id, 0)) + amount


func _route_loot_pack_rows(items: Array) -> Array:
	var merged := {}
	var order: Array[String] = []
	for item in items:
		if not (item is Dictionary):
			continue
		var amount := maxi(0, int(item.get("amount", 0)))
		if amount <= 0:
			continue
		var pack: Dictionary = item.get("loot_pack", {}) if item.get("loot_pack", {}) is Dictionary else {}
		var id := String(pack.get("id", ""))
		if id == "":
			id = "common_cargo"
			pack = {
				"id": StringName(id),
				"display_name": "战利品",
				"rarity_rank": _rarity_rank(String(item.get("rarity", "common"))),
				"sort_order": 0,
			}
		if not merged.has(id):
			var row := pack.duplicate(true)
			row["amount"] = amount
			merged[id] = row
			order.append(id)
		else:
			var current: Dictionary = merged[id]
			current["amount"] = int(current.get("amount", 0)) + amount
			merged[id] = current
	var result: Array = []
	for id in order:
		result.append(merged[id])
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var rank_a := int(a.get("rarity_rank", 0))
		var rank_b := int(b.get("rarity_rank", 0))
		if rank_a == rank_b:
			return int(a.get("sort_order", 0)) < int(b.get("sort_order", 0))
		return rank_a < rank_b
	)
	return result


func _rarity_rank(rarity: String) -> int:
	match rarity:
		"uncommon":
			return 1
		"rare":
			return 2
		"epic":
			return 3
		_:
			return 0


func _meta_goal_run_value(goal: Resource, summary: Dictionary) -> float:
	var stat := String(_resource_property(goal, &"progress_stat", &""))
	if stat == "":
		return 0.0
	if stat == "run_count":
		return 1.0
	if summary.has(stat):
		return float(summary.get(stat, 0.0))
	var stats: Dictionary = summary.get("run_stats", {}) if summary.get("run_stats", {}) is Dictionary else {}
	return float(stats.get(stat, 0.0))


func _add_progress(target: Dictionary, id: StringName, amount: float) -> void:
	target[String(id)] = float(target.get(String(id), 0.0)) + amount


func _meta_hub_config() -> Resource:
	return _config_property(&"meta_hub_config", null) as Resource


func _mission_config() -> Resource:
	return _config_property(&"mission_config", null) as Resource


func _mission_pool() -> Array:
	if mission_config == null:
		return []
	var value = mission_config.get(&"missions")
	return value if value is Array else []


func _mission_by_id(id: StringName) -> Resource:
	for mission in _mission_pool():
		if mission != null and _resource_id(mission) == id:
			return mission
	return null


func _mission_state(mission: Resource, progress: float) -> Dictionary:
	var target := maxf(1.0, _resource_float(mission, &"target_value", 1.0))
	var reward_coins := maxi(0, _resource_int(mission, &"reward_coins", 0))
	return {
		"id": _resource_id(mission),
		"title": String(_resource_property(mission, &"title", "")),
		"description": String(_resource_property(mission, &"description", "")),
		"difficulty": _resource_int(mission, &"difficulty", 1),
		"difficulty_label": String(_resource_property(mission, &"difficulty_label", "I")),
		"progress": clampf(progress, 0.0, target),
		"target": target,
		"reward_coins": int(round(float(reward_coins) * get_mission_reward_multiplier())),
	}


func _facility_pool() -> Array:
	var hub := _meta_hub_config()
	if hub == null:
		return []
	var value = hub.get(&"facilities")
	return value if value is Array else []


func _meta_goal_pool() -> Array:
	var hub := _meta_hub_config()
	if hub == null:
		return []
	var value = hub.get(&"meta_goals")
	return value if value is Array else []


func _meta_goal_by_id(id: StringName) -> Resource:
	for goal in _meta_goal_pool():
		if goal != null and _resource_id(goal) == id:
			return goal
	return null


func _meta_goal_prerequisites_met(goal: Resource) -> bool:
	for id in _meta_goal_required_ids(goal):
		if not is_meta_goal_completed(StringName(id)):
			return false
	return true


func _meta_goal_required_ids(goal: Resource) -> Array[StringName]:
	var result: Array[StringName] = []
	var required = _resource_property(goal, &"required_goal_ids", [])
	if not (required is Array):
		return result
	for id in required:
		var required_id := StringName(id)
		if required_id != &"":
			result.append(required_id)
	return result


func _meta_goal_required_names(goal: Resource) -> Array[String]:
	var result: Array[String] = []
	for id in _meta_goal_required_ids(goal):
		var required_goal := _meta_goal_by_id(id)
		var display_name := String(_resource_property(required_goal, &"display_name", String(id)))
		if display_name != "":
			result.append(display_name)
	return result


func _facility_by_id(id: StringName) -> Resource:
	for facility in _facility_pool():
		if facility != null and _resource_id(facility) == id:
			return facility
	return null


func _unlock_conditions(item: Resource) -> Array:
	if item == null:
		return []
	var value = item.get(&"unlock_conditions")
	return value if value is Array else []


func _append_pilot_requirement(requirements: Array[Dictionary], condition: Resource) -> void:
	var required := int(_resource_property(condition, &"required_pilot_level", 0))
	if required <= 0:
		return
	var current := get_pilot_level()
	requirements.append({
		"kind": "pilot_level",
		"display_name": "",
		"current": current,
		"required": required,
		"satisfied": current >= required,
	})


func _append_player_mastery_requirement(requirements: Array[Dictionary], condition: Resource) -> void:
	var id := StringName(_resource_property(condition, &"required_player_variant_id", &""))
	var required := int(_resource_property(condition, &"required_player_variant_mastery", 0))
	if id == &"" or required <= 0:
		return
	var current := get_player_variant_mastery(id)
	var variant: Resource = catalog.find_player_variant(id) if catalog != null and catalog.has_method("find_player_variant") else null
	requirements.append({
		"kind": "player_variant_mastery",
		"id": id,
		"display_name": String(_resource_property(variant, &"display_name", String(id))),
		"current": current,
		"required": required,
		"satisfied": current >= required,
	})


func _append_skill_tree_mastery_requirement(requirements: Array[Dictionary], condition: Resource) -> void:
	var id := StringName(_resource_property(condition, &"required_skill_tree_id", &""))
	var required := int(_resource_property(condition, &"required_skill_tree_mastery", 0))
	if id == &"" or required <= 0:
		return
	var current := get_skill_tree_mastery(id)
	var tree: Resource = catalog.find_skill_tree(id) if catalog != null and catalog.has_method("find_skill_tree") else null
	requirements.append({
		"kind": "skill_tree_mastery",
		"id": id,
		"display_name": String(_resource_property(tree, &"display_name", String(id))),
		"current": current,
		"required": required,
		"satisfied": current >= required,
	})


func _append_meta_goal_requirement(requirements: Array[Dictionary], condition: Resource) -> void:
	var id := StringName(_resource_property(condition, &"required_meta_goal_id", &""))
	if id == &"":
		return
	var goal := _meta_goal_by_id(id)
	requirements.append({
		"kind": "meta_goal",
		"id": id,
		"display_name": String(_resource_property(goal, &"display_name", String(id))),
		"current": 1 if is_meta_goal_completed(id) else 0,
		"required": 1,
		"satisfied": is_meta_goal_completed(id),
	})


func _append_resource_requirements(requirements: Array[Dictionary], condition: Resource) -> void:
	var costs = _resource_property(condition, &"required_resources", [])
	if not (costs is Array):
		return
	for state in _resource_cost_states(costs):
		var requirement: Dictionary = state.duplicate(true)
		requirement["kind"] = "resource"
		requirement["current"] = int(requirement.get("owned", 0))
		requirement["required"] = int(requirement.get("required", 0))
		requirements.append(requirement)


func _to_packed(value: Variant) -> PackedStringArray:
	if value is PackedStringArray:
		return value
	var result := PackedStringArray()
	if value is Array:
		for item in value:
			result.append(String(item))
	return result


func _apply_catalog_defaults() -> void:
	if catalog == null:
		return
	var defaults_changed := false
	for variant in catalog.player_variants:
		if variant != null and bool(variant.get(&"default_unlocked")):
			var id := String(_resource_id(variant))
			if not owned_player_variant_ids.has(id):
				owned_player_variant_ids.append(id)
				defaults_changed = true
	if owned_player_variant_ids.is_empty():
		owned_player_variant_ids.append("standard")
		defaults_changed = true
	if selected_player_variant_id == "" or not owned_player_variant_ids.has(selected_player_variant_id):
		selected_player_variant_id = owned_player_variant_ids[0]
		defaults_changed = true
	if not _sync_route_map_unlocks().is_empty():
		defaults_changed = true
	if catalog.has_method("default_route_map_id"):
		var default_route_map_id := String(_default_unlocked_route_map_id())
		if selected_route_map_id == "" and default_route_map_id != "":
			selected_route_map_id = default_route_map_id
			defaults_changed = true
		elif selected_route_map_id != "" and (not is_route_map_unlocked(StringName(selected_route_map_id))):
			selected_route_map_id = default_route_map_id
			defaults_changed = true
	for tree in catalog.skill_trees:
		if tree != null and bool(tree.get(&"default_unlocked")):
			var tree_id := String(_resource_id(tree))
			if not unlocked_skill_tree_ids.has(tree_id):
				unlocked_skill_tree_ids.append(tree_id)
				defaults_changed = true
	if equipped_skill_tree_ids.is_empty():
		equipped_skill_tree_ids = _default_equipped_skill_trees()
		defaults_changed = true
	unlocked_skill_tree_slot_count = get_skill_tree_slot_count()
	if defaults_changed:
		save_state()


func _default_equipped_skill_trees() -> PackedStringArray:
	var defaults: PackedStringArray = catalog.default_skill_tree_ids() if catalog != null and catalog.has_method("default_skill_tree_ids") else PackedStringArray()
	var result := PackedStringArray()
	for id in defaults:
		if result.size() >= get_skill_tree_slot_count():
			break
		result.append(id)
	return result


func _default_unlocked_route_map_id() -> StringName:
	if catalog == null or not catalog.has_method("default_route_map_id"):
		return &""
	var default_id: StringName = catalog.default_route_map_id()
	if default_id != &"" and is_route_map_unlocked(default_id):
		return default_id
	var route_maps = catalog.get(&"route_maps")
	if not (route_maps is Array):
		return default_id
	for route_map in route_maps:
		var id := _resource_id(route_map)
		if id != &"" and is_route_map_unlocked(id):
			return id
	return default_id


func _spend(cost: int) -> bool:
	cost = maxi(0, cost)
	if currency < cost:
		return false
	currency -= cost
	return true


func _resource_costs(resource: Resource, current_level := 0) -> Array:
	if resource == null:
		return []
	var value = resource.get(&"resource_costs")
	if not (value is Array):
		return []
	var result := []
	for cost in value:
		if cost == null:
			continue
		if cost.has_method("applies_to_level") and not cost.applies_to_level(current_level):
			continue
		result.append(cost)
	return result


func _resource_cost_states(costs: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for cost in costs:
		if cost == null:
			continue
		var item: Resource = _resource_property(cost, &"item", null) as Resource
		var id := _resource_id(item)
		var required := maxi(0, int(_resource_property(cost, &"amount", 0)))
		if id == &"" or required <= 0:
			continue
		var owned := get_resource_amount(id)
		result.append({
			"id": id,
			"display_name": String(_resource_property(item, &"display_name", String(id))),
			"kind": String(_resource_property(item, &"kind", "material")),
			"rarity": String(_resource_property(item, &"rarity", "common")),
			"required": required,
			"owned": owned,
			"satisfied": owned >= required,
		})
	return result


func _can_afford_resource_costs(costs: Array) -> bool:
	for state in _resource_cost_states(costs):
		if not bool(state.get("satisfied", false)):
			return false
	return true


func _spend_resource_costs(costs: Array) -> void:
	for state in _resource_cost_states(costs):
		var id := String(state.get("id", ""))
		var required := int(state.get("required", 0))
		if id == "" or required <= 0:
			continue
		resource_inventory[id] = maxi(0, int(resource_inventory.get(id, 0)) - required)


func _discounted_cost(cost: int, extra_discount := 0.0) -> int:
	var discount := clampf(get_permanent_effect_value(&"shop_discount") + maxf(0.0, extra_discount), 0.0, _max_shop_discount())
	return int(ceil(float(maxi(0, cost)) * (1.0 - discount)))


func _player_variant_display_name(id: StringName) -> String:
	var variant: Resource = catalog.find_player_variant(id) if catalog != null and catalog.has_method("find_player_variant") else null
	return String(_resource_property(variant, &"display_name", String(id)))


func _skill_tree_display_name(id: StringName) -> String:
	var tree: Resource = catalog.find_skill_tree(id) if catalog != null and catalog.has_method("find_skill_tree") else null
	return String(_resource_property(tree, &"display_name", String(id)))


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_int(resource: Resource, property: StringName, fallback: int) -> int:
	return int(_resource_property(resource, property, fallback))


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(resource, property, fallback))


func _facility_effect_float(effect_key: StringName, fallback: float) -> float:
	return float(get_facility_effect_value(effect_key, fallback))


func _facility_effect_int(effect_key: StringName, fallback: int) -> int:
	return int(round(float(get_facility_effect_value(effect_key, fallback))))


func _dictionary_value(dictionary: Dictionary, key: StringName, fallback: Variant = null) -> Variant:
	if dictionary.has(key):
		return dictionary[key]
	var string_key := String(key)
	if dictionary.has(string_key):
		return dictionary[string_key]
	return fallback


func _level_effect_value(value: Variant, level: int, fallback: Variant) -> Variant:
	if value is Array:
		if value.is_empty():
			return fallback
		var index := clampi(level, 0, value.size() - 1)
		return value[index]
	return value


func _variant_float(variant: Resource, property: StringName, fallback: float) -> float:
	if variant == null:
		return fallback
	var value = variant.get(property)
	return float(value) if value != null else fallback


func _save_path() -> String:
	if save_slot_index > 0:
		return SaveSlotManager2D.slot_path(save_slot_index)
	var configured := String(_config_property(&"save_path", "user://progression.cfg"))
	if configured != "user://progression.cfg":
		return configured
	return SaveSlotManager2D.active_slot_path()


func _default_skill_tree_slots() -> int:
	return maxi(1, int(_config_property(&"default_skill_tree_slots", 2)))


func _max_skill_tree_slots() -> int:
	return maxi(_default_skill_tree_slots(), int(_config_property(&"max_skill_tree_slots", 4)))


func _slot_cost(slot: int) -> int:
	var costs = _config_property(&"skill_tree_slot_costs", {})
	if costs is Dictionary:
		return int(costs.get(slot, 0))
	return 0


func _max_shop_discount() -> float:
	return clampf(float(_config_property(&"max_shop_discount", 0.6)), 0.0, 0.95)


func _config_property(property: StringName, fallback: Variant) -> Variant:
	if progression_config == null:
		return fallback
	var value = progression_config.get(property)
	return fallback if value == null else value
