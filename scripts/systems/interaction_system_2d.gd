class_name InteractionSystem2D
extends Node

signal actor_removed(actor)
signal fever_rewind_requested(actor)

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
var interactions_enabled := true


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
	visual_config = config.feedback_visual_config if config != null else null
	pickup_spawn_config = config.pickup_spawn_config if config != null else null
	if player != null:
		player.area_entered.connect(_on_player_area_entered)
		player.grazed.connect(_on_player_grazed)


func reset() -> void:
	grazed_ids.clear()
	interactions_enabled = true


func set_interactions_enabled(enabled: bool) -> void:
	interactions_enabled = enabled


func update(delta: float) -> void:
	if player == null or not interactions_enabled:
		return
	for actor in _actors():
		if actor.data == null:
			continue
		if policy.is_gravity_field(actor.data):
			_apply_gravity(actor, delta)
		elif policy.is_coin(actor.data):
			actor.modulate = Color.WHITE
			_apply_magnet(actor, config.coin_magnet_range, config.coin_magnet_speed_multiplier)
		elif policy.is_time_shard(actor.data):
			var absorption_active := _is_time_shard_absorption_committed(actor) or _try_commit_time_shard_absorption(actor)
			actor.modulate = Color.WHITE if absorption_active else _visual_color(&"unavailable_pickup_tint", Color(0.35, 0.35, 0.35, 1.0))
			if absorption_active:
				_apply_magnet(actor, config.time_shard_magnet_range, config.regular_magnet_speed_multiplier, true)
				_collect_time_shard_if_reached(actor)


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
			if _has_upgrade(&"burst_shard_absorb") and actor.data.burst_drops_time_shard:
				shard_positions.append(actor.position)
			if feedback != null and feedback.has_method("spawn_burst_shatter"):
				feedback.spawn_burst_shatter(actor.position)
			_remove_actor(actor)
	if spawn_system != null:
		for pos in shard_positions:
			spawn_system.spawn_entity(&"time_shard", pos)
		if _has_upgrade(&"burst_greed_window") and spawn_system.has_method("start_burst_greed_window"):
			spawn_system.start_burst_greed_window(cleared, _upgrade_params(&"burst_greed_window"))
	return cleared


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
		feedback.spawn_graze(actor.position, time_mode != null and time_mode.speed_mode == 0)


func _collect(actor) -> void:
	if actor == null or actor.data == null:
		return
	if policy.is_time_shard(actor.data) and not _can_collect_time_shard(actor):
		return
	if policy.is_time_shard(actor.data) and run_state != null:
		run_state.add_time(_time_shard_bonus(actor.data))
	elif policy.is_boost_gate(actor.data) and run_state != null:
		run_state.add_time(actor.data.time_bonus if actor.data.time_bonus > 0.0 else config.boost_gate_bonus_seconds)
		if player != null and player.has_method("apply_boost_catapult"):
			player.apply_boost_catapult(config.boost_collect_catapult_duration, config.boost_collect_catapult_velocity)
	reward.collect_entity(actor.data, time_mode.time_throttle if time_mode != null else 0.0)
	if audio != null:
		audio.play_collect()
	if feedback != null:
		if feedback.has_method("spawn_collect"):
			feedback.spawn_collect(actor.position)
	_remove_actor(actor)


func _can_collect_time_shard(actor) -> bool:
	if _is_time_shard_absorption_committed(actor):
		return true
	return _try_commit_time_shard_absorption(actor)


func _try_commit_time_shard_absorption(actor) -> bool:
	if actor == null or actor.data == null or not policy.is_time_shard(actor.data):
		return false
	if _is_time_shard_absorption_committed(actor):
		return true
	if not _time_shard_absorption_allowed(actor):
		return false
	if not _time_shard_in_absorb_range(actor):
		return false
	actor.time_shard_absorb_committed = true
	actor.magnetized = true
	if "magnet_delay" in actor:
		actor.magnet_delay = 0.0
	return true


func _time_shard_absorption_allowed(actor) -> bool:
	if actor != null and "was_burst_spawned" in actor and actor.was_burst_spawned:
		return true
	if reward != null and reward.fever_active:
		return true
	return time_mode != null and time_mode.speed_mode == 0


func _time_shard_in_absorb_range(actor) -> bool:
	if actor == null or player == null:
		return false
	if "was_burst_spawned" in actor and actor.was_burst_spawned:
		return true
	return actor.position.distance_to(player.position) <= config.time_shard_magnet_range


func _is_time_shard_absorption_committed(actor) -> bool:
	return actor != null and "time_shard_absorb_committed" in actor and actor.time_shard_absorb_committed


func _collect_time_shard_if_reached(actor) -> void:
	if actor == null or player == null or not is_instance_valid(actor):
		return
	if actor.position.distance_to(player.position) <= _pickup_collect_distance(actor):
		_collect(actor)


func _time_shard_bonus(data: Resource) -> float:
	if config == null:
		return 0.0
	var base_bonus: float = data.time_bonus if data != null and data.time_bonus > 0.0 else config.time_shard_bonus_seconds
	var stage_seconds: float = config.difficulty_stage_seconds if "difficulty_stage_seconds" in config else 45.0
	var level := 0.0
	if run_state != null and stage_seconds > 0.0:
		level = maxf(0.0, run_state.survival_time / stage_seconds)
	var reduction: float = config.time_shard_bonus_reduction_per_difficulty if "time_shard_bonus_reduction_per_difficulty" in config else 0.0
	var minimum: float = config.time_shard_min_bonus_seconds if "time_shard_min_bonus_seconds" in config else base_bonus
	return maxf(minimum, base_bonus - reduction * level)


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
		if policy.is_time_shard(actor.data):
			if ultimate:
				actor.magnet_speed = maxf(config.ultimate_magnet_base_speed, (config.ultimate_magnet_range_offset - distance) * config.ultimate_magnet_speed_multiplier)
			else:
				actor.magnet_speed = maxf(config.time_shard_magnet_base_speed, (range_px - distance) * speed_multiplier)
		elif policy.is_coin(actor.data):
			actor.magnet_speed = config.coin_magnet_base_speed * speed_multiplier
			if "magnet_acceleration" in actor:
				actor.magnet_acceleration = config.coin_magnet_acceleration * speed_multiplier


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
	var resistance: float = config.gravity_resistance if config != null else 0.0
	var pull: float = movement.gravity_strength * falloff * maxf(0.0, 1.0 - resistance)
	var speed_mode: int = time_mode.speed_mode if time_mode != null else 1
	var throttle: float = time_mode.time_throttle if time_mode != null else 0.0
	if speed_mode == 0:
		pull *= movement.gravity_slow_pull_multiplier
	elif speed_mode == 2:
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
