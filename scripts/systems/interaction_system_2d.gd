class_name InteractionSystem2D
extends Node

signal actor_removed(actor)
signal fever_rewind_requested(actor)
signal pickup_collected(actor)

var config: Resource
var player: Node
var reward: Node
var run_state: Node
var time_mode: Node
var spawn_system: Node
var upgrade_system: Node
var feedback: Node
var audio: Node
var entity_container: Node2D
var grazed_ids := {}
var policy := preload("res://scripts/systems/interaction_policy_2d.gd").new()
var visual_config: Resource
var pickup_spawn_config: Resource
var reward_config: Resource
var run_config: Resource
var player_config: Resource
var interactions_enabled := true
var run_modifiers := {}
var time_shard_absorb_window_timer := 0.0
var time_shard_chain_timer := 0.0
var time_shard_chain_count := 0
var boost_gate_chain_timer := 0.0
var boost_gate_chain_count := 0


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	player = refs.get("player")
	reward = refs.get("reward")
	run_state = refs.get("run_state")
	time_mode = refs.get("time_mode")
	spawn_system = refs.get("spawn_system")
	upgrade_system = refs.get("upgrade_system")
	feedback = refs.get("feedback")
	audio = refs.get("audio")
	entity_container = refs.get("entity_container")
	visual_config = _resource_property(config, &"feedback_visual_config", null) as Resource
	pickup_spawn_config = _resource_property(config, &"pickup_spawn_config", null) as Resource
	reward_config = _resource_property(config, &"reward_config", config) as Resource
	run_config = _resource_property(config, &"run_balance_config", config) as Resource
	player_config = _resource_property(config, &"player_tuning_config", config) as Resource
	if player != null:
		player.area_entered.connect(_on_player_area_entered)
		player.grazed.connect(_on_player_grazed)


func apply_run_modifiers(modifiers: Dictionary) -> void:
	run_modifiers = modifiers


func reset() -> void:
	grazed_ids.clear()
	interactions_enabled = true
	time_shard_absorb_window_timer = 0.0
	time_shard_chain_timer = 0.0
	time_shard_chain_count = 0
	boost_gate_chain_timer = 0.0
	boost_gate_chain_count = 0


func set_interactions_enabled(enabled: bool) -> void:
	interactions_enabled = enabled


func update(delta: float) -> void:
	time_shard_absorb_window_timer = maxf(0.0, time_shard_absorb_window_timer - delta)
	time_shard_chain_timer = maxf(0.0, time_shard_chain_timer - delta)
	if time_shard_chain_timer <= 0.0:
		time_shard_chain_count = 0
	boost_gate_chain_timer = maxf(0.0, boost_gate_chain_timer - delta)
	if boost_gate_chain_timer <= 0.0:
		boost_gate_chain_count = 0
	if player == null or not interactions_enabled:
		return
	for actor in _actors():
		if actor.data == null:
			continue
		if policy.is_gravity_field(actor.data):
			_apply_gravity(actor, delta)
		elif policy.is_coin(actor.data):
			actor.modulate = Color.WHITE
			_apply_magnet(actor, _pickup_float(&"coin_magnet_range", 160.0) * _coin_magnet_range_multiplier(), _pickup_float(&"coin_magnet_speed_multiplier", 1.0))
		elif policy.is_cargo_pickup(actor.data):
			actor.modulate = Color.WHITE
			_apply_magnet(actor, _pickup_float(&"cargo_magnet_range", 120.0) * _cargo_magnet_range_multiplier(), _pickup_float(&"coin_magnet_speed_multiplier", 1.0))
		elif policy.is_slow_collect_pickup(actor.data):
			var absorption_active := _is_slow_pickup_absorption_committed(actor) or _try_commit_slow_pickup_absorption(actor)
			actor.modulate = Color.WHITE if absorption_active else _visual_color(&"unavailable_pickup_tint", Color(0.35, 0.35, 0.35, 1.0))
			if absorption_active:
				_apply_magnet(actor, _slow_pickup_magnet_range(actor), _pickup_float(&"regular_magnet_speed_multiplier", 7.0), true)
				_collect_slow_pickup_if_reached(actor)


func clear_hazards_for_burst() -> int:
	if config == null:
		return 0
	var cleared := 0
	var shard_positions: Array[Vector2] = []
	for actor in _actors():
		if actor.data == null:
			continue
		if policy.is_hazard(actor.data):
			cleared += 1
			if (_has_upgrade(&"burst_shard_absorb") or _has_upgrade(&"red_pressure_blast")) and actor.data.burst_drops_time_shard:
				shard_positions.append(actor.position)
			if feedback != null and feedback.has_method("spawn_burst_shatter"):
				feedback.spawn_burst_shatter(actor.position)
			_remove_actor(actor)
	if spawn_system != null:
		for pos in _burst_shard_positions(shard_positions):
			spawn_system.spawn_entity(&"time_shard", pos)
		if _has_upgrade(&"burst_greed_window") and spawn_system.has_method("start_burst_greed_window"):
			spawn_system.start_burst_greed_window(cleared, _upgrade_params(&"burst_greed_window"))
	return cleared


func _burst_shard_positions(source_positions: Array[Vector2]) -> Array[Vector2]:
	if source_positions.is_empty() or not _has_upgrade(&"red_pressure_blast"):
		return source_positions
	var pressure_state: Dictionary = player.get_brake_pressure_state() if player != null and player.has_method("get_brake_pressure_state") else {}
	var pressure_ratio := clampf(
		float(pressure_state.get("current", 0.0)) / maxf(1.0, float(pressure_state.get("max", 1.0))),
		0.0,
		1.0
	)
	var params := _upgrade_params(&"red_pressure_blast")
	var spacing := lerpf(
		_param_float(params, "max_spacing", 54.0),
		_param_float(params, "min_spacing", 20.0),
		pressure_ratio
	)
	var forward_offset := _param_float(params, "forward_offset", 110.0)
	var center := Vector2.ZERO
	if player is Node2D:
		center = (player as Node2D).position + Vector2(forward_offset, 0.0)
	var result: Array[Vector2] = []
	var half := float(source_positions.size() - 1) * 0.5
	for i in range(source_positions.size()):
		result.append(center + Vector2(float(i) * spacing * 0.35, (float(i) - half) * spacing))
	return result


func _on_player_area_entered(area: Area2D) -> void:
	if not interactions_enabled:
		return
	var actor := area
	if actor == null or actor.data == null:
		return
	if policy.is_hazard(actor.data):
		if reward != null and reward.fever_active:
			fever_rewind_requested.emit(actor)
			return
		player.take_damage(actor.data.damage)
		reward.register_hit()
		if feedback != null:
			feedback.hit(player.position)
			if feedback.has_method("spawn_explosion"):
				feedback.spawn_explosion(player.position, _visual_color(&"hit_explosion_color", Color(1.0, 0.25, 0.2)))
		if audio != null:
			audio.play_hit()
	elif policy.is_collectible(actor.data):
		_collect(actor)


func _on_player_grazed(actor) -> void:
	if not interactions_enabled:
		return
	if player != null and player.has_method("can_gain_graze_reward") and not player.can_gain_graze_reward():
		return
	if actor == null or actor.data == null or not policy.is_hazard(actor.data):
		return
	if grazed_ids.has(actor.get_instance_id()):
		return
	grazed_ids[actor.get_instance_id()] = true
	reward.register_graze(time_mode.speed_mode if time_mode != null else 1)
	if feedback != null and feedback.has_method("graze_slow_motion"):
		feedback.graze_slow_motion()
	if audio != null:
		audio.play_graze()
	if feedback != null and feedback.has_method("spawn_graze"):
		feedback.spawn_graze(actor.position, time_mode != null and time_mode.speed_mode == TimeModeController2D.SpeedMode.SLOW)
	if _has_upgrade(&"magnet_graze_coin") and spawn_system != null:
		var params := _upgrade_params(&"magnet_graze_coin")
		var count := int(params.get("coin_count", 1))
		for i in range(maxi(1, count)):
			spawn_system.spawn_entity(&"coin", actor.position + Vector2(float(i) * 18.0, 0.0))


func _collect(actor) -> void:
	if actor == null or actor.data == null:
		return
	if policy.is_slow_collect_pickup(actor.data) and not _can_collect_slow_pickup(actor):
		return
	if policy.is_time_shard(actor.data) and run_state != null:
		var bonus := _time_shard_bonus(actor.data)
		var overflow := maxf(0.0, run_state.time_left + bonus - run_state.max_time)
		var time_before: float = run_state.time_left
		run_state.add_time(bonus)
		if reward != null and reward.has_method("register_time_gain"):
			reward.register_time_gain(&"time_shard", run_state.time_left - time_before)
		_record_time_shard_collected()
		_grant_rewind_buffer_from_shard(bonus)
		if overflow > 0.0 and _has_upgrade(&"time_overflow") and reward != null:
			var params := _upgrade_params(&"time_overflow")
			var overflow_energy := overflow * _param_float(params, "energy_per_second", 8.0)
			reward.add_energy(overflow_energy)
			if reward.has_method("register_overflow_energy"):
				reward.register_overflow_energy(overflow_energy)
	elif policy.is_health_pickup(actor.data) and player != null and player.has_method("heal"):
		player.heal(actor.data.health_bonus)
	elif policy.is_boost_gate(actor.data) and run_state != null:
		var boost_time_before: float = run_state.time_left
		run_state.add_time(actor.data.time_bonus if actor.data.time_bonus > 0.0 else _reward_float(&"boost_gate_bonus_seconds", 0.5))
		if reward != null and reward.has_method("register_time_gain"):
			reward.register_time_gain(&"boost_gate", run_state.time_left - boost_time_before)
		if player != null and player.has_method("apply_boost_catapult"):
			var duration := _reward_float(&"boost_collect_catapult_duration", 0.7)
			var velocity := _reward_float(&"boost_collect_catapult_velocity", 950.0)
			var decay_multiplier: float = 1.0
			if _has_upgrade(&"boost_gate_stable"):
				var stable_params := _upgrade_params(&"boost_gate_stable")
				duration *= _param_float(stable_params, "duration_multiplier", 0.78)
				velocity *= _param_float(stable_params, "velocity_multiplier", 0.78)
				decay_multiplier = _param_float(stable_params, "decay_multiplier", 1.35)
			player.apply_boost_catapult(duration, velocity, decay_multiplier)
		if player != null and player.has_method("grant_invulnerability"):
			if _has_upgrade(&"boost_gate_long_shield"):
				player.grant_invulnerability(_upgrade_float(&"boost_gate_long_shield", "duration", 1.0))
			elif _has_upgrade(&"boost_gate_shield"):
				player.grant_invulnerability(_upgrade_float(&"boost_gate_shield", "duration", 0.5))
		_record_boost_gate_collected()
	elif policy.is_coin(actor.data):
		_grant_gold_flow_bonus()
	reward.collect_entity(actor.data, time_mode.time_throttle if time_mode != null else 0.0)
	if audio != null:
		audio.play_collect()
	if feedback != null:
		if feedback.has_method("spawn_collect"):
			feedback.spawn_collect(actor.position, StringName(actor.data.kind))
	pickup_collected.emit(actor)
	_remove_actor(actor)


func _can_collect_slow_pickup(actor) -> bool:
	if _is_slow_pickup_absorption_committed(actor):
		return true
	return _try_commit_slow_pickup_absorption(actor)


func _try_commit_slow_pickup_absorption(actor) -> bool:
	if actor == null or actor.data == null or not policy.is_slow_collect_pickup(actor.data):
		return false
	if _is_slow_pickup_absorption_committed(actor):
		return true
	if not _slow_pickup_absorption_allowed(actor):
		return false
	if not _slow_pickup_in_absorb_range(actor):
		return false
	actor.slow_collect_absorb_committed = true
	actor.magnetized = true
	if "magnet_delay" in actor:
		actor.magnet_delay = 0.0
	return true


func _slow_pickup_absorption_allowed(actor) -> bool:
	if actor != null and "was_burst_spawned" in actor and actor.was_burst_spawned:
		return true
	if reward != null and reward.fever_active:
		return true
	if policy.is_time_shard(actor.data):
		if _has_upgrade(&"time_absorb_window") and time_shard_absorb_window_timer > 0.0:
			return true
		if _has_upgrade(&"time_low_assist") and run_state != null:
			var params := _upgrade_params(&"time_low_assist")
			var threshold := _param_float(params, "time_threshold", 18.0)
			if run_state.time_left <= threshold:
				return true
	return time_mode != null and time_mode.speed_mode == TimeModeController2D.SpeedMode.SLOW


func _slow_pickup_in_absorb_range(actor) -> bool:
	if actor == null or player == null:
		return false
	if "was_burst_spawned" in actor and actor.was_burst_spawned:
		return true
	return actor.position.distance_to(player.position) <= _slow_pickup_magnet_range(actor)


func _is_slow_pickup_absorption_committed(actor) -> bool:
	return actor != null and "slow_collect_absorb_committed" in actor and actor.slow_collect_absorb_committed


func _collect_slow_pickup_if_reached(actor) -> void:
	if actor == null or player == null or not is_instance_valid(actor):
		return
	if actor.position.distance_to(player.position) <= _pickup_collect_distance(actor):
		_collect(actor)


func _time_shard_bonus(data: Resource) -> float:
	if reward_config == null:
		return 0.0
	var base_bonus: float = data.time_bonus if data != null and data.time_bonus > 0.0 else _reward_float(&"time_shard_bonus_seconds", 2.0)
	var stage_seconds := _run_float(&"difficulty_stage_seconds", 45.0)
	var level := 0.0
	if run_state != null and stage_seconds > 0.0:
		level = maxf(0.0, run_state.survival_time / stage_seconds)
	var reduction := _reward_float(&"time_shard_bonus_reduction_per_difficulty", 0.0)
	if _has_upgrade(&"time_chain_recovery") and time_shard_chain_count > 0:
		var params := _upgrade_params(&"time_chain_recovery")
		var reduction_multiplier := _param_float(params, "reduction_multiplier", 0.55)
		reduction *= reduction_multiplier
	var minimum := _reward_float(&"time_shard_min_bonus_seconds", base_bonus)
	var bonus := maxf(minimum, base_bonus - reduction * level)
	bonus += float(run_modifiers.get("time_shard_bonus_add", 0.0))
	return bonus


func _pickup_collect_distance(actor) -> float:
	var actor_radius := 18.0
	if actor != null and actor.data != null and actor.data.collision != null:
		if actor.data.collision.shape_type == "Circle":
			actor_radius = actor.data.collision.radius
		else:
			actor_radius = maxf(actor.data.collision.size.x, actor.data.collision.size.y) * 0.5
	var player_radius := 24.0
	if player != null and player.has_method("get_active_collision_size"):
		var player_size: Vector2 = player.get_active_collision_size()
		player_radius = maxf(player_size.x, player_size.y) * 0.5
	return actor_radius + player_radius


func _apply_magnet(actor, range_px: float, speed_multiplier: float, ignore_range := false) -> void:
	if actor == null or player == null:
		return
	var distance: float = actor.position.distance_to(player.position)
	var ultimate: bool = "was_burst_spawned" in actor and actor.was_burst_spawned
	if not ignore_range and not ultimate and distance > range_px:
		return
	if "magnetized" in actor:
		actor.magnetized = true
	if "magnet_speed" in actor:
		if policy.is_slow_collect_pickup(actor.data):
			if ultimate:
				actor.magnet_speed = maxf(_pickup_float(&"ultimate_magnet_base_speed", 800.0), (_pickup_float(&"ultimate_magnet_range_offset", 400.0) - distance) * _pickup_float(&"ultimate_magnet_speed_multiplier", 12.0))
			else:
				actor.magnet_speed = maxf(_pickup_float(&"time_shard_magnet_base_speed", 450.0), (range_px - distance) * speed_multiplier * _slow_pickup_magnet_speed_multiplier(actor))
		elif policy.is_coin(actor.data):
			actor.magnet_speed = _pickup_float(&"coin_magnet_base_speed", 980.0) * speed_multiplier
			if "magnet_acceleration" in actor:
				actor.magnet_acceleration = _pickup_float(&"coin_magnet_acceleration", 1400.0) * speed_multiplier


func _apply_gravity(actor, delta: float) -> void:
	if actor == null or actor.data == null or actor.data.movement == null or player == null:
		return
	var movement: Resource = actor.data.movement
	var offset: Vector2 = actor.position - player.position
	var distance := offset.length()
	if distance <= 0.001 or distance > movement.gravity_radius:
		return
	var falloff := maxf(movement.gravity_minimum_pull_ratio, 1.0 - clampf(distance / movement.gravity_radius, 0.0, 1.0))
	var direction := offset / distance
	var resistance := _player_float(&"gravity_resistance", 0.0)
	var pull: float = movement.gravity_strength * falloff * maxf(0.0, 1.0 - resistance)
	var speed_mode: int = time_mode.speed_mode if time_mode != null else 1
	var throttle: float = time_mode.time_throttle if time_mode != null else 0.0
	if speed_mode == TimeModeController2D.SpeedMode.SLOW:
		pull *= movement.gravity_slow_pull_multiplier
	elif speed_mode == TimeModeController2D.SpeedMode.FAST:
		pull *= movement.gravity_fast_pull_multiplier
		var sign_y := signf(player.position.y - actor.position.y)
		if is_zero_approx(sign_y):
			sign_y = 1.0
		player.velocity.y += sign_y * movement.gravity_slingshot_y_force * falloff * maxf(throttle, 0.15) * delta
		player.velocity.x += movement.gravity_slingshot_x_force * falloff * delta
	player.velocity += direction * pull * delta


func _visual_color(property: StringName, fallback: Color) -> Color:
	if visual_config != null:
		var value = visual_config.get(property)
		if value is Color:
			return value
	return fallback


func _has_upgrade(upgrade_id: StringName) -> bool:
	return upgrade_system != null and upgrade_system.has_method("has_upgrade") and upgrade_system.has_upgrade(upgrade_id)


func _upgrade_params(upgrade_id: StringName) -> Dictionary:
	if upgrade_system == null or not upgrade_system.has_method("get_upgrade_params"):
		return {}
	return upgrade_system.get_upgrade_params(upgrade_id)


func _record_time_shard_collected() -> void:
	if _has_upgrade(&"time_absorb_window"):
		time_shard_absorb_window_timer = _upgrade_float(&"time_absorb_window", "window_seconds", 1.25)
	if _has_upgrade(&"time_chain_recovery"):
		time_shard_chain_count += 1
		time_shard_chain_timer = _upgrade_float(&"time_chain_recovery", "chain_seconds", 2.2)


func _grant_rewind_buffer_from_shard(time_bonus: float) -> void:
	if not _has_upgrade(&"red_rewind_buffer"):
		return
	if player == null or not player.has_method("add_rewind_buffer"):
		return
	if time_mode == null or time_mode.speed_mode != TimeModeController2D.SpeedMode.SLOW:
		return
	var params := _upgrade_params(&"red_rewind_buffer")
	var amount := maxf(0.0, time_bonus) * _param_float(params, "buffer_per_second_recovered", 12.0)
	player.add_rewind_buffer(amount)


func _record_boost_gate_collected() -> void:
	if not _has_upgrade(&"red_gate_chain_recovery"):
		return
	var params := _upgrade_params(&"red_gate_chain_recovery")
	boost_gate_chain_count += 1
	boost_gate_chain_timer = _param_float(params, "chain_window_seconds", 2.4)
	var required := maxi(1, int(params.get("required_gate_chain", 2)))
	if boost_gate_chain_count < required:
		return
	boost_gate_chain_count = 0
	if spawn_system == null or not spawn_system.has_method("spawn_high_speed_time_shard_lane"):
		return
	var origin := Vector2.ZERO
	if player is Node2D:
		origin = (player as Node2D).position
	spawn_system.spawn_high_speed_time_shard_lane(origin, params)


func _grant_gold_flow_bonus() -> void:
	if not _has_upgrade(&"red_gilded_flow"):
		return
	if run_state == null or reward == null:
		return
	var params := _upgrade_params(&"red_gilded_flow")
	var threshold := _param_float(params, "time_threshold", 100.0)
	if run_state.time_left < threshold:
		return
	var energy_gain := _param_float(params, "energy_per_coin", 2.0)
	if energy_gain > 0.0:
		reward.add_energy(energy_gain)


func _coin_magnet_range_multiplier() -> float:
	var multiplier := float(run_modifiers.get("coin_magnet_multiplier", 1.0))
	if _has_upgrade(&"magnet_range"):
		multiplier *= _upgrade_float(&"magnet_range", "range_multiplier", 1.65)
	return multiplier


func _cargo_magnet_range_multiplier() -> float:
	return float(run_modifiers.get("cargo_magnet_multiplier", 1.0))


func _slow_pickup_magnet_range(actor) -> float:
	return _pickup_float(&"time_shard_magnet_range", 220.0) * _slow_pickup_magnet_range_multiplier(actor)


func _slow_pickup_magnet_range_multiplier(actor) -> float:
	var multiplier := float(run_modifiers.get("time_shard_magnet_multiplier", 1.0))
	if policy.is_time_shard(actor.data) and _has_upgrade(&"time_low_assist") and run_state != null:
		var params := _upgrade_params(&"time_low_assist")
		if run_state.time_left <= _param_float(params, "time_threshold", 18.0):
			multiplier *= _param_float(params, "range_multiplier", 1.75)
	return multiplier


func _slow_pickup_magnet_speed_multiplier(actor) -> float:
	if policy.is_time_shard(actor.data) and _has_upgrade(&"time_low_assist") and run_state != null:
		var params := _upgrade_params(&"time_low_assist")
		if run_state.time_left <= _param_float(params, "time_threshold", 18.0):
			return _param_float(params, "speed_multiplier", 1.45)
	return 1.0


func _upgrade_float(upgrade_id: StringName, key: String, fallback: float) -> float:
	var params := _upgrade_params(upgrade_id)
	return _param_float(params, key, fallback)


func _param_float(params: Dictionary, key: String, fallback: float) -> float:
	if params.has(key):
		return float(params[key])
	return fallback


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _pickup_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(pickup_spawn_config, property, fallback))


func _reward_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(reward_config, property, fallback))


func _run_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(run_config, property, fallback))


func _player_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(player_config, property, fallback))


func _actors() -> Array:
	var result: Array = []
	if entity_container == null:
		return result
	for child in entity_container.get_children():
		if child != null and child.has_method("update_actor"):
			result.append(child)
	return result


func _remove_actor(actor) -> void:
	if actor == null or not is_instance_valid(actor):
		return
	actor_removed.emit(actor)
	actor.queue_free()
