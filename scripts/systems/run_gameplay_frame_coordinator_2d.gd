class_name RunGameplayFrameCoordinator2D
extends RefCounted


func update(run_loop: Node, delta: float) -> void:
	var tutorial_active: bool = run_loop.run_state.phase == RunState2D.Phase.TUTORIAL
	var previous_throttle: float = run_loop.time_mode.time_throttle
	run_loop.time_mode.update(delta, run_loop.input.fast_pressed, run_loop.input.slow_pressed, run_loop.reward.fever_active)
	var world_scale: float = run_loop.time_mode.get_world_scale()
	if run_loop.input.slow_pressed and not run_loop.input.fast_pressed and previous_throttle > 0.08 and run_loop.player != null and "brake_drift_velocity" in run_loop.player:
		run_loop.player.brake_drift_velocity = maxf(run_loop.player.brake_drift_velocity, run_loop._player_float(&"brake_forward_drift_speed", 400.0) * clampf(previous_throttle, 0.0, 1.0))
	var timer_rate: float = run_loop.time_mode.get_timer_rate() * run_loop._timer_difficulty_multiplier()
	run_loop.run_state.update(delta, timer_rate)
	if run_loop.run_end_coordinator.is_active():
		return
	var normal_speed: float = run_loop._spawn_float(&"base_scroll_speed", 360.0)
	if run_loop.distance_system != null and run_loop.distance_system.has_method("update_distance"):
		run_loop.distance_system.update_distance(delta, timer_rate, world_scale, normal_speed)
	if run_loop.run_loot != null and run_loop.run_loot.has_method("update_loot") and run_loop.run_state != null and "distance_meters" in run_loop.run_state:
		run_loop.run_loot.update_loot(run_loop.run_state.distance_meters)
	if timer_rate > 0.0 and run_loop.reward != null and run_loop.reward.has_method("register_timer_drain"):
		run_loop.reward.register_timer_drain(delta * timer_rate, run_loop.time_mode.speed_mode)
	run_loop.reward.update(delta, run_loop.time_mode.time_throttle, run_loop.time_mode.speed_mode, world_scale)
	if not tutorial_active and run_loop.mission_system != null and run_loop.mission_system.has_method("update"):
		run_loop.mission_system.update(delta)
	if run_loop.time_mode.speed_mode == TimeModeController2D.SpeedMode.FAST and run_loop.reward.combo_stacks > 0:
		var flow_refund := minf(run_loop._reward_float(&"combo_time_refund_cap", 0.55), float(run_loop.reward.combo_stacks) * run_loop._reward_float(&"fast_combo_time_refund_per_stack", 0.045))
		run_loop.run_state.add_time(delta * flow_refund)
	if run_loop.player != null and "fast_overdrive_time" in run_loop.player:
		run_loop.player.fast_overdrive_time = run_loop.time_mode.fast_overdrive_time
	if run_loop.player != null and "fever_active" in run_loop.player:
		run_loop.player.fever_active = run_loop.reward.fever_active
	if run_loop.player != null and "fast_input_pressed" in run_loop.player:
		run_loop.player.fast_input_pressed = run_loop.input.fast_pressed
	if run_loop.feedback != null and run_loop.feedback.has_method("set_overdrive_pressure"):
		var overdrive_pressure: float = run_loop._overdrive_pressure() if run_loop.input.fast_pressed else 0.0
		run_loop.feedback.set_overdrive_pressure(overdrive_pressure)
	run_loop.player.update_player(delta, run_loop.input.vertical_axis, run_loop.time_mode.time_throttle, run_loop._play_rect())
	if run_loop.death_wall != null:
		if tutorial_active and run_loop._tutorial_disables_death_wall():
			run_loop.death_wall.reset(run_loop._play_rect())
		else:
			run_loop.death_wall.update_wall(
				delta,
				run_loop._play_rect(),
				run_loop.time_mode.speed_mode,
				run_loop.time_mode.time_throttle,
				run_loop._difficulty_level(),
				run_loop._player_left_edge(),
				run_loop.player.position,
				run_loop.god_mode
			)
	var scroll_speed: float = normal_speed * world_scale
	var tutorial_stage: int = run_loop.tutorial_system.get_tutorial_stage() if tutorial_active and run_loop.tutorial_system != null and run_loop.tutorial_system.has_method("get_tutorial_stage") else -1
	if not tutorial_active or run_loop._tutorial_spawns_enabled():
		run_loop.spawn.update(delta, run_loop.run_state.survival_time, run_loop._play_rect(), run_loop.reward.fever_active, 1.0, tutorial_active, tutorial_stage)
	for actor in run_loop.entity_container.get_children():
		if actor != null and actor.has_method("update_actor"):
			actor.update_actor(delta, scroll_speed, normal_speed, run_loop.player.position, run_loop._play_rect())
	run_loop.interaction.update(delta)
	if run_loop.timeline_rewind != null:
		run_loop.timeline_rewind.capture(delta)
