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
var interaction: Node
var time_skill: Node
var timeline_rewind: Node
var death_wall: Node
var upgrade_system: Node
var upgrade_choice: Node
var feedback: Node
var audio: Node
var screen_effects: Node
var progression: Node
var god_mode := false
var _upgrade_choice_open := false
var _run_modifiers := {}
var _selected_player_variant: Resource
var _allowed_skill_tree_ids: Array[StringName] = []


func bind(refs: Dictionary) -> void:
	player = refs.get("player")
	entity_container = refs.get("entity_container")
	run_state = refs.get("run_state")
	input = refs.get("input")
	time_mode = refs.get("time_mode")
	reward = refs.get("reward")
	spawn = refs.get("spawn")
	interaction = refs.get("interaction")
	time_skill = refs.get("time_skill")
	timeline_rewind = refs.get("timeline_rewind")
	death_wall = refs.get("death_wall")
	upgrade_system = refs.get("upgrade_system")
	upgrade_choice = refs.get("upgrade_choice")
	feedback = refs.get("feedback")
	audio = refs.get("audio")
	screen_effects = refs.get("screen_effects")
	progression = refs.get("progression")
	_prepare_loadout()

	time_mode.configure(config)
	reward.configure(config, _run_modifiers)
	if reward.has_method("bind_upgrade_system"):
		reward.bind_upgrade_system(upgrade_system)
	spawn.configure(config, catalog)
	if spawn.has_method("bind_upgrade_system"):
		spawn.bind_upgrade_system(upgrade_system)
	if spawn.has_method("apply_run_modifiers"):
		spawn.apply_run_modifiers(_run_modifiers)
	if upgrade_system != null:
		upgrade_system.configure(config, catalog, reward, _allowed_skill_tree_ids)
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


func start_run(show_tutorial := false) -> void:
	for child in entity_container.get_children():
		child.queue_free()
	run_state.reset(config, show_tutorial, _run_modifiers)
	time_mode.reset()
	reward.reset()
	if upgrade_system != null:
		upgrade_system.reset()
	spawn.reset()
	interaction.reset()
	if timeline_rewind != null:
		timeline_rewind.reset()
	if death_wall != null:
		death_wall.reset(_play_rect())
	input.gameplay_input_enabled = true
	player.reset(Vector2(_play_rect().position.x + config.player_home_x, _play_rect().get_center().y))


func _process(delta: float) -> void:
	if config == null or run_state == null or run_state.phase == 5:
		return
	if _upgrade_choice_open:
		return
	if run_state.phase == 3:
		return
	if timeline_rewind != null and timeline_rewind.is_rewinding():
		timeline_rewind.update_rewind(delta)
		return
	var previous_throttle: float = time_mode.time_throttle
	time_mode.update(delta, input.fast_pressed, input.slow_pressed, reward.fever_active)
	var world_scale: float = time_mode.get_world_scale()
	if input.slow_pressed and not input.fast_pressed and previous_throttle > 0.08 and player != null and "brake_drift_velocity" in player:
		player.brake_drift_velocity = maxf(player.brake_drift_velocity, config.brake_forward_drift_speed * clampf(previous_throttle, 0.0, 1.0))
	run_state.update(delta, time_mode.get_timer_rate() * _timer_difficulty_multiplier())
	reward.update(delta, time_mode.time_throttle, time_mode.speed_mode, world_scale)
	if time_mode.speed_mode == 2 and reward.combo_stacks > 0:
		var flow_refund := minf(config.combo_time_refund_cap, float(reward.combo_stacks) * config.fast_combo_time_refund_per_stack)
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
		death_wall.update_wall(delta, _play_rect(), time_mode.speed_mode, time_mode.time_throttle, _difficulty_level(), _player_left_edge(), player.position, god_mode)
	var scroll_speed: float = config.base_scroll_speed * world_scale
	var normal_speed: float = config.base_scroll_speed
	spawn.update(delta, run_state.survival_time, _play_rect(), reward.fever_active)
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


func fill_energy() -> void:
	if reward != null:
		reward.energy = reward.max_energy


func toggle_god_mode() -> void:
	god_mode = not god_mode


func toggle_pause() -> void:
	if _upgrade_choice_open:
		return
	if run_state.phase == 3:
		run_state.set_paused(false)
	else:
		run_state.set_paused(true)


func _on_snap_pressed() -> void:
	if time_skill != null:
		time_skill.try_snap()


func _on_pressure_release_pressed() -> void:
	if player != null and player.has_method("release_brake_pressure_pulse"):
		player.release_brake_pressure_pulse(entity_container, feedback)


func _on_actor_spawned(actor) -> void:
	if actor == null:
		return
	entity_container.add_child(actor)
	actor.despawn_requested.connect(_on_actor_despawn_requested)


func _on_player_died() -> void:
	if god_mode:
		player.lives = player.max_lives
		return
	run_state.finish(&"player_dead")


func _on_run_finished(reason: StringName) -> void:
	input.gameplay_input_enabled = false
	var summary := _build_run_summary(reason)
	if progression != null and progression.has_method("record_run"):
		var score := int(round(float(summary.get("score", 0.0))))
		var previous_best := int(progression.best_score) if "best_score" in progression else 0
		summary["previous_best_score"] = previous_best
		summary["new_best_score"] = score > previous_best
		progression.record_run(score, int(summary.get("coins", 0)))
		if "best_score" in progression:
			summary["best_score"] = progression.best_score
		if "currency" in progression:
			summary["wallet"] = progression.currency
	run_summary_requested.emit(summary)


func _on_upgrade_choices_ready(options: Array) -> void:
	_upgrade_choice_open = true
	if input != null:
		input.gameplay_input_enabled = false
	if player != null and "input_enabled" in player:
		player.input_enabled = false
	if upgrade_choice != null and upgrade_choice.has_method("open"):
		upgrade_choice.open(options)


func _on_upgrade_selected(upgrade_id: StringName) -> void:
	if upgrade_system != null:
		upgrade_system.apply_upgrade(upgrade_id)


func _on_upgrade_applied(_upgrade: Resource) -> void:
	_upgrade_choice_open = false
	if upgrade_choice != null and upgrade_choice.has_method("close"):
		upgrade_choice.close()
	if input != null:
		input.gameplay_input_enabled = true
	if player != null and "input_enabled" in player:
		player.input_enabled = true


func _on_actor_despawn_requested(actor) -> void:
	if is_instance_valid(actor):
		actor.queue_free()


func _on_pickup_collected(actor) -> void:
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
	if god_mode or run_state == null or run_state.phase == 5:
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
	var size := get_viewport().get_visible_rect().size
	if config != null and config.has_method("get_play_rect"):
		return config.get_play_rect(size)
	return Rect2(
		Vector2(config.play_margin_left, config.play_margin_top),
		Vector2(size.x - config.play_margin_left - config.play_margin_right, size.y - config.play_margin_top - config.play_margin_bottom)
	)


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
	var stage_seconds: float = config.difficulty_stage_seconds if "difficulty_stage_seconds" in config else 45.0
	if stage_seconds <= 0.0:
		return 0.0
	return maxf(0.0, run_state.survival_time / stage_seconds)


func _timer_difficulty_multiplier() -> float:
	var max_multiplier: float = config.timer_rate_difficulty_max_multiplier if config != null and "timer_rate_difficulty_max_multiplier" in config else 1.0
	return _difficulty_scale(_difficulty_level(), max_multiplier)


func _difficulty_scale(level: float, max_value: float) -> float:
	level = maxf(0.0, level)
	if max_value <= 1.0:
		return 1.0
	return 1.0 + (max_value - 1.0) * (level / (level + 3.0))


func _prepare_loadout() -> void:
	_run_modifiers = {}
	_selected_player_variant = null
	_allowed_skill_tree_ids.clear()
	if progression == null:
		_allowed_skill_tree_ids.append(&"slow")
		_allowed_skill_tree_ids.append(&"burst")
		return
	if progression.has_method("configure"):
		progression.configure(catalog)
	if progression.has_method("build_run_modifiers"):
		_run_modifiers = progression.build_run_modifiers()
	if progression.has_method("get_selected_player_variant"):
		_selected_player_variant = progression.get_selected_player_variant()
	if progression.has_method("get_equipped_skill_tree_ids"):
		for id in progression.get_equipped_skill_tree_ids():
			_allowed_skill_tree_ids.append(StringName(id))
	if _allowed_skill_tree_ids.is_empty():
		_allowed_skill_tree_ids.append(&"slow")
		_allowed_skill_tree_ids.append(&"burst")


func _overdrive_pressure() -> float:
	if time_mode == null or config == null:
		return 0.0
	return clampf((time_mode.fast_overdrive_time - config.fast_overdrive_grace) / 2.0, 0.0, 1.0)


func _build_run_summary(reason: StringName) -> Dictionary:
	return {
		"reason": String(reason),
		"score": reward.score if reward != null else 0.0,
		"best_score": progression.best_score if progression != null and "best_score" in progression else 0,
		"previous_best_score": progression.best_score if progression != null and "best_score" in progression else 0,
		"new_best_score": false,
		"coins": reward.coins if reward != null else 0,
		"settlement_coins": _settlement_coins(),
		"wallet": progression.currency if progression != null and "currency" in progression else 0,
		"survival_time": run_state.survival_time if run_state != null else 0.0,
		"time_left": run_state.time_left if run_state != null else 0.0,
		"upgrade_level": upgrade_system.level if upgrade_system != null and "level" in upgrade_system else 0,
		"upgrade_count": upgrade_system.acquired_ids.size() if upgrade_system != null and "acquired_ids" in upgrade_system else 0,
		"best_combo": reward.best_combo_stacks if reward != null and "best_combo_stacks" in reward else reward.combo_stacks if reward != null else 0,
	}


func _settlement_coins() -> int:
	if reward == null:
		return 0
	var multiplier := 1.0
	if progression != null and progression.has_method("get_settlement_coin_multiplier"):
		multiplier = progression.get_settlement_coin_multiplier()
	return int(round(float(reward.coins) * multiplier))
