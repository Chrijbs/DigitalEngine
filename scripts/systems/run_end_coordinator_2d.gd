class_name RunEndCoordinator2D
extends RefCounted

var _active := false
var _pending_summary := {}
var _world_scale := 1.0
var _fallback_timer := 0.0
var _fallback_last_ticks_msec := 0.0


func reset() -> void:
	_active = false
	_pending_summary.clear()
	_fallback_timer = 0.0
	_fallback_last_ticks_msec = 0.0


func is_active() -> bool:
	return _active


func handle_run_finished(run_loop: Node, reason: StringName) -> void:
	run_loop.input.gameplay_input_enabled = false
	if run_loop.player != null and "input_enabled" in run_loop.player:
		run_loop.player.input_enabled = false
	if run_loop.interaction != null and run_loop.interaction.has_method("set_interactions_enabled"):
		run_loop.interaction.set_interactions_enabled(false)
	if run_loop.upgrade_choice != null and run_loop.upgrade_choice.has_method("close"):
		run_loop.upgrade_choice.close()
	run_loop.upgrade_presentation_coordinator.reset()
	var should_queue_onboarding_guidance: bool = bool(run_loop._should_queue_onboarding_hub_guidance())
	if run_loop.mission_system != null:
		if run_loop.mission_system.has_method("finish_run"):
			run_loop.mission_system.finish_run()
		elif run_loop.mission_system.has_method("flush_progress"):
			run_loop.mission_system.flush_progress()
	var summary: Dictionary = run_loop._build_run_summary(reason)
	if run_loop.progression != null and run_loop.progression.has_method("record_run"):
		var score := int(round(float(summary.get("score", 0.0))))
		var previous_best := int(run_loop.progression.best_score) if "best_score" in run_loop.progression else 0
		summary["previous_best_score"] = previous_best
		summary["new_best_score"] = score > previous_best
		var meta_gains = run_loop.progression.record_run(score, int(summary.get("coins", 0)), summary)
		if meta_gains is Dictionary:
			summary["meta_gains"] = meta_gains
		if "best_score" in run_loop.progression:
			summary["best_score"] = run_loop.progression.best_score
		if "currency" in run_loop.progression:
			summary["wallet"] = run_loop.progression.currency
		if run_loop.progression.has_method("get_pilot_level_state"):
			summary["pilot"] = run_loop.progression.get_pilot_level_state()
		if run_loop.progression.has_method("get_next_goal_hint"):
			summary["next_goal"] = run_loop.progression.get_next_goal_hint()
		if should_queue_onboarding_guidance and run_loop.progression.has_method("mark_onboarding_hub_guidance_pending"):
			run_loop.progression.mark_onboarding_hub_guidance_pending()
		if run_loop.progression.has_method("is_onboarding_hub_guidance_pending"):
			summary["onboarding_hub_guidance_pending"] = run_loop.progression.is_onboarding_hub_guidance_pending()
	if run_loop.run_telemetry_debug != null:
		run_loop.run_telemetry_debug.record_run(summary, run_loop._run_telemetry_context())
	begin_sequence(run_loop, summary)


func begin_sequence(run_loop: Node, summary: Dictionary) -> void:
	if _active:
		return
	_pending_summary = summary.duplicate(true)
	_active = true
	_world_scale = run_loop.time_mode.get_world_scale() if run_loop.time_mode != null and run_loop.time_mode.has_method("get_world_scale") else 1.0
	_fallback_timer = run_loop._visual_float(&"run_end_sequence_duration", 2.0)
	_fallback_last_ticks_msec = float(Time.get_ticks_msec())
	if run_loop.screen_effects != null and run_loop.screen_effects.has_method("request_run_end_sequence"):
		var callback := Callable(self, "_finish_sequence").bind(run_loop)
		if run_loop.screen_effects.has_signal("run_end_sequence_finished") and not run_loop.screen_effects.is_connected("run_end_sequence_finished", callback):
			run_loop.screen_effects.connect("run_end_sequence_finished", callback, CONNECT_ONE_SHOT)
		run_loop.screen_effects.request_run_end_sequence(
			run_loop._visual_float(&"run_end_sequence_duration", 2.0),
			run_loop._visual_float(&"run_end_time_scale", 0.22),
			run_loop._visual_float(&"run_end_target_saturation", 0.0)
		)
	else:
		_update_fallback_timer(run_loop)


func update(run_loop: Node, delta: float) -> void:
	var play_rect: Rect2 = run_loop._play_rect()
	var normal_speed: float = run_loop._spawn_float(&"base_scroll_speed", 360.0)
	var scroll_speed: float = normal_speed * _world_scale
	var player_pos: Vector2 = play_rect.get_center()
	var throttle := 0.0
	if run_loop.player != null:
		if "position" in run_loop.player:
			player_pos = run_loop.player.position
		if run_loop.time_mode != null and "time_throttle" in run_loop.time_mode:
			throttle = run_loop.time_mode.time_throttle
		if run_loop.player.has_method("update_player"):
			run_loop.player.update_player(delta, 0.0, throttle, play_rect)
	if run_loop.entity_container != null:
		for actor in run_loop.entity_container.get_children():
			if actor != null and actor.has_method("update_actor"):
				actor.update_actor(delta, scroll_speed, normal_speed, player_pos, play_rect)
	if run_loop.screen_effects == null or not run_loop.screen_effects.has_method("request_run_end_sequence"):
		_update_fallback_timer(run_loop)


func _update_fallback_timer(run_loop: Node) -> void:
	var now := float(Time.get_ticks_msec())
	var real_delta := minf(maxf((now - _fallback_last_ticks_msec) / 1000.0, 0.0), 0.15)
	_fallback_last_ticks_msec = now
	_fallback_timer = maxf(0.0, _fallback_timer - real_delta)
	if _fallback_timer <= 0.0:
		_finish_sequence(run_loop)


func _finish_sequence(run_loop: Node) -> void:
	if not _active:
		return
	_active = false
	var summary := _pending_summary.duplicate(true)
	_pending_summary.clear()
	run_loop._emit_run_summary_requested(summary)
