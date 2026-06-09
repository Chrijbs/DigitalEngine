class_name UpgradePresentationCoordinator2D
extends RefCounted

var _choice_open := false
var _active := false
var _options: Array = []
var _choice_state := {}
var _timer := 0.0
var _resume_buffer_timer := 0.0


func reset() -> void:
	_choice_open = false
	_active = false
	_options.clear()
	_choice_state.clear()
	_timer = 0.0
	_resume_buffer_timer = 0.0


func is_choice_open() -> bool:
	return _choice_open


func is_world_motion_locked() -> bool:
	return _active or _choice_open or _resume_buffer_timer > 0.0


func consume_process(run_loop: Node, delta: float) -> bool:
	if _active:
		_update_presentation(run_loop, delta)
		return true
	if _resume_buffer_timer > 0.0:
		_update_resume_buffer(run_loop, delta)
		return true
	if _choice_open:
		return true
	return false


func on_choices_ready(run_loop: Node, options: Array) -> void:
	_options = options.duplicate()
	_choice_state = _choice_state_for(run_loop)
	_timer = 0.0
	_active = true
	_choice_open = false
	_set_controls_locked(run_loop, true)


func on_choices_rerolled(run_loop: Node, options: Array) -> void:
	_options = options.duplicate()
	_choice_state = _choice_state_for(run_loop)
	if run_loop.upgrade_choice != null and run_loop.upgrade_choice.has_method("refresh_options"):
		run_loop.upgrade_choice.refresh_options(_options, _choice_state)


func on_upgrade_applied(run_loop: Node) -> void:
	_choice_open = false
	if run_loop.upgrade_choice != null and run_loop.upgrade_choice.has_method("close"):
		run_loop.upgrade_choice.close(run_loop._run_float(&"upgrade_choice_exit_seconds", 0.12))
	_resume_buffer_timer = run_loop._run_float(&"upgrade_choice_exit_seconds", 0.12) + run_loop._run_float(&"upgrade_resume_grace_seconds", 0.25)
	if _resume_buffer_timer <= 0.0:
		_set_controls_locked(run_loop, false)


func _update_presentation(run_loop: Node, delta: float) -> void:
	_set_controls_locked(run_loop, true)
	var open_delay := _presentation_open_delay(run_loop)
	_update_slow_world(run_loop, delta, _presentation_world_scale_for(run_loop, open_delay))
	_timer += maxf(0.0, delta)
	if _timer < open_delay:
		return
	_active = false
	_choice_open = true
	if run_loop.upgrade_choice != null and run_loop.upgrade_choice.has_method("open"):
		run_loop.upgrade_choice.open(_options, run_loop._run_float(&"upgrade_choice_enter_seconds", 0.18), _choice_state)


func _update_resume_buffer(run_loop: Node, delta: float) -> void:
	_set_controls_locked(run_loop, true)
	_update_slow_world(run_loop, delta, clampf(run_loop._run_float(&"upgrade_presentation_world_scale", 0.08), 0.0, 1.0))
	_resume_buffer_timer = maxf(0.0, _resume_buffer_timer - maxf(0.0, delta))
	if _resume_buffer_timer > 0.0:
		return
	if not _active and not _choice_open:
		_set_controls_locked(run_loop, false)


func _update_slow_world(run_loop: Node, delta: float, world_scale: float) -> void:
	var play_rect: Rect2 = run_loop._play_rect()
	var slow_scale := clampf(world_scale, 0.0, 1.0)
	var scaled_delta := maxf(0.0, delta) * slow_scale
	var normal_speed: float = run_loop._spawn_float(&"base_scroll_speed", 360.0)
	var player_pos: Vector2 = play_rect.get_center()
	var throttle := 0.0
	if run_loop.player != null:
		if "position" in run_loop.player:
			player_pos = run_loop.player.position
		if run_loop.time_mode != null and "time_throttle" in run_loop.time_mode:
			throttle = run_loop.time_mode.time_throttle
		if run_loop.player.has_method("update_player"):
			run_loop.player.update_player(scaled_delta, 0.0, throttle, play_rect)
	if run_loop.entity_container == null:
		return
	for actor in run_loop.entity_container.get_children():
		if actor != null and actor.has_method("update_actor"):
			actor.update_actor(scaled_delta, normal_speed, normal_speed, player_pos, play_rect)


func _presentation_open_delay(run_loop: Node) -> float:
	return maxf(
		run_loop._run_float(&"upgrade_hitstop_seconds", 0.0),
		run_loop._run_float(&"upgrade_choice_open_delay", 1.0)
	)


func _presentation_world_scale_for(run_loop: Node, open_delay: float) -> float:
	var target_scale := clampf(run_loop._run_float(&"upgrade_presentation_world_scale", 0.08), 0.0, 1.0)
	if open_delay <= 0.0:
		return target_scale
	var progress := clampf(_timer / open_delay, 0.0, 1.0)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	return lerpf(1.0, target_scale, eased)


func _set_controls_locked(run_loop: Node, locked: bool) -> void:
	if run_loop.input != null:
		run_loop.input.gameplay_input_enabled = not locked
	if run_loop.player != null and "input_enabled" in run_loop.player:
		run_loop.player.input_enabled = not locked


func _choice_state_for(run_loop: Node) -> Dictionary:
	if run_loop.upgrade_system != null and run_loop.upgrade_system.has_method("get_choice_state"):
		return run_loop.upgrade_system.get_choice_state()
	return {}
