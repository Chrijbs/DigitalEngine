class_name RunLoop2D
extends Node

signal run_summary_requested(summary: Dictionary)

const RunSystemBindingCoordinator := preload("res://scripts/systems/run_system_binding_coordinator_2d.gd")
const RunStartCoordinator := preload("res://scripts/systems/run_start_coordinator_2d.gd")
const RunEndCoordinator := preload("res://scripts/systems/run_end_coordinator_2d.gd")
const UpgradePresentationCoordinator := preload("res://scripts/systems/upgrade_presentation_coordinator_2d.gd")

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
var system_binding_coordinator := RunSystemBindingCoordinator.new()
var run_start_coordinator := RunStartCoordinator.new()
var run_end_coordinator := RunEndCoordinator.new()
var upgrade_presentation_coordinator := UpgradePresentationCoordinator.new()


func bind(refs: Dictionary) -> void:
	system_binding_coordinator.bind_run(self, refs)


func start_run(show_tutorial := false) -> void:
	run_start_coordinator.start_run(self, show_tutorial)


func finish_tutorial_into_play() -> void:
	upgrade_presentation_coordinator.reset()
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
	if run_end_coordinator.is_active():
		run_end_coordinator.update(self, delta)
		return
	if config == null or run_state == null or run_state.phase == RunState2D.Phase.GAME_OVER:
		return
	if upgrade_presentation_coordinator.consume_process(self, delta):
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
	if run_end_coordinator.is_active():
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
	if run_end_coordinator.is_active():
		return
	if is_world_motion_locked():
		return
	if upgrade_presentation_coordinator.is_choice_open():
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
	run_end_coordinator.handle_run_finished(self, reason)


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
	return run_end_coordinator.is_active()


func is_world_motion_locked() -> bool:
	return upgrade_presentation_coordinator.is_world_motion_locked()


func _emit_run_summary_requested(summary: Dictionary) -> void:
	run_summary_requested.emit(summary)


func _on_upgrade_choices_ready(options: Array) -> void:
	upgrade_presentation_coordinator.on_choices_ready(self, options)


func _on_upgrade_choices_rerolled(options: Array) -> void:
	upgrade_presentation_coordinator.on_choices_rerolled(self, options)


func _on_upgrade_selected(upgrade_id: StringName) -> void:
	if upgrade_system != null:
		upgrade_system.apply_upgrade(upgrade_id)


func _on_upgrade_reroll_requested() -> void:
	if upgrade_system != null and upgrade_system.has_method("reroll_choices"):
		upgrade_system.reroll_choices()


func _on_upgrade_applied(_upgrade: Resource) -> void:
	upgrade_presentation_coordinator.on_upgrade_applied(self)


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


func _on_fast_overdrive_forced_recovery() -> void:
	if input != null and input.has_method("suppress_fast_until_released"):
		input.suppress_fast_until_released()
	if feedback != null and feedback.has_method("fast_overdrive_forced_recovery"):
		feedback.fast_overdrive_forced_recovery()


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
