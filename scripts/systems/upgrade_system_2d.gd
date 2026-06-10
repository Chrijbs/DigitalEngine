class_name UpgradeSystem2D
extends Node

signal upgrade_choices_ready(options: Array)
signal upgrade_choices_rerolled(options: Array)
signal upgrade_applied(upgrade: Resource)
signal upgrade_state_changed()

var config: Resource
var catalog: Resource
var reward: Node
var level := 0
var acquired_ids: Array[StringName] = []
var current_choices: Array[Resource] = []
var waiting_for_choice := false
var previous_threshold := 0.0
var next_threshold := 1000.0
var allowed_tree_ids: Array[StringName] = []
var run_modifiers := {}
var rerolls_remaining := 0
var _pending_level := 0
var _rng := RandomNumberGenerator.new()
var _score_connected := false


func configure(p_config: Resource, p_catalog: Resource, p_reward: Node, p_allowed_tree_ids: Array = []) -> void:
	config = _resource_property(p_config, &"run_balance_config", p_config) as Resource
	catalog = p_catalog
	reward = p_reward
	set_allowed_tree_ids(p_allowed_tree_ids)
	_rng.randomize()
	if reward != null and not _score_connected:
		reward.score_changed.connect(_on_score_changed)
		_score_connected = true


func set_allowed_tree_ids(ids: Array) -> void:
	allowed_tree_ids.clear()
	for id in ids:
		var tree_id: StringName = id if id is StringName else StringName(str(id))
		if tree_id != &"" and not allowed_tree_ids.has(tree_id):
			allowed_tree_ids.append(tree_id)


func apply_run_modifiers(modifiers: Dictionary) -> void:
	run_modifiers = modifiers if modifiers is Dictionary else {}


func reset() -> void:
	level = 0
	acquired_ids.clear()
	current_choices.clear()
	waiting_for_choice = false
	rerolls_remaining = _reroll_count()
	_pending_level = 0
	previous_threshold = 0.0
	next_threshold = _threshold_for_level(1)
	upgrade_state_changed.emit()


func apply_upgrade(upgrade_id: StringName) -> bool:
	if not waiting_for_choice:
		return false
	var selected := _choice_by_id(upgrade_id)
	if selected == null:
		return false
	acquired_ids.append(_upgrade_id(selected))
	level = _pending_level
	previous_threshold = next_threshold
	next_threshold = _threshold_for_level(level + 1)
	waiting_for_choice = false
	current_choices.clear()
	upgrade_applied.emit(selected)
	upgrade_state_changed.emit()
	if reward != null and reward.score >= next_threshold:
		call_deferred("_on_score_changed", reward.score)
	return true


func reroll_choices() -> bool:
	if not waiting_for_choice or rerolls_remaining <= 0:
		return false
	var previous_ids := _choice_ids(current_choices)
	var next_choices := _pick_choices(previous_ids)
	if next_choices.is_empty():
		return false
	rerolls_remaining -= 1
	current_choices = next_choices
	upgrade_choices_rerolled.emit(current_choices)
	upgrade_state_changed.emit()
	return true


func has_upgrade(upgrade_id: StringName) -> bool:
	return acquired_ids.has(upgrade_id)


func get_upgrade_params(upgrade_id: StringName) -> Dictionary:
	for upgrade in _all_upgrades():
		if _upgrade_id(upgrade) == upgrade_id:
			var value = upgrade.get(&"params")
			return value if value is Dictionary else {}
	return {}


func get_progress_state(score: float) -> Dictionary:
	var span := maxf(1.0, next_threshold - previous_threshold)
	return {
		"level": level,
		"score": score,
		"previous_threshold": previous_threshold,
		"next_threshold": next_threshold,
		"progress": clampf((score - previous_threshold) / span, 0.0, 1.0),
		"waiting": waiting_for_choice,
		"rerolls_remaining": rerolls_remaining,
	}


func get_choice_state() -> Dictionary:
	return {
		"level": _pending_level,
		"rerolls_remaining": rerolls_remaining,
		"choice_count": current_choices.size(),
	}


func force_level_up_for_debug() -> bool:
	if waiting_for_choice or config == null:
		return false
	_prepare_level_up()
	return waiting_for_choice


func _on_score_changed(score: float) -> void:
	if waiting_for_choice or config == null:
		return
	if score >= next_threshold:
		_prepare_level_up()


func _prepare_level_up() -> void:
	_pending_level = level + 1
	current_choices = _pick_choices()
	if current_choices.is_empty():
		level = _pending_level
		previous_threshold = next_threshold
		next_threshold = _threshold_for_level(level + 1)
		upgrade_state_changed.emit()
		return
	waiting_for_choice = true
	upgrade_choices_ready.emit(current_choices)
	upgrade_state_changed.emit()


func _pick_choices(excluded_choice_ids: Array[StringName] = []) -> Array[Resource]:
	var available := _available_upgrades()
	var count := mini(_choice_count(), available.size())
	var result: Array[Resource] = []
	var pool: Array[Resource] = []
	for upgrade in available:
		if not excluded_choice_ids.has(_upgrade_id(upgrade)):
			pool.append(upgrade)
	if pool.size() < count:
		pool = available.duplicate()
	for _i in range(count):
		var selected := _weighted_pick(pool)
		if selected == null:
			break
		result.append(selected)
		pool.erase(selected)
	return result


func _available_upgrades() -> Array[Resource]:
	var result: Array[Resource] = []
	for upgrade in _all_upgrades():
		if upgrade == null:
			continue
		var id := _upgrade_id(upgrade)
		if id == &"" or acquired_ids.has(id):
			continue
		if not _tree_allowed(_upgrade_tree(upgrade)):
			continue
		if _upgrade_available(upgrade):
			result.append(upgrade)
	return result


func _upgrade_available(upgrade: Resource) -> bool:
	var prerequisites: Array = upgrade.get(&"prerequisites") if upgrade.get(&"prerequisites") != null else []
	for prerequisite in prerequisites:
		if not acquired_ids.has(StringName(prerequisite)):
			return false
	var tier := int(upgrade.get(&"tier")) if upgrade.get(&"tier") != null else 1
	if _upgrade_kind(upgrade) == "red":
		return true
	if tier <= 1:
		return true
	var tree_id := _upgrade_tree(upgrade)
	if tier == 2 and _has_acquired_tier(tree_id, 2):
		return false
	for acquired_id in acquired_ids:
		var acquired := _upgrade_by_id(acquired_id)
		if acquired != null and _upgrade_tree(acquired) == tree_id:
			var acquired_tier := int(acquired.get(&"tier")) if acquired.get(&"tier") != null else 1
			if acquired_tier == tier - 1:
				return true
	return false


func _all_upgrades() -> Array:
	if catalog == null:
		return []
	var value = catalog.get(&"upgrades")
	return value if value is Array else []


func _upgrade_by_id(upgrade_id: StringName) -> Resource:
	for upgrade in _all_upgrades():
		if _upgrade_id(upgrade) == upgrade_id:
			return upgrade
	return null


func _choice_by_id(upgrade_id: StringName) -> Resource:
	for upgrade in current_choices:
		if _upgrade_id(upgrade) == upgrade_id:
			return upgrade
	return null


func _upgrade_id(upgrade: Resource) -> StringName:
	if upgrade == null:
		return &""
	var value = upgrade.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _upgrade_tree(upgrade: Resource) -> StringName:
	if upgrade == null:
		return &""
	var value = upgrade.get(&"tree_id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _tree_allowed(_tree_id: StringName) -> bool:
	return true


func _weighted_pick(pool: Array[Resource]) -> Resource:
	var total := 0.0
	for upgrade in pool:
		total += _upgrade_weight(upgrade)
	if total <= 0.0:
		return pool.pick_random() if not pool.is_empty() else null
	var roll := _rng.randf() * total
	for upgrade in pool:
		roll -= _upgrade_weight(upgrade)
		if roll <= 0.0:
			return upgrade
	return pool.back() if not pool.is_empty() else null


func _upgrade_weight(upgrade: Resource) -> float:
	var weight := maxf(0.0, float(_resource_property(upgrade, &"offer_weight", 1.0)))
	if weight <= 0.0:
		return 0.0
	if _upgrade_kind(upgrade) == "red":
		weight *= _config_float(&"red_upgrade_weight_multiplier", 0.75)
	var focus_bonus := _config_float(&"upgrade_tree_focus_weight_bonus", 0.35)
	var tree_id := _upgrade_tree(upgrade)
	if tree_id != &"":
		weight += float(_acquired_count_in_tree(tree_id)) * focus_bonus
	for source_tree_id in _upgrade_source_tree_ids(upgrade):
		weight += float(_acquired_count_in_tree(source_tree_id)) * focus_bonus
	return maxf(0.0, weight)


func _upgrade_kind(upgrade: Resource) -> String:
	if upgrade == null:
		return "normal"
	var value = upgrade.get(&"upgrade_kind")
	return "normal" if value == null else String(value)


func _upgrade_source_tree_ids(upgrade: Resource) -> Array[StringName]:
	var result: Array[StringName] = []
	if upgrade == null:
		return result
	var value = upgrade.get(&"source_tree_ids")
	if not (value is Array):
		return result
	for item in value:
		var tree_id := StringName(item)
		if tree_id != &"" and not result.has(tree_id):
			result.append(tree_id)
	return result


func _has_acquired_tier(tree_id: StringName, tier: int) -> bool:
	for acquired_id in acquired_ids:
		var acquired := _upgrade_by_id(acquired_id)
		if acquired != null and _upgrade_tree(acquired) == tree_id:
			var acquired_tier := int(acquired.get(&"tier")) if acquired.get(&"tier") != null else 1
			if acquired_tier == tier:
				return true
	return false


func _acquired_count_in_tree(tree_id: StringName) -> int:
	var count := 0
	for acquired_id in acquired_ids:
		var acquired := _upgrade_by_id(acquired_id)
		if acquired != null and _upgrade_tree(acquired) == tree_id:
			count += 1
	return count


func _choice_count() -> int:
	var bonus := int(run_modifiers.get("upgrade_choice_bonus", 0))
	if config != null and "upgrade_choice_count" in config:
		return maxi(1, int(config.upgrade_choice_count) + bonus)
	return maxi(1, 3 + bonus)


func _reroll_count() -> int:
	var bonus := int(run_modifiers.get("upgrade_reroll_bonus", 0))
	if config != null and "upgrade_reroll_count" in config:
		return maxi(0, int(config.upgrade_reroll_count) + bonus)
	return maxi(0, 1 + bonus)


func _choice_ids(choices: Array[Resource]) -> Array[StringName]:
	var result: Array[StringName] = []
	for choice in choices:
		result.append(_upgrade_id(choice))
	return result


func _config_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(config, property, fallback))


func _threshold_for_level(target_level: int) -> float:
	target_level = maxi(1, target_level)
	var thresholds := _configured_score_thresholds()
	if not thresholds.is_empty():
		if target_level <= thresholds.size():
			return maxf(0.0, thresholds[target_level - 1])
		var last_threshold := maxf(0.0, thresholds[thresholds.size() - 1])
		var previous_configured_threshold := 0.0
		if thresholds.size() >= 2:
			previous_configured_threshold = maxf(0.0, thresholds[thresholds.size() - 2])
		var repeat_step := maxf(1.0, last_threshold - previous_configured_threshold)
		return last_threshold + repeat_step * float(target_level - thresholds.size())
	var base := 1200.0
	var growth := 1.55
	if config != null:
		if "upgrade_base_score" in config:
			base = float(config.upgrade_base_score)
		if "upgrade_score_growth" in config:
			growth = float(config.upgrade_score_growth)
	var total := 0.0
	var step := base
	for _i in range(target_level):
		total += step
		step *= growth
	return total


func _configured_score_thresholds() -> PackedFloat32Array:
	if config == null or not ("upgrade_score_thresholds" in config):
		return PackedFloat32Array()
	var thresholds = config.upgrade_score_thresholds
	if thresholds is PackedFloat32Array:
		return thresholds
	if thresholds is Array:
		return PackedFloat32Array(thresholds)
	return PackedFloat32Array()


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
