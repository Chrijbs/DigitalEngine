class_name TutorialSystem2D
extends Node

signal completed()

var config: Resource
var overlay: Node
var reward: Node
var run_state: Node
var time_mode: Node
var spawn: Node
var upgrade_system: Node
var entity_container: Node2D

var active := false
var step_index := -1
var step_elapsed := 0.0
var step_complete_timer := -1.0
var hold_progress := 0.0
var stat_baseline := {}
var upgrade_baseline := 0
var upgrade_score_timer := -1.0
var upgrade_score_granted := false


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = _resource_property(p_config, &"tutorial_config", null) as Resource
	overlay = refs.get("overlay")
	reward = refs.get("reward")
	run_state = refs.get("run_state")
	time_mode = refs.get("time_mode")
	spawn = refs.get("spawn")
	upgrade_system = refs.get("upgrade_system")
	entity_container = refs.get("entity_container")


func start() -> void:
	if _steps().is_empty():
		completed.emit()
		return
	active = true
	step_index = -1
	_advance_step()


func stop() -> void:
	active = false
	step_index = -1
	if overlay != null and overlay.has_method("hide_step"):
		overlay.hide_step()


func get_tutorial_stage() -> int:
	var step := _current_step()
	if not active or step == null:
		return -1
	return int(step.get(&"tutorial_stage") if step.get(&"tutorial_stage") != null else -1)


func pauses_timer() -> bool:
	return active and bool(_resource_property(config, &"pause_timer", true))


func disables_death_wall() -> bool:
	return active and bool(_resource_property(config, &"disable_death_wall", true))


func spawns_enabled() -> bool:
	var step := _current_step()
	if not active or step == null:
		return false
	return bool(step.get(&"spawns_enabled") if step.get(&"spawns_enabled") != null else true)


func _process(delta: float) -> void:
	if not active:
		return
	if run_state != null and "phase" in run_state and run_state.phase != RunState2D.Phase.TUTORIAL:
		return
	var step := _current_step()
	if step == null:
		return
	step_elapsed += delta
	_update_hold_progress(delta, step)
	var progress := _completion_progress(step)
	if overlay != null and overlay.has_method("show_step"):
		overlay.show_step(step, progress)
	_update_delayed_grants(delta, step)
	if step_complete_timer >= 0.0:
		step_complete_timer -= delta
		if step_complete_timer <= 0.0:
			_advance_step()
		return
	if step_elapsed >= _step_float(step, &"min_seconds", 0.8) and _step_complete(step):
		step_complete_timer = _config_float(&"step_complete_delay", 0.45)


func _advance_step() -> void:
	step_index += 1
	if step_index >= _steps().size():
		_finish_tutorial()
		return
	step_elapsed = 0.0
	step_complete_timer = -1.0
	hold_progress = 0.0
	upgrade_score_timer = -1.0
	upgrade_score_granted = false
	_capture_baseline()
	var step := _current_step()
	if bool(step.get(&"clear_entities_on_start") if step.get(&"clear_entities_on_start") != null else false):
		_clear_entities()
	if spawn != null and spawn.has_method("reset"):
		spawn.reset()
	if reward != null:
		var energy_ratio := _step_float(step, &"grant_energy_ratio", 0.0)
		if energy_ratio > 0.0 and "energy" in reward and "max_energy" in reward:
			reward.energy = reward.max_energy * energy_ratio
		if bool(step.get(&"grant_score_to_next_upgrade") if step.get(&"grant_score_to_next_upgrade") != null else false):
			upgrade_score_timer = maxf(0.0, _step_float(step, &"grant_score_delay", 0.0))
			if is_zero_approx(upgrade_score_timer):
				_grant_upgrade_score_once()
	if run_state != null:
		var start_time_left := _step_float(step, &"start_time_left", -1.0)
		if start_time_left >= 0.0 and "time_left" in run_state:
			run_state.time_left = start_time_left


func _finish_tutorial() -> void:
	if overlay != null and overlay.has_method("show_completion"):
		overlay.show_completion(_config_string(&"completion_title", "教程完成"), _config_string(&"completion_body", "现在开始第一局正式游戏。"))
	call_deferred("_emit_completed")


func _emit_completed() -> void:
	completed.emit()


func _step_complete(step: Resource) -> bool:
	return _completion_progress(step) >= 1.0


func _completion_progress(step: Resource) -> float:
	var target := maxf(0.01, _step_float(step, &"target_value", 1.0))
	match StringName(step.get(&"completion_key") if step.get(&"completion_key") != null else &""):
		&"collect_coin":
			return _stat_ratio(&"coins_collected", target)
		&"fast_hold":
			return clampf(hold_progress / target, 0.0, 1.0)
		&"slow_hold":
			return clampf(hold_progress / target, 0.0, 1.0)
		&"graze_count":
			return _stat_ratio(&"grazes_total", target)
		&"collect_time_shard":
			return _stat_ratio(&"time_shards_collected", target)
		&"snap":
			return _stat_ratio(&"snap_uses", target)
		&"burst":
			return _stat_ratio(&"burst_uses", target)
		&"upgrade":
			return clampf(float(_upgrade_count() - upgrade_baseline) / target, 0.0, 1.0)
		_:
			return clampf(step_elapsed / target, 0.0, 1.0)


func _update_hold_progress(delta: float, step: Resource) -> void:
	var key := StringName(step.get(&"completion_key") if step.get(&"completion_key") != null else &"")
	if key == &"fast_hold" and time_mode != null and "speed_mode" in time_mode and time_mode.speed_mode == TimeModeController2D.SpeedMode.FAST:
		hold_progress += delta
	elif key == &"slow_hold" and time_mode != null and "speed_mode" in time_mode and time_mode.speed_mode == TimeModeController2D.SpeedMode.SLOW:
		hold_progress += delta


func _capture_baseline() -> void:
	stat_baseline = _run_stats()
	upgrade_baseline = _upgrade_count()


func _stat_ratio(stat_key: StringName, target: float) -> float:
	var current := float(_run_stats().get(String(stat_key), 0.0))
	var baseline := float(stat_baseline.get(String(stat_key), 0.0))
	return clampf((current - baseline) / maxf(0.01, target), 0.0, 1.0)


func _run_stats() -> Dictionary:
	if reward != null and reward.has_method("get_run_stats"):
		return reward.get_run_stats()
	return {}


func _upgrade_count() -> int:
	if upgrade_system != null and "acquired_ids" in upgrade_system:
		return upgrade_system.acquired_ids.size()
	return 0


func _grant_upgrade_score() -> void:
	if reward == null or upgrade_system == null or not ("next_threshold" in upgrade_system):
		return
	if "score" in reward:
		reward.score = maxf(float(reward.score), float(upgrade_system.next_threshold) + 1.0)


func _grant_upgrade_score_once() -> void:
	if upgrade_score_granted:
		return
	upgrade_score_granted = true
	upgrade_score_timer = -1.0
	_grant_upgrade_score()


func _update_delayed_grants(delta: float, step: Resource) -> void:
	if step == null or upgrade_score_timer < 0.0 or upgrade_score_granted:
		return
	if not bool(step.get(&"grant_score_to_next_upgrade") if step.get(&"grant_score_to_next_upgrade") != null else false):
		return
	upgrade_score_timer -= delta
	if upgrade_score_timer <= 0.0:
		_grant_upgrade_score_once()


func _clear_entities() -> void:
	if entity_container == null:
		return
	for child in entity_container.get_children():
		child.queue_free()


func _current_step() -> Resource:
	if step_index < 0 or step_index >= _steps().size():
		return null
	return _steps()[step_index]


func _steps() -> Array:
	if config == null:
		return []
	var value = config.get(&"steps")
	return value if value is Array else []


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _step_float(step: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(step, property, fallback))


func _config_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(config, property, fallback))


func _config_string(property: StringName, fallback: String) -> String:
	return String(_resource_property(config, property, fallback))
