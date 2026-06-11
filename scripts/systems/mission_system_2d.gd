class_name MissionSystem2D
extends Node

signal missions_changed(missions: Array)
signal run_started(missions: Array)
signal mission_completed(mission: Dictionary)

var config: Resource
var reward: Node
var progression: Node
var run_state: Node
var route_segment: Node
var run_loot: Node
var active_missions: Array[Dictionary] = []
var completed_count := 0
var rng := RandomNumberGenerator.new()


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = _resource_property(p_config, &"mission_config", null) as Resource
	reward = refs.get("reward")
	progression = refs.get("progression")
	run_state = refs.get("run_state")
	route_segment = refs.get("route_segment")
	run_loot = refs.get("run_loot")
	rng.randomize()


func start_run() -> void:
	_flush_progress(false)
	completed_count = 0
	_ensure_persistent_missions()
	_rebuild_active_missions()
	var states := get_mission_states()
	missions_changed.emit(states)
	run_started.emit(states)


func stop() -> void:
	_flush_progress(false)
	active_missions.clear()
	completed_count = 0
	missions_changed.emit(get_mission_states())


func update(_delta: float) -> void:
	if reward == null or active_missions.is_empty():
		return
	var stats := _run_stats()
	for i in range(active_missions.size() - 1, -1, -1):
		var state := active_missions[i]
		var mission: Resource = state.get("mission", null)
		if mission == null:
			continue
		if _progress_value(state, stats) >= _mission_target(mission):
			_complete_mission(i)


func get_mission_states() -> Array:
	var stats := _run_stats()
	var result: Array = []
	for state in active_missions:
		var mission: Resource = state.get("mission", null)
		if mission == null:
			continue
		var target := _mission_target(mission)
		var progress := clampf(_progress_value(state, stats), 0.0, target)
		result.append(_mission_state(mission, progress, target))
	return result


func _mission_state(mission: Resource, progress: float, target: float) -> Dictionary:
	return {
		"id": _mission_id(mission),
		"title": String(_resource_property(mission, &"title", "")),
		"description": String(_resource_property(mission, &"description", "")),
		"difficulty": int(_resource_property(mission, &"difficulty", 1)),
		"difficulty_label": String(_resource_property(mission, &"difficulty_label", "I")),
		"progress": progress,
		"target": target,
		"reward_coins": _mission_reward(mission),
	}


func get_completed_count() -> int:
	return completed_count


func flush_progress() -> void:
	_flush_progress(true)


func finish_run() -> void:
	_flush_progress(true)
	_ensure_persistent_missions()
	_rebuild_active_missions()
	missions_changed.emit(get_mission_states())


func _complete_mission(index: int) -> void:
	if index < 0 or index >= active_missions.size():
		return
	var state := active_missions[index]
	var mission: Resource = state.get("mission", null)
	if mission == null:
		return
	var reward_coins := _mission_reward(mission)
	var completed_state := _mission_state(mission, _mission_target(mission), _mission_target(mission))
	if reward != null and reward.has_method("grant_mission_reward"):
		reward.grant_mission_reward(_mission_id(mission), reward_coins)
	completed_count += 1
	active_missions.remove_at(index)
	_remove_persistent_mission(_mission_id(mission))
	mission_completed.emit(completed_state)
	missions_changed.emit(get_mission_states())


func _add_random_mission(save := false) -> void:
	var pool := _eligible_pool()
	if pool.is_empty():
		pool = _mission_pool()
	if pool.is_empty():
		return
	var mission: Resource = pool[rng.randi_range(0, pool.size() - 1)]
	_add_persistent_mission(_mission_id(mission), save)
	active_missions.append({
		"mission": mission,
		"baseline": _stat_value(StringName(_resource_property(mission, &"progress_stat", &""))),
		"saved_progress": _saved_progress(_mission_id(mission)),
	})


func _ensure_persistent_missions() -> void:
	var ids := _persistent_ids()
	var progress := _persistent_progress()
	var valid_ids := PackedStringArray()
	var seen := {}
	for id in ids:
		var mission_id := StringName(id)
		if seen.has(String(mission_id)):
			continue
		if _find_mission(mission_id) == null:
			progress.erase(String(mission_id))
			continue
		valid_ids.append(String(mission_id))
		seen[String(mission_id)] = true
	var target_count := clampi(_config_int(&"active_count", 3), 1, _mission_pool().size())
	while valid_ids.size() < target_count:
		var mission := _random_mission_excluding(valid_ids)
		if mission == null:
			break
		var mission_id := _mission_id(mission)
		valid_ids.append(String(mission_id))
		progress[String(mission_id)] = 0.0
	_save_persistent_state(valid_ids, progress, true)


func _rebuild_active_missions() -> void:
	active_missions.clear()
	for id in _persistent_ids():
		var mission := _find_mission(StringName(id))
		if mission == null:
			continue
		active_missions.append({
			"mission": mission,
			"baseline": _stat_value(StringName(_resource_property(mission, &"progress_stat", &""))),
			"saved_progress": _saved_progress(StringName(id)),
		})


func _eligible_pool() -> Array:
	var active_ids := {}
	for state in active_missions:
		var mission: Resource = state.get("mission", null)
		if mission != null:
			active_ids[String(_mission_id(mission))] = true
	for id in _persistent_ids():
		active_ids[String(id)] = true
	var result: Array = []
	var difficulty_range := _active_difficulty_range()
	for mission in _mission_pool():
		if mission == null:
			continue
		if not _mission_in_difficulty_range(mission, difficulty_range):
			continue
		if not active_ids.has(String(_mission_id(mission))):
			result.append(mission)
	return result


func _mission_pool() -> Array:
	if config == null:
		return []
	var value = config.get(&"missions")
	return value if value is Array else []


func _progress_value(state: Dictionary, stats: Dictionary) -> float:
	var mission: Resource = state.get("mission", null)
	if mission == null:
		return 0.0
	var stat_key := String(_resource_property(mission, &"progress_stat", &""))
	var current := float(stats.get(stat_key, 0.0))
	var baseline := float(state.get("baseline", 0.0))
	var saved_progress := float(state.get("saved_progress", 0.0))
	match _mission_progress_mode(mission):
		"best_run":
			return maxf(saved_progress, current)
		"single_run":
			return maxf(0.0, current - baseline)
		_:
			return maxf(0.0, saved_progress + current - baseline)


func _flush_progress(save := true) -> void:
	if active_missions.is_empty() or progression == null or not progression.has_method("set_mission_state"):
		return
	var progress := _persistent_progress()
	var stats := _run_stats()
	for state in active_missions:
		var mission: Resource = state.get("mission", null)
		if mission == null:
			continue
		var mission_id := String(_mission_id(mission))
		if _mission_progress_mode(mission) == "single_run":
			progress[mission_id] = 0.0
		else:
			progress[mission_id] = _progress_value(state, stats)
	progression.set_mission_state(_persistent_ids(), progress, save)


func _remove_persistent_mission(mission_id: StringName) -> void:
	var ids := PackedStringArray()
	for id in _persistent_ids():
		if StringName(id) != mission_id:
			ids.append(id)
	var progress := _persistent_progress()
	progress.erase(String(mission_id))
	_save_persistent_state(ids, progress, false)


func _add_persistent_mission(mission_id: StringName, save := false) -> void:
	var ids := _persistent_ids()
	if not ids.has(String(mission_id)):
		ids.append(String(mission_id))
	var progress := _persistent_progress()
	progress[String(mission_id)] = 0.0
	_save_persistent_state(ids, progress, save)


func _save_persistent_state(ids: PackedStringArray, progress: Dictionary, save := true) -> void:
	if progression != null and progression.has_method("set_mission_state"):
		progression.set_mission_state(ids, progress, save)


func _persistent_ids() -> PackedStringArray:
	if progression != null and progression.has_method("get_active_mission_ids"):
		return progression.get_active_mission_ids()
	return PackedStringArray()


func _persistent_progress() -> Dictionary:
	if progression != null and progression.has_method("get_mission_progress"):
		return progression.get_mission_progress()
	return {}


func _saved_progress(mission_id: StringName) -> float:
	return maxf(0.0, float(_persistent_progress().get(String(mission_id), 0.0)))


func _random_mission_excluding(ids: PackedStringArray) -> Resource:
	var candidates := _mission_candidates_excluding(ids, true)
	if candidates.is_empty():
		candidates = _mission_candidates_excluding(ids, false)
	if candidates.is_empty():
		return null
	return candidates[rng.randi_range(0, candidates.size() - 1)]


func _mission_candidates_excluding(ids: PackedStringArray, use_difficulty_filter: bool) -> Array:
	var candidates: Array = []
	var difficulty_range := _active_difficulty_range()
	for mission in _mission_pool():
		if mission == null:
			continue
		if use_difficulty_filter and not _mission_in_difficulty_range(mission, difficulty_range):
			continue
		if not ids.has(String(_mission_id(mission))):
			candidates.append(mission)
	return candidates


func _active_difficulty_range() -> Vector2i:
	var level := _pilot_level()
	var selected: Resource = null
	for tier in _difficulty_tiers():
		if tier == null:
			continue
		var min_level := int(_resource_property(tier, &"min_pilot_level", 1))
		if level < min_level:
			continue
		if selected == null or min_level >= int(_resource_property(selected, &"min_pilot_level", 1)):
			selected = tier
	if selected == null:
		return Vector2i(1, 3)
	var min_difficulty := clampi(int(_resource_property(selected, &"min_difficulty", 1)), 1, 3)
	var max_difficulty := clampi(int(_resource_property(selected, &"max_difficulty", min_difficulty)), min_difficulty, 3)
	return Vector2i(min_difficulty, max_difficulty)


func _mission_in_difficulty_range(mission: Resource, difficulty_range: Vector2i) -> bool:
	var difficulty := clampi(int(_resource_property(mission, &"difficulty", 1)), 1, 3)
	return difficulty >= difficulty_range.x and difficulty <= difficulty_range.y


func _difficulty_tiers() -> Array:
	if config == null:
		return []
	var value = config.get(&"difficulty_tiers")
	return value if value is Array else []


func _pilot_level() -> int:
	if progression != null and progression.has_method("get_pilot_level"):
		return maxi(1, int(progression.get_pilot_level()))
	return 1


func _find_mission(mission_id: StringName) -> Resource:
	for mission in _mission_pool():
		if _mission_id(mission) == mission_id:
			return mission
	return null


func _stat_value(stat_key: StringName) -> float:
	return float(_run_stats().get(String(stat_key), 0.0))


func _run_stats() -> Dictionary:
	var stats := {}
	if reward != null and reward.has_method("get_run_stats"):
		stats = reward.get_run_stats()
	_add_run_state_stats(stats)
	_add_route_stats(stats)
	_add_loot_stats(stats)
	return stats


func _add_run_state_stats(stats: Dictionary) -> void:
	if run_state == null:
		return
	if "distance_meters" in run_state:
		stats["distance_meters"] = maxf(0.0, float(run_state.distance_meters))
	if "survival_time" in run_state:
		stats["survival_time"] = maxf(0.0, float(run_state.survival_time))


func _add_route_stats(stats: Dictionary) -> void:
	var route_id := _current_route_map_id()
	if route_id == &"":
		return
	var distance := float(stats.get("distance_meters", 0.0))
	stats["route_%s_distance_meters" % String(route_id)] = distance
	for key in ["cargo_collected", "common_cargo_collected", "rare_cargo_collected", "boost_gates_collected"]:
		stats["route_%s_%s" % [String(route_id), key]] = float(stats.get(key, 0.0))


func _add_loot_stats(stats: Dictionary) -> void:
	if run_loot == null or not run_loot.has_method("get_run_loot_summary"):
		return
	var summary: Dictionary = run_loot.get_run_loot_summary()
	var by_id: Dictionary = summary.get("by_id", {}) if summary.get("by_id", {}) is Dictionary else {}
	for id in by_id.keys():
		stats["material_%s" % String(id)] = float(by_id[id])


func _current_route_map_id() -> StringName:
	if route_segment == null or not route_segment.has_method("get_current_segment_state"):
		return &""
	var state: Dictionary = route_segment.get_current_segment_state()
	var value = state.get("route_map_id", &"")
	if value is StringName:
		return value
	return StringName(String(value))


func _mission_target(mission: Resource) -> float:
	return maxf(1.0, float(_resource_property(mission, &"target_value", 1.0)))


func _mission_reward(mission: Resource) -> int:
	var base := maxi(0, int(_resource_property(mission, &"reward_coins", 0)))
	return int(round(float(base) * _mission_reward_multiplier()))


func _mission_progress_mode(mission: Resource) -> String:
	return String(_resource_property(mission, &"progress_mode", "cumulative"))


func _mission_reward_multiplier() -> float:
	if progression != null and progression.has_method("get_mission_reward_multiplier"):
		return maxf(0.0, float(progression.get_mission_reward_multiplier()))
	return 1.0


func _mission_id(mission: Resource) -> StringName:
	var value = _resource_property(mission, &"id", &"")
	return value if value is StringName else StringName(String(value))


func _config_int(property: StringName, fallback: int) -> int:
	return int(_resource_property(config, property, fallback))


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
