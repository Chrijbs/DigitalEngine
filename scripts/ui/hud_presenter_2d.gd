class_name HudPresenter2D
extends Node

var hud: Node
var run_loop: Node
var run_state: Node
var reward: Node
var time_mode: Node
var player: Node
var upgrade_system: Node
var route_segment: Node
var mission_system: Node
var snap_cd := 0.0
var burst_cd := 0.0
var snap_total := 1.0
var burst_total := 1.0


func bind(refs: Dictionary) -> void:
	hud = refs.get("hud")
	run_loop = refs.get("run_loop")
	run_state = refs.get("run_state")
	reward = refs.get("reward")
	time_mode = refs.get("time_mode")
	player = refs.get("player")
	upgrade_system = refs.get("upgrade_system")
	route_segment = refs.get("route_segment")
	mission_system = refs.get("mission_system")
	if time_mode != null:
		time_mode.cooldowns_changed.connect(_on_cooldowns_changed)
	if upgrade_system != null and upgrade_system.has_signal("upgrade_applied"):
		var callback := Callable(self, "_on_upgrade_applied")
		if not upgrade_system.is_connected("upgrade_applied", callback):
			upgrade_system.connect("upgrade_applied", callback)


func _process(_delta: float) -> void:
	if hud == null:
		return
	var mode := "NORMAL"
	if time_mode != null:
		match time_mode.speed_mode:
			2:
				mode = "FAST"
			0:
				mode = "SLOW"
	var message := ""
	if run_state != null:
		match run_state.phase:
			3:
				message = "PAUSED"
			5:
				message = "RUN ENDING" if _run_end_sequence_active() else "GAME OVER"
			4:
				message = "BOSS"
	hud.update_state({
		"score": reward.score if reward != null else 0.0,
		"time_left": run_state.time_left if run_state != null else 0.0,
		"distance_meters": run_state.distance_meters if run_state != null and "distance_meters" in run_state else 0.0,
		"route_segment": route_segment.get_current_segment_state() if route_segment != null and route_segment.has_method("get_current_segment_state") else {},
		"start_time": run_state.start_time if run_state != null and "start_time" in run_state else 60.0,
		"mode": mode,
		"speed_mode": time_mode.speed_mode if time_mode != null else 1,
		"time_throttle": time_mode.time_throttle if time_mode != null else 0.0,
		"player_world_position": player.global_position if player is Node2D else Vector2.ZERO,
		"player_visible": player != null and is_instance_valid(player),
		"overdrive_pressure": _overdrive_pressure(),
		"lives": player.lives if player != null else 0,
		"max_lives": player.max_lives if player != null else 0,
		"energy": reward.energy if reward != null else 0.0,
		"max_energy": reward.max_energy if reward != null else 0.0,
		"combo": reward.combo_stacks if reward != null else 0,
		"max_combo": reward.config.max_combo_stacks if reward != null and reward.config != null else 12,
		"combo_timer": reward.combo_timer if reward != null else 0.0,
		"combo_window": reward.config.combo_window_seconds if reward != null and reward.config != null else 1.0,
		"fever": reward.fever_active if reward != null else false,
		"fever_elapsed": reward.fever_elapsed if reward != null else 0.0,
		"fever_min_duration": reward.config.fever_min_duration if reward != null and reward.config != null else 1.0,
		"coins": reward.coins if reward != null else 0,
		"snap_cd": snap_cd,
		"snap_total": snap_total,
		"burst_cd": burst_cd,
		"burst_total": burst_total,
		"upgrade": _upgrade_progress(),
		"missions": mission_system.get_mission_states() if mission_system != null and mission_system.has_method("get_mission_states") else [],
		"brake_pressure": _brake_pressure(),
		"near_death_pressure": _near_death_pressure(),
		"near_death_desaturation_max": _visual_float(&"near_death_desaturation_max", 0.78),
		"message": message,
	})


func _on_cooldowns_changed(snap_remaining: float, _snap_total: float, burst_remaining: float, _burst_total: float) -> void:
	snap_cd = snap_remaining
	snap_total = _snap_total
	burst_cd = burst_remaining
	burst_total = _burst_total


func _on_upgrade_applied(upgrade: Resource) -> void:
	if hud != null and hud.has_method("show_upgrade_applied"):
		hud.show_upgrade_applied(upgrade)


func _overdrive_pressure() -> float:
	if time_mode == null or time_mode.config == null:
		return 0.0
	return clampf((time_mode.fast_overdrive_time - time_mode.config.fast_overdrive_grace) / maxf(0.01, time_mode.config.fast_overdrive_ramp_seconds), 0.0, 1.0)


func _upgrade_progress() -> Dictionary:
	if upgrade_system == null or reward == null or not upgrade_system.has_method("get_progress_state"):
		return {}
	return upgrade_system.get_progress_state(reward.score)


func _brake_pressure() -> Dictionary:
	if player == null or not player.has_method("get_brake_pressure_state"):
		return {}
	return player.get_brake_pressure_state()


func _run_end_sequence_active() -> bool:
	return run_loop != null and run_loop.has_method("is_run_end_sequence_active") and run_loop.is_run_end_sequence_active()


func _near_death_pressure() -> float:
	if run_state == null:
		return 0.0
	var start_time := maxf(1.0, float(run_state.start_time if "start_time" in run_state else 60.0))
	var threshold := maxf(
		_visual_float(&"near_death_threshold_seconds", 24.0),
		start_time * _visual_float(&"near_death_threshold_ratio", 0.2)
	)
	return 1.0 - clampf(float(run_state.time_left) / maxf(1.0, threshold), 0.0, 1.0)


func _visual_float(property: StringName, fallback: float) -> float:
	var root_config: Resource = run_loop.config if run_loop != null and "config" in run_loop else null
	var visual_config: Resource = root_config.feedback_visual_config if root_config != null and "feedback_visual_config" in root_config else null
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return float(value)
	return fallback
