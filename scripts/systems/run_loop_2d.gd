class_name RunLoop2D
extends Node

signal run_summary_requested(summary: Dictionary)

@export var config: Resource
@export var catalog: Resource

var player: Node
var entity_container: Node2D
var run_state: Node
var input: Node
var time_mode: Node
var reward: Node
var spawn: Node
var spawn_telegraph: Node
var distance_system: Node
var route_segment: Node
var run_loot: Node
var interaction: Node
var time_skill: Node
var timeline_rewind: Node
var death_wall: Node
var upgrade_system: Node
var upgrade_choice: Node
var tutorial_system: Node
var mission_system: Node
var feedback: Node
var audio: Node
var screen_effects: Node
var progression: Node
var god_mode := false
var _upgrade_choice_open := false
var _upgrade_presentation_active := false
var _upgrade_presentation_options: Array = []
var _upgrade_presentation_timer := 0.0
var _upgrade_resume_buffer_timer := 0.0
var _run_end_sequence_active := false
var _run_end_pending_summary := {}
var _run_end_world_scale := 1.0
var _run_end_fallback_timer := 0.0
var _run_end_fallback_last_ticks_msec := 0.0
var _run_modifiers := {}
var _selected_player_variant: Resource
var _allowed_skill_tree_ids: Array[StringName] = []
var run_config: Resource
var player_config: Resource
var time_config: Resource
var reward_config: Resource
var spawn_config: Resource
var run_telemetry_config: Resource
var loadout_resolver := preload("res://scripts/meta/loadout_resolver_2d.gd").new()
var run_telemetry_debug := RunTelemetryDebugRepository2D.new()
var run_summary_builder := RunSummaryBuilder2D.new()


func bind(refs: Dictionary) -> void:
	player = refs.get("player")
	entity_container = refs.get("entity_container")
	run_state = refs.get("run_state")
	input = refs.get("input")
	time_mode = refs.get("time_mode")
	reward = refs.get("reward")
	spawn = refs.get("spawn")
	spawn_telegraph = refs.get("spawn_telegraph")
	distance_system = refs.get("distance_system")
	route_segment = refs.get("route_segment")
	run_loot = refs.get("run_loot")
	interaction = refs.get("interaction")
	time_skill = refs.get("time_skill")
	timeline_rewind = refs.get("timeline_rewind")
	death_wall = refs.get("death_wall")
	upgrade_system = refs.get("upgrade_system")
	upgrade_choice = refs.get("upgrade_choice")
	tutorial_system = refs.get("tutorial_system")
	mission_system = refs.get("mission_system")
	feedback = refs.get("feedback")
	audio = refs.get("audio")
	screen_effects = refs.get("screen_effects")
	progression = refs.get("progression")
	_configure_subconfigs()
	run_telemetry_debug.configure(run_telemetry_config, progression, catalog)
	_prepare_loadout()

	time_mode.configure(config)
	if distance_system != null and distance_system.has_method("configure"):
		distance_system.configure(config, {
			"run_state": run_state,
		})
	if route_segment != null and route_segment.has_method("configure"):
		route_segment.configure(config, {
			"run_state": run_state,
		})
	if run_loot != null and run_loot.has_method("configure"):
		run_loot.configure(config, {
			"run_state": run_state,
			"route_segment": route_segment,
		})
	reward.configure(config, _run_modifiers)
	if reward.has_method("bind_upgrade_system"):
		reward.bind_upgrade_system(upgrade_system)
	spawn.configure(config, catalog)
	if spawn_telegraph != null and spawn_telegraph.has_method("configure"):
		spawn_telegraph.configure(config)
	if spawn.has_method("bind_upgrade_system"):
		spawn.bind_upgrade_system(upgrade_system)
	if spawn.has_method("bind_route_segment"):
		spawn.bind_route_segment(route_segment)
	if spawn.has_method("apply_run_modifiers"):
		spawn.apply_run_modifiers(_run_modifiers)
	if upgrade_system != null:
		upgrade_system.configure(config, catalog, reward, _allowed_skill_tree_ids)
		if upgrade_system.has_method("apply_run_modifiers"):
			upgrade_system.apply_run_modifiers(_run_modifiers)
	interaction.configure(config, {
		"player": player,
		"reward": reward,
		"run_state": run_state,
		"time_mode": time_mode,
		"spawn_system": spawn,
		"upgrade_system": upgrade_system,
		"feedback": feedback,
		"audio": audio,
		"entity_container": entity_container,
	})
	if interaction.has_method("apply_run_modifiers"):
		interaction.apply_run_modifiers(_run_modifiers)
	if time_skill != null:
		time_skill.configure(config, {
			"reward": reward,
			"time_mode": time_mode,
			"interaction": interaction,
			"player": player,
			"spawn_system": spawn,
			"upgrade_system": upgrade_system,
			"feedback": feedback,
			"audio": audio,
		})
	if timeline_rewind != null:
		timeline_rewind.configure(config, {
			"player": player,
			"entity_container": entity_container,
			"spawn_system": spawn,
			"reward": reward,
		})
	if death_wall != null:
		death_wall.configure(config)
		death_wall.damage_dealt.connect(_on_death_wall_damage)
		death_wall.pulse_requested.connect(_on_death_wall_pulse)
		death_wall.particle_spawned.connect(_on_death_wall_particle)
	if feedback != null:
		feedback.configure(config, {"screen_effects": screen_effects})
	if audio != null:
		audio.configure(catalog.audio if catalog != null else null)
	if player != null:
		player.configure(config, _player_data(), _selected_player_variant, _run_modifiers)
		if player.has_method("bind_upgrade_system"):
			player.bind_upgrade_system(upgrade_system)
		player.died.connect(_on_player_died)
	if input != null:
		input.snap_pressed.connect(_on_snap_pressed)
		input.burst_pressed.connect(func(): trigger_time_burst(false))
		if input.has_signal("pressure_release_pressed"):
			input.pressure_release_pressed.connect(_on_pressure_release_pressed)
		input.pause_pressed.connect(toggle_pause)
	if spawn != null:
		spawn.actor_spawned.connect(_on_actor_spawned)
		if spawn_telegraph != null and spawn.has_signal("spawn_telegraph_requested") and spawn_telegraph.has_method("show_warning"):
			var warning_callback := Callable(spawn_telegraph, "show_warning")
			if not spawn.is_connected("spawn_telegraph_requested", warning_callback):
				spawn.connect("spawn_telegraph_requested", warning_callback)
		if spawn_telegraph != null and spawn.has_signal("spawn_telegraphs_cleared") and spawn_telegraph.has_method("reset"):
			var reset_callback := Callable(spawn_telegraph, "reset")
			if not spawn.is_connected("spawn_telegraphs_cleared", reset_callback):
				spawn.connect("spawn_telegraphs_cleared", reset_callback)
	if interaction != null:
		interaction.fever_rewind_requested.connect(_on_fever_rewind_requested)
		if interaction.has_signal("pickup_collected"):
			interaction.pickup_collected.connect(_on_pickup_collected)
	if time_mode != null:
		time_mode.burst_requested.connect(trigger_time_burst)
	if reward != null:
		reward.fever_changed.connect(_on_fever_changed)
	if upgrade_system != null:
		upgrade_system.upgrade_choices_ready.connect(_on_upgrade_choices_ready)
		upgrade_system.upgrade_applied.connect(_on_upgrade_applied)
	if upgrade_choice != null:
		upgrade_choice.upgrade_selected.connect(_on_upgrade_selected)
	if run_state != null:
		run_state.run_finished.connect(_on_run_finished)
	if tutorial_system != null and tutorial_system.has_method("configure"):
		tutorial_system.configure(config, {
			"overlay": refs.get("tutorial_overlay"),
			"reward": reward,
			"run_state": run_state,
			"time_mode": time_mode,
			"spawn": spawn,
			"upgrade_system": upgrade_system,
			"entity_container": entity_container,
		})
	if mission_system != null and mission_system.has_method("configure"):
		mission_system.configure(config, {
			"reward": reward,
			"progression": progression,
		})


func start_run(show_tutorial := false) -> void:
	_run_end_sequence_active = false
	_run_end_pending_summary.clear()
	_run_end_fallback_timer = 0.0
	_reset_upgrade_presentation_state()
	var should_complete_onboarding_guidance := _should_complete_onboarding_hub_guidance(show_tutorial)
	if run_telemetry_debug != null:
		run_telemetry_debug.reset_run()
	if screen_effects != null and screen_effects.has_method("reset_run_end_sequence"):
		screen_effects.reset_run_end_sequence()
	if mission_system != null and mission_system.has_method("flush_progress"):
		mission_system.flush_progress()
	for child in entity_container.get_children():
		child.queue_free()
	run_state.reset(config, show_tutorial, _run_modifiers)
	if distance_system != null and distance_system.has_method("reset"):
		distance_system.reset()
	if route_segment != null and route_segment.has_method("reset"):
		route_segment.reset()
	if run_loot != null and run_loot.has_method("reset"):
		run_loot.reset()
	time_mode.reset()
	reward.reset()
	if upgrade_system != null:
		upgrade_system.reset()
	if spawn_telegraph != null and spawn_telegraph.has_method("reset"):
		spawn_telegraph.reset()
	spawn.reset()
	interaction.reset()
	if timeline_rewind != null:
		timeline_rewind.reset()
	if death_wall != null:
		death_wall.reset(_play_rect())
	if tutorial_system != null:
		if show_tutorial and tutorial_system.has_method("start"):
			tutorial_system.start()
		elif tutorial_system.has_method("stop"):
			tutorial_system.stop()
	if mission_system != null:
		if show_tutorial and mission_system.has_method("stop"):
			mission_system.stop()
		elif mission_system.has_method("start_run"):
			mission_system.start_run()
	if should_complete_onboarding_guidance:
		progression.complete_onboarding_hub_guidance()
	input.gameplay_input_enabled = true
	player.reset(Vector2(_play_rect().position.x + _player_float(&"player_home_x", 180.0), _play_rect().get_center().y))


func finish_tutorial_into_play() -> void:
	_reset_upgrade_presentation_state()
	if upgrade_choice != null and upgrade_choice.has_method("close"):
		upgrade_choice.close()
	if tutorial_system != null and tutorial_system.has_method("stop"):
		tutorial_system.stop()
	if run_state != null and run_state.has_method("start_playing_from_tutorial"):
		run_state.start_playing_from_tutorial(config, _run_modifiers)
	if input != null:
		input.gameplay_input_enabled = true
	if player != null and "input_enabled" in player:
		player.input_enabled = true


func _process(delta: float) -> void:
	if _run_end_sequence_active:
		_update_run_end_sequence(delta)
		return
	if config == null or run_state == null or run_state.phase == RunState2D.Phase.GAME_OVER:
		return
	if _upgrade_presentation_active:
		_update_upgrade_presentation(delta)
		return
	if _upgrade_resume_buffer_timer > 0.0:
		_update_upgrade_resume_buffer(delta)
		return
	if _upgrade_choice_open:
		return
	if run_state.phase == RunState2D.Phase.PAUSED:
		return
	if timeline_rewind != null and timeline_rewind.is_rewinding():
		timeline_rewind.update_rewind(delta)
		return
	var tutorial_active: bool = run_state.phase == RunState2D.Phase.TUTORIAL
	var previous_throttle: float = time_mode.time_throttle
	time_mode.update(delta, input.fast_pressed, input.slow_pressed, reward.fever_active)
	var world_scale: float = time_mode.get_world_scale()
	if input.slow_pressed and not input.fast_pressed and previous_throttle > 0.08 and player != null and "brake_drift_velocity" in player:
		player.brake_drift_velocity = maxf(player.brake_drift_velocity, _player_float(&"brake_forward_drift_speed", 400.0) * clampf(previous_throttle, 0.0, 1.0))
	var timer_rate: float = time_mode.get_timer_rate() * _timer_difficulty_multiplier()
	run_state.update(delta, timer_rate)
	if _run_end_sequence_active:
		return
	var normal_speed: float = _spawn_float(&"base_scroll_speed", 360.0)
	if distance_system != null and distance_system.has_method("update_distance"):
		distance_system.update_distance(delta, timer_rate, world_scale, normal_speed)
	if run_loot != null and run_loot.has_method("update_loot") and run_state != null and "distance_meters" in run_state:
		run_loot.update_loot(run_state.distance_meters)
	if timer_rate > 0.0 and reward != null and reward.has_method("register_timer_drain"):
		reward.register_timer_drain(delta * timer_rate, time_mode.speed_mode)
	reward.update(delta, time_mode.time_throttle, time_mode.speed_mode, world_scale)
	if not tutorial_active and mission_system != null and mission_system.has_method("update"):
		mission_system.update(delta)
	if time_mode.speed_mode == TimeModeController2D.SpeedMode.FAST and reward.combo_stacks > 0:
		var flow_refund := minf(_reward_float(&"combo_time_refund_cap", 0.55), float(reward.combo_stacks) * _reward_float(&"fast_combo_time_refund_per_stack", 0.045))
		run_state.add_time(delta * flow_refund)
	if player != null and "fast_overdrive_time" in player:
		player.fast_overdrive_time = time_mode.fast_overdrive_time
	if player != null and "fever_active" in player:
		player.fever_active = reward.fever_active
	if player != null and "fast_input_pressed" in player:
		player.fast_input_pressed = input.fast_pressed
	if feedback != null and feedback.has_method("set_overdrive_pressure"):
		var overdrive_pressure := _overdrive_pressure() if input.fast_pressed else 0.0
		feedback.set_overdrive_pressure(overdrive_pressure)
	player.update_player(delta, input.vertical_axis, time_mode.time_throttle, _play_rect())
	if death_wall != null:
		if tutorial_active and _tutorial_disables_death_wall():
			death_wall.reset(_play_rect())
		else:
			death_wall.update_wall(delta, _play_rect(), time_mode.speed_mode, time_mode.time_throttle, _difficulty_level(), _player_left_edge(), player.position, god_mode)
	var scroll_speed: float = normal_speed * world_scale
	var tutorial_stage: int = tutorial_system.get_tutorial_stage() if tutorial_active and tutorial_system != null and tutorial_system.has_method("get_tutorial_stage") else -1
	if not tutorial_active or _tutorial_spawns_enabled():
		spawn.update(delta, run_state.survival_time, _play_rect(), reward.fever_active, 1.0, tutorial_active, tutorial_stage)
	for actor in entity_container.get_children():
		if actor != null and actor.has_method("update_actor"):
			actor.update_actor(delta, scroll_speed, normal_speed, player.position, _play_rect())
	interaction.update(delta)
	if timeline_rewind != null:
		timeline_rewind.capture(delta)


func trigger_time_burst(force := false) -> void:
	if time_skill != null:
		time_skill.trigger_burst(force or god_mode)


func add_score(amount: float) -> void:
	if reward != null:
		reward.score += amount


func add_time(amount: float) -> void:
	if run_state != null:
		run_state.add_time(amount)


func add_coins(amount: int) -> void:
	if reward != null:
		reward.coins += maxi(0, amount)


func fill_energy() -> void:
	if reward != null:
		reward.energy = reward.max_energy


func restore_player_health() -> void:
	if player != null and player.has_method("restore_full_health"):
		player.restore_full_health()


func force_upgrade_choice() -> void:
	if is_world_motion_locked():
		return
	if run_state == null or run_state.phase == RunState2D.Phase.GAME_OVER:
		return
	if upgrade_system != null and upgrade_system.has_method("force_level_up_for_debug"):
		upgrade_system.force_level_up_for_debug()


func toggle_god_mode() -> void:
	god_mode = not god_mode


func toggle_pause() -> void:
	if _run_end_sequence_active:
		return
	if is_world_motion_locked():
		return
	if _upgrade_choice_open:
		return
	if run_state.phase == RunState2D.Phase.PAUSED:
		run_state.set_paused(false)
	else:
		run_state.set_paused(true)


func _on_snap_pressed() -> void:
	if time_skill != null:
		time_skill.try_snap(_play_rect(), input.vertical_axis if input != null else 0.0)


func _on_pressure_release_pressed() -> void:
	if player != null and player.has_method("release_brake_pressure_pulse"):
		player.release_brake_pressure_pulse(entity_container, feedback)


func _on_actor_spawned(actor) -> void:
	if actor == null:
		return
	entity_container.add_child(actor)
	actor.despawn_requested.connect(_on_actor_despawn_requested)
	if run_telemetry_debug != null:
		run_telemetry_debug.register_actor_spawned(actor)


func _on_player_died() -> void:
	if god_mode:
		player.lives = player.max_lives
		return
	if run_state != null and run_state.phase == RunState2D.Phase.TUTORIAL:
		if player != null and player.has_method("restore_full_health"):
			player.restore_full_health()
		return
	run_state.finish(&"player_dead")


func _on_run_finished(reason: StringName) -> void:
	input.gameplay_input_enabled = false
	if player != null and "input_enabled" in player:
		player.input_enabled = false
	if interaction != null and interaction.has_method("set_interactions_enabled"):
		interaction.set_interactions_enabled(false)
	if upgrade_choice != null and upgrade_choice.has_method("close"):
		upgrade_choice.close()
	_reset_upgrade_presentation_state()
	var should_queue_onboarding_guidance := _should_queue_onboarding_hub_guidance()
	if mission_system != null:
		if mission_system.has_method("finish_run"):
			mission_system.finish_run()
		elif mission_system.has_method("flush_progress"):
			mission_system.flush_progress()
	var summary := _build_run_summary(reason)
	if progression != null and progression.has_method("record_run"):
		var score := int(round(float(summary.get("score", 0.0))))
		var previous_best := int(progression.best_score) if "best_score" in progression else 0
		summary["previous_best_score"] = previous_best
		summary["new_best_score"] = score > previous_best
		var meta_gains = progression.record_run(score, int(summary.get("coins", 0)), summary)
		if meta_gains is Dictionary:
			summary["meta_gains"] = meta_gains
		if "best_score" in progression:
			summary["best_score"] = progression.best_score
		if "currency" in progression:
			summary["wallet"] = progression.currency
		if progression.has_method("get_pilot_level_state"):
			summary["pilot"] = progression.get_pilot_level_state()
		if progression.has_method("get_next_goal_hint"):
			summary["next_goal"] = progression.get_next_goal_hint()
		if should_queue_onboarding_guidance and progression.has_method("mark_onboarding_hub_guidance_pending"):
			progression.mark_onboarding_hub_guidance_pending()
		if progression.has_method("is_onboarding_hub_guidance_pending"):
			summary["onboarding_hub_guidance_pending"] = progression.is_onboarding_hub_guidance_pending()
	if run_telemetry_debug != null:
		run_telemetry_debug.record_run(summary, _run_telemetry_context())
	_begin_run_end_sequence(summary)


func _should_queue_onboarding_hub_guidance() -> bool:
	if progression == null or not ("tutorial_completed" in progression) or not progression.tutorial_completed:
		return false
	if progression.has_method("is_onboarding_hub_guidance_pending") and progression.is_onboarding_hub_guidance_pending():
		return false
	if progression.has_method("is_onboarding_hub_guidance_completed") and progression.is_onboarding_hub_guidance_completed():
		return false
	return true


func _should_complete_onboarding_hub_guidance(show_tutorial: bool) -> bool:
	if show_tutorial or progression == null or not progression.has_method("is_onboarding_hub_guidance_pending"):
		return false
	return progression.is_onboarding_hub_guidance_pending()


func is_run_end_sequence_active() -> bool:
	return _run_end_sequence_active


func is_world_motion_locked() -> bool:
	return _upgrade_presentation_active or _upgrade_choice_open or _upgrade_resume_buffer_timer > 0.0


func _begin_run_end_sequence(summary: Dictionary) -> void:
	if _run_end_sequence_active:
		return
	_run_end_pending_summary = summary.duplicate(true)
	_run_end_sequence_active = true
	_run_end_world_scale = time_mode.get_world_scale() if time_mode != null and time_mode.has_method("get_world_scale") else 1.0
	_run_end_fallback_timer = _visual_float(&"run_end_sequence_duration", 2.0)
	_run_end_fallback_last_ticks_msec = float(Time.get_ticks_msec())
	if screen_effects != null and screen_effects.has_method("request_run_end_sequence"):
		var callback := Callable(self, "_finish_run_end_sequence")
		if screen_effects.has_signal("run_end_sequence_finished") and not screen_effects.is_connected("run_end_sequence_finished", callback):
			screen_effects.connect("run_end_sequence_finished", callback, CONNECT_ONE_SHOT)
		screen_effects.request_run_end_sequence(
			_visual_float(&"run_end_sequence_duration", 2.0),
			_visual_float(&"run_end_time_scale", 0.22),
			_visual_float(&"run_end_target_saturation", 0.0)
		)
	else:
		_update_run_end_fallback_timer()


func _update_run_end_sequence(delta: float) -> void:
	var play_rect := _play_rect()
	var normal_speed: float = _spawn_float(&"base_scroll_speed", 360.0)
	var scroll_speed: float = normal_speed * _run_end_world_scale
	var player_pos := play_rect.get_center()
	var throttle := 0.0
	if player != null:
		if "position" in player:
			player_pos = player.position
		if time_mode != null and "time_throttle" in time_mode:
			throttle = time_mode.time_throttle
		if player.has_method("update_player"):
			player.update_player(delta, 0.0, throttle, play_rect)
	if entity_container != null:
		for actor in entity_container.get_children():
			if actor != null and actor.has_method("update_actor"):
				actor.update_actor(delta, scroll_speed, normal_speed, player_pos, play_rect)
	if screen_effects == null or not screen_effects.has_method("request_run_end_sequence"):
		_update_run_end_fallback_timer()


func _update_run_end_fallback_timer() -> void:
	var now := float(Time.get_ticks_msec())
	var real_delta := minf(maxf((now - _run_end_fallback_last_ticks_msec) / 1000.0, 0.0), 0.15)
	_run_end_fallback_last_ticks_msec = now
	_run_end_fallback_timer = maxf(0.0, _run_end_fallback_timer - real_delta)
	if _run_end_fallback_timer <= 0.0:
		_finish_run_end_sequence()


func _finish_run_end_sequence() -> void:
	if not _run_end_sequence_active:
		return
	_run_end_sequence_active = false
	var summary := _run_end_pending_summary.duplicate(true)
	_run_end_pending_summary.clear()
	run_summary_requested.emit(summary)


func _on_upgrade_choices_ready(options: Array) -> void:
	_upgrade_presentation_options = options.duplicate()
	_upgrade_presentation_timer = 0.0
	_upgrade_presentation_active = true
	_upgrade_choice_open = false
	_set_upgrade_controls_locked(true)


func _update_upgrade_presentation(delta: float) -> void:
	_set_upgrade_controls_locked(true)
	var open_delay := _upgrade_presentation_open_delay()
	_update_upgrade_slow_world(delta, _upgrade_presentation_world_scale_for(open_delay))
	_upgrade_presentation_timer += maxf(0.0, delta)
	if _upgrade_presentation_timer < open_delay:
		return
	_upgrade_presentation_active = false
	_upgrade_choice_open = true
	if upgrade_choice != null and upgrade_choice.has_method("open"):
		upgrade_choice.open(_upgrade_presentation_options, _run_float(&"upgrade_choice_enter_seconds", 0.18))


func _update_upgrade_resume_buffer(delta: float) -> void:
	_set_upgrade_controls_locked(true)
	_update_upgrade_slow_world(delta, clampf(_run_float(&"upgrade_presentation_world_scale", 0.08), 0.0, 1.0))
	_upgrade_resume_buffer_timer = maxf(0.0, _upgrade_resume_buffer_timer - maxf(0.0, delta))
	if _upgrade_resume_buffer_timer > 0.0:
		return
	if not _upgrade_presentation_active and not _upgrade_choice_open:
		_set_upgrade_controls_locked(false)


func _update_upgrade_slow_world(delta: float, world_scale: float) -> void:
	var play_rect := _play_rect()
	var slow_scale := clampf(world_scale, 0.0, 1.0)
	var scaled_delta := maxf(0.0, delta) * slow_scale
	var normal_speed := _spawn_float(&"base_scroll_speed", 360.0)
	var player_pos := play_rect.get_center()
	var throttle := 0.0
	if player != null:
		if "position" in player:
			player_pos = player.position
		if time_mode != null and "time_throttle" in time_mode:
			throttle = time_mode.time_throttle
		if player.has_method("update_player"):
			player.update_player(scaled_delta, 0.0, throttle, play_rect)
	if entity_container == null:
		return
	for actor in entity_container.get_children():
		if actor != null and actor.has_method("update_actor"):
			actor.update_actor(scaled_delta, normal_speed, normal_speed, player_pos, play_rect)


func _upgrade_presentation_open_delay() -> float:
	return maxf(
		_run_float(&"upgrade_hitstop_seconds", 0.0),
		_run_float(&"upgrade_choice_open_delay", 1.0)
	)


func _upgrade_presentation_world_scale_for(open_delay: float) -> float:
	var target_scale := clampf(_run_float(&"upgrade_presentation_world_scale", 0.08), 0.0, 1.0)
	if open_delay <= 0.0:
		return target_scale
	var progress := clampf(_upgrade_presentation_timer / open_delay, 0.0, 1.0)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	return lerpf(1.0, target_scale, eased)


func _on_upgrade_selected(upgrade_id: StringName) -> void:
	if upgrade_system != null:
		upgrade_system.apply_upgrade(upgrade_id)


func _on_upgrade_applied(_upgrade: Resource) -> void:
	_upgrade_choice_open = false
	if upgrade_choice != null and upgrade_choice.has_method("close"):
		upgrade_choice.close(_run_float(&"upgrade_choice_exit_seconds", 0.12))
	_upgrade_resume_buffer_timer = _run_float(&"upgrade_choice_exit_seconds", 0.12) + _run_float(&"upgrade_resume_grace_seconds", 0.25)
	if _upgrade_resume_buffer_timer <= 0.0:
		_set_upgrade_controls_locked(false)


func _set_upgrade_controls_locked(locked: bool) -> void:
	if input != null:
		input.gameplay_input_enabled = not locked
	if player != null and "input_enabled" in player:
		player.input_enabled = not locked


func _reset_upgrade_presentation_state() -> void:
	_upgrade_choice_open = false
	_upgrade_presentation_active = false
	_upgrade_presentation_options.clear()
	_upgrade_presentation_timer = 0.0
	_upgrade_resume_buffer_timer = 0.0


func _on_actor_despawn_requested(actor) -> void:
	if is_instance_valid(actor):
		actor.queue_free()


func _on_pickup_collected(actor) -> void:
	if run_loot != null and run_loot.has_method("collect_pickup") and actor != null and actor.data != null:
		run_loot.collect_pickup(actor.data)
	if timeline_rewind != null and timeline_rewind.has_method("mark_collected_actor"):
		timeline_rewind.mark_collected_actor(actor)


func _on_fever_changed(active: bool) -> void:
	if active and feedback != null:
		feedback.fever()


func _on_fever_rewind_requested(_actor) -> void:
	if timeline_rewind == null or timeline_rewind.is_rewinding():
		return
	input.gameplay_input_enabled = false
	player.input_enabled = false
	interaction.set_interactions_enabled(false)
	if feedback != null:
		if feedback.has_method("rewind"):
			feedback.rewind()
		else:
			feedback.hit()
	if timeline_rewind.request_rewind():
		timeline_rewind.rewind_finished.connect(_on_fever_rewind_finished, CONNECT_ONE_SHOT)
	else:
		_on_fever_rewind_finished()


func _on_fever_rewind_finished() -> void:
	if time_mode != null and time_mode.has_method("reset_throttle_after_rewind"):
		time_mode.reset_throttle_after_rewind()
	if input != null and input.has_method("suppress_fast_until_released"):
		input.suppress_fast_until_released()
	input.gameplay_input_enabled = true
	player.input_enabled = true
	if player != null and player.has_method("clear_time_motion_after_rewind"):
		player.clear_time_motion_after_rewind()
	interaction.reset()
	if feedback != null and feedback.has_method("post_rewind_slow_motion"):
		feedback.post_rewind_slow_motion()


func _on_death_wall_damage(amount: float) -> void:
	if god_mode or run_state == null or run_state.phase == RunState2D.Phase.GAME_OVER:
		return
	run_state.time_left = maxf(0.0, run_state.time_left - amount)
	if run_state.time_left <= 0.0:
		run_state.finish(&"death_wall")


func _on_death_wall_pulse(duration: float, strength: float) -> void:
	if feedback != null and feedback.has_method("pulse"):
		feedback.pulse(duration, strength)


func _on_death_wall_particle(pos: Vector2, vel: Vector2, color: Color, life: float) -> void:
	if feedback != null and feedback.has_method("spawn_death_wall_particle"):
		feedback.spawn_death_wall_particle(pos, vel, color, life)


func _play_rect() -> Rect2:
	var viewport_size := get_viewport().get_visible_rect().size
	if config != null and config.has_method("get_play_rect"):
		return config.get_play_rect(viewport_size)
	return Rect2(Vector2.ZERO, viewport_size)


func _player_data() -> Resource:
	return catalog.find_entity(&"player") if catalog != null else null


func _player_left_edge() -> float:
	if player == null:
		return INF
	if player != null and player.has_method("get_active_collision_size"):
		return player.position.x - player.get_active_collision_size().x * 0.5
	return player.position.x


func _difficulty_level() -> float:
	if config == null or run_state == null:
		return 0.0
	var stage_seconds := _run_float(&"difficulty_stage_seconds", 45.0)
	if stage_seconds <= 0.0:
		return 0.0
	return maxf(0.0, run_state.survival_time / stage_seconds)


func _timer_difficulty_multiplier() -> float:
	var max_multiplier := _run_float(&"timer_rate_difficulty_max_multiplier", 1.0)
	return _difficulty_scale(_difficulty_level(), max_multiplier)


func _difficulty_scale(level: float, max_value: float) -> float:
	level = maxf(0.0, level)
	if max_value <= 1.0:
		return 1.0
	return 1.0 + (max_value - 1.0) * (level / (level + 3.0))


func _prepare_loadout() -> void:
	_allowed_skill_tree_ids.clear()
	var loadout := loadout_resolver.resolve(catalog, progression, _resource_property(config, &"meta_progression_config", null) as Resource)
	_run_modifiers = loadout.get("run_modifiers", {})
	_selected_player_variant = loadout.get("player_variant", null)
	for id in loadout.get("skill_tree_ids", []):
		_allowed_skill_tree_ids.append(StringName(id))


func _overdrive_pressure() -> float:
	if time_mode == null or config == null:
		return 0.0
	return clampf(
		(time_mode.fast_overdrive_time - _time_float(&"fast_overdrive_grace", 1.25))
			/ maxf(0.01, _time_float(&"fast_overdrive_ramp_seconds", 2.0)),
		0.0,
		1.0
	)


func _build_run_summary(reason: StringName) -> Dictionary:
	return run_summary_builder.build(reason, {
		"reward": reward,
		"progression": progression,
		"run_state": run_state,
		"route_segment": route_segment,
		"run_loot": run_loot,
		"upgrade_system": upgrade_system,
		"mission_system": mission_system,
		"catalog": catalog,
	}, {
		"selected_player_variant": _selected_player_variant,
		"skill_tree_ids": _allowed_skill_tree_ids,
	})


func _configure_subconfigs() -> void:
	run_config = _resource_property(config, &"run_balance_config", config) as Resource
	player_config = _resource_property(config, &"player_tuning_config", config) as Resource
	time_config = _resource_property(config, &"time_mode_config", config) as Resource
	reward_config = _resource_property(config, &"reward_config", config) as Resource
	spawn_config = _resource_property(config, &"spawn_tuning_config", config) as Resource
	run_telemetry_config = _resource_property(config, &"run_telemetry_config", null) as Resource


func _run_telemetry_context() -> Dictionary:
	var selected_id := ""
	if progression != null and "selected_player_variant_id" in progression:
		selected_id = String(progression.selected_player_variant_id)
	elif _selected_player_variant != null:
		selected_id = String(_resource_property(_selected_player_variant, &"id", ""))
	return {
		"scene_path": get_tree().current_scene.scene_file_path if get_tree().current_scene != null else "",
		"god_mode": god_mode,
		"selected_player_variant_id": selected_id,
		"allowed_skill_tree_ids": _string_name_array_to_strings(_allowed_skill_tree_ids),
	}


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


func _run_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(run_config, property, fallback))


func _player_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(player_config, property, fallback))


func _time_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(time_config, property, fallback))


func _reward_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(reward_config, property, fallback))


func _spawn_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(spawn_config, property, fallback))


func _visual_float(property: StringName, fallback: float) -> float:
	var visual_config := _resource_property(config, &"feedback_visual_config", null) as Resource
	return float(_resource_property(visual_config, property, fallback))


func _tutorial_disables_death_wall() -> bool:
	return tutorial_system != null and tutorial_system.has_method("disables_death_wall") and tutorial_system.disables_death_wall()


func _tutorial_spawns_enabled() -> bool:
	return tutorial_system != null and tutorial_system.has_method("spawns_enabled") and tutorial_system.spawns_enabled()
