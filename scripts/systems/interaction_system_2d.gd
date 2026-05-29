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
			var can_absorb := _can_collect_time_shard(actor)
			actor.modulate = Color.WHITE if can_absorb else _visual_color(&"unavailable_pickup_tint", Color(0.35, 0.35, 0.35, 1.0))
			if can_absorb:
				_apply_magnet(actor, config.time_shard_magnet_range, config.regular_magnet_speed_multiplier)


func clear_hazards_for_burst() -> int:
	if config == null:
		return 0
	var cleared := 0
	for actor in _actors():
		if actor.data == null:
			continue
		if policy.is_hazard(actor.data):
			cleared += 1
			if actor.data.burst_drops_time_shard and spawn_system != null:
				var shard = spawn_system.spawn_entity(&"time_shard", actor.position)
				if shard != null:
					shard.magnetized = true
					shard.was_burst_spawned = true
					shard.magnet_delay = 0.0
					shard.magnet_speed = config.ultimate_magnet_base_speed
			if feedback != null and feedback.has_method("spawn_burst_shatter"):
				feedback.spawn_burst_shatter(actor.position)
			_remove_actor(actor)
	for i in range(config.burst_shard_count):
		if spawn_system != null:
			var x_range: Vector2 = pickup_spawn_config.burst_shard_offset_x_range if pickup_spawn_config != null else Vector2(-60.0, 60.0)
			var y_range: Vector2 = pickup_spawn_config.burst_shard_offset_y_range if pickup_spawn_config != null else Vector2(-80.0, 80.0)
			var offset := Vector2(randf_range(x_range.x, x_range.y), randf_range(y_range.x, y_range.y))
			var shard = spawn_system.spawn_entity(&"time_shard", player.position + offset)
			if shard != null:
				shard.magnetized = true
				shard.was_burst_spawned = true
				shard.magnet_speed = config.ultimate_magnet_base_speed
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
			feedback.hit()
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
	if time_mode != null and time_mode.has_method("add_graze_slow_motion"):
		time_mode.add_graze_slow_motion()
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
		run_state.add_time(actor.data.time_bonus if actor.data.time_bonus > 0.0 else config.time_shard_bonus_seconds)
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
	if actor != null and "was_burst_spawned" in actor and actor.was_burst_spawned:
		return true
	if reward != null and reward.fever_active:
		return true
	return time_mode != null and time_mode.speed_mode == 0


func _apply_magnet(actor, range_px: float, speed_multiplier: float) -> void:
	if actor == null or player == null:
		return
	var distance: float = actor.position.distance_to(player.position)
	var ultimate: bool = "was_burst_spawned" in actor and actor.was_burst_spawned
	if not ultimate and distance > range_px:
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
