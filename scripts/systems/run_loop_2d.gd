class_name RunLoop2D
extends Node

signal run_summary_requested(score: float, coins: int)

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
var feedback: Node
var audio: Node
var screen_effects: Node
var god_mode := false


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
	feedback = refs.get("feedback")
	audio = refs.get("audio")
	screen_effects = refs.get("screen_effects")

	time_mode.configure(config)
	reward.configure(config)
	spawn.configure(config, catalog)
	interaction.configure(config, {
		"player": player,
		"reward": reward,
		"run_state": run_state,
		"time_mode": time_mode,
		"spawn_system": spawn,
		"feedback": feedback,
		"audio": audio,
		"entity_container": entity_container,
	})
	if time_skill != null:
		time_skill.configure(config, {
			"reward": reward,
			"time_mode": time_mode,
			"interaction": interaction,
			"player": player,
			"feedback": feedback,
			"audio": audio,
		})
	if timeline_rewind != null:
		timeline_rewind.configure(config, {
			"player": player,
			"entity_container": entity_container,
			"reward": reward,
		})
	if feedback != null:
		feedback.configure(config, {"screen_effects": screen_effects})
	if audio != null:
		audio.configure(catalog.audio if catalog != null else null)
	if player != null:
		player.configure(config, _player_texture())
		player.died.connect(_on_player_died)
	if input != null:
		input.snap_pressed.connect(_on_snap_pressed)
		input.burst_pressed.connect(func(): trigger_time_burst(false))
		input.pause_pressed.connect(toggle_pause)
	if spawn != null:
		spawn.actor_spawned.connect(_on_actor_spawned)
	if interaction != null:
		interaction.fever_rewind_requested.connect(_on_fever_rewind_requested)
	if time_mode != null:
		time_mode.burst_requested.connect(trigger_time_burst)
	if reward != null:
		reward.fever_changed.connect(_on_fever_changed)
	if run_state != null:
		run_state.run_finished.connect(_on_run_finished)


func start_run(show_tutorial := false) -> void:
	for child in entity_container.get_children():
		child.queue_free()
	run_state.reset(config, show_tutorial)
	time_mode.reset()
	reward.reset()
	spawn.reset()
	interaction.reset()
	if timeline_rewind != null:
		timeline_rewind.reset()
	input.gameplay_input_enabled = true
	player.reset(Vector2(_play_rect().position.x + config.player_home_x, _play_rect().get_center().y))


func _process(delta: float) -> void:
	if config == null or run_state == null or run_state.phase == 5:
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
	run_state.update(delta, time_mode.get_timer_rate())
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


func toggle_god_mode() -> void:
	god_mode = not god_mode


func toggle_pause() -> void:
	if run_state.phase == 3:
		run_state.set_paused(false)
	else:
		run_state.set_paused(true)


func _on_snap_pressed() -> void:
	if time_skill != null:
		time_skill.try_snap()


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


func _on_run_finished(_reason: StringName) -> void:
	input.gameplay_input_enabled = false
	run_summary_requested.emit(reward.score, reward.coins)


func _on_actor_despawn_requested(actor) -> void:
	if is_instance_valid(actor):
		actor.queue_free()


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


func _play_rect() -> Rect2:
	var size := get_viewport().get_visible_rect().size
	return Rect2(
		Vector2(config.play_margin_left, config.play_margin_top),
		Vector2(size.x - config.play_margin_left - config.play_margin_right, size.y - config.play_margin_top - config.play_margin_bottom)
	)


func _player_texture() -> Texture2D:
	var data: Resource = catalog.find_entity(&"player") if catalog != null else null
	return data.texture if data != null else null


func _overdrive_pressure() -> float:
	if time_mode == null or config == null:
		return 0.0
	return clampf((time_mode.fast_overdrive_time - config.fast_overdrive_grace) / 2.0, 0.0, 1.0)
