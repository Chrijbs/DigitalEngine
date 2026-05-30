class_name SpawnSystem2D
extends Node

signal actor_spawned(actor)
signal wave_announced(name: String)

var config: Resource
var catalog: Resource
var scheduler := preload("res://scripts/systems/wave_scheduler_2d.gd").new()
var factory := preload("res://scripts/systems/spawn_factory_2d.gd").new()
var request_builder := preload("res://scripts/systems/spawn_request_builder_2d.gd").new()
var rng := RandomNumberGenerator.new()
var pending: Array[Dictionary] = []
var wave_cooldown := 1.0
var shard_timer := 4.0
var coin_timer := 5.5
var pickup_spawn_config: Resource
var burst_greed_timer := 0.0
var burst_greed_spawn_timer := 0.0
var burst_greed_remaining := 0
var burst_greed_spawn_interval := 0.055


func configure(p_config: Resource, p_catalog: Resource) -> void:
	config = p_config
	catalog = p_catalog
	pickup_spawn_config = config.pickup_spawn_config if config != null else null
	factory.configure(catalog, config)
	request_builder.configure(config, catalog)
	rng.randomize()


func reset() -> void:
	pending.clear()
	wave_cooldown = 0.8
	shard_timer = pickup_spawn_config.time_shard_initial_timer if pickup_spawn_config != null else 3.4
	coin_timer = rng.randf_range(config.coin_interval.x, config.coin_interval.y)
	burst_greed_timer = 0.0
	burst_greed_spawn_timer = 0.0
	burst_greed_remaining = 0
	burst_greed_spawn_interval = 0.055


func update(delta: float, survival_time: float, play_rect: Rect2, fever_active: bool, spawn_rate_multiplier := 1.0, suppress_pickups := false) -> void:
	if burst_greed_timer > 0.0:
		_update_burst_greed_window(delta, play_rect)
		return
	for i in range(pending.size() - 1, -1, -1):
		pending[i]["delay"] = float(pending[i]["delay"]) - delta
		if float(pending[i]["delay"]) <= 0.0:
			_spawn_pending(pending[i], play_rect)
			pending.remove_at(i)
	if pending.is_empty():
		wave_cooldown -= delta * spawn_rate_multiplier
		if wave_cooldown <= 0.0:
			_start_wave(survival_time, play_rect, fever_active)
	if not suppress_pickups:
		_update_pickup_timers(delta, survival_time, play_rect)


func spawn_entity(entity_id: StringName, position: Vector2):
	var actor = factory.create_actor(entity_id, position)
	if actor != null:
		actor_spawned.emit(actor)
	return actor


func start_burst_greed_window(cleared_count: int, params := {}) -> void:
	if cleared_count <= 0:
		return
	pending.clear()
	var base_delay := _param_float(params, "base_delay", 1.15)
	var delay_per_enemy := _param_float(params, "delay_per_enemy", 0.16)
	var max_delay := _param_float(params, "max_delay", 4.0)
	var duration := minf(max_delay, base_delay + float(cleared_count) * delay_per_enemy)
	burst_greed_timer = maxf(burst_greed_timer, duration)
	burst_greed_spawn_timer = 0.0
	burst_greed_spawn_interval = _param_float(params, "spawn_interval", 0.055)
	var min_coins := _param_int(params, "min_coins", 8)
	var coins_per_enemy := _param_int(params, "coins_per_enemy", 2)
	var max_coins := _param_int(params, "max_coins", 36)
	burst_greed_remaining = maxi(burst_greed_remaining, mini(max_coins, min_coins + cleared_count * coins_per_enemy))
	wave_cooldown = maxf(wave_cooldown, burst_greed_timer)


func _start_wave(survival_time: float, _play_rect: Rect2, fever_active: bool) -> void:
	var wave: Resource = scheduler.select_wave(catalog.waves if catalog != null else [], survival_time, -1, fever_active)
	if wave == null:
		return
	pending.append_array(request_builder.build_requests(wave, _play_rect))
	wave_cooldown = maxf(config.wave_min_cooldown, rng.randf_range(config.wave_gap_min, config.wave_gap_max) - survival_time * config.wave_gap_difficulty_reduction)
	wave_announced.emit(request_builder.get_wave_display_name(wave))


func _spawn_pending(entry: Dictionary, play_rect: Rect2) -> void:
	var entity_id := StringName(entry.get("entity_id", &""))
	if entity_id == &"":
		return
	var position := entry.get("position", Vector2(play_rect.end.x + 32.0, play_rect.get_center().y)) as Vector2
	spawn_entity(entity_id, position)


func _update_pickup_timers(delta: float, survival_time: float, play_rect: Rect2) -> void:
	shard_timer -= delta
	if shard_timer <= 0.0:
		_spawn_time_shard(play_rect)
		shard_timer = rng.randf_range(config.time_shard_interval.x, config.time_shard_interval.y)
	var coin_min_time: float = pickup_spawn_config.coin_pattern_min_time if pickup_spawn_config != null else config.coin_pattern_min_time
	if survival_time < coin_min_time:
		return
	coin_timer -= delta
	if coin_timer <= 0.0:
		_spawn_coin_pattern(play_rect)
		coin_timer = rng.randf_range(config.coin_interval.x, config.coin_interval.y)


func _spawn_time_shard(play_rect: Rect2) -> void:
	var edge_bias: float = config.time_shard_edge_bias
	var use_top := rng.randf() < 0.5
	var edge_y := lerpf(play_rect.position.y, play_rect.end.y, 1.0 - edge_bias if use_top else edge_bias)
	var jitter: float = pickup_spawn_config.time_shard_y_jitter if pickup_spawn_config != null else 42.0
	var padding: float = pickup_spawn_config.pickup_edge_padding if pickup_spawn_config != null else 28.0
	var spawn_x_offset: float = pickup_spawn_config.time_shard_spawn_x_offset if pickup_spawn_config != null else 44.0
	var y := clampf(edge_y + rng.randf_range(-jitter, jitter), play_rect.position.y + padding, play_rect.end.y - padding)
	spawn_entity(&"time_shard", Vector2(play_rect.end.x + spawn_x_offset, y))


func _spawn_coin_pattern(play_rect: Rect2) -> void:
	var amount := maxi(1, config.coin_pattern_amount)
	match rng.randi_range(0, 2):
		0:
			_spawn_coin_ribbon(play_rect, amount)
		1:
			_spawn_coin_arc(play_rect, amount)
		_:
			_spawn_coin_diamond(play_rect, amount)


func _spawn_coin_ribbon(play_rect: Rect2, amount: int) -> void:
	var columns: int = pickup_spawn_config.coin_ribbon_columns if pickup_spawn_config != null else 4
	var spawn_x_offset: float = pickup_spawn_config.coin_spawn_x_offset if pickup_spawn_config != null else 70.0
	var lane_height: float = play_rect.size.y / float(maxi(1, config.lane_count))
	var base_y: float = rng.randf_range(play_rect.position.y + lane_height * 1.2, play_rect.end.y - lane_height * 1.2)
	for i in range(amount):
		var x: float = play_rect.end.x + spawn_x_offset + float(i % columns) * config.coin_pattern_spacing.x
		var t: float = float(i) / maxf(1.0, float(amount - 1))
		var y: float = base_y + sin(t * TAU) * lane_height * 1.05
		spawn_entity(&"coin", Vector2(x, clampf(y, play_rect.position.y + 28.0, play_rect.end.y - 28.0)))


func _spawn_coin_arc(play_rect: Rect2, amount: int) -> void:
	amount = maxi(3, amount)
	var center := Vector2(play_rect.end.x + 150.0, rng.randf_range(play_rect.position.y + 120.0, play_rect.end.y - 120.0))
	var radius: float = config.coin_pattern_spacing.y * 1.8
	for i in range(amount):
		var t: float = float(i) / maxf(1.0, float(amount - 1))
		var angle: float = lerpf(-PI * 0.72, PI * 0.72, t)
		spawn_entity(&"coin", center + Vector2(cos(angle) * radius, sin(angle) * radius))


func _spawn_coin_diamond(play_rect: Rect2, amount: int) -> void:
	var center := Vector2(play_rect.end.x + 150.0, rng.randf_range(play_rect.position.y + 115.0, play_rect.end.y - 115.0))
	var spacing: Vector2 = config.coin_pattern_spacing
	var points := [
		Vector2(0.0, -spacing.y * 1.35),
		Vector2(spacing.x, 0.0),
		Vector2(0.0, spacing.y * 1.35),
		Vector2(-spacing.x, 0.0),
		Vector2.ZERO,
		Vector2(spacing.x * 2.0, 0.0),
		Vector2(spacing.x * 3.0, -spacing.y),
		Vector2(spacing.x * 3.0, spacing.y),
		Vector2(spacing.x * 4.0, 0.0),
	]
	for i in range(mini(amount, points.size())):
		spawn_entity(&"coin", center + points[i])


func _update_burst_greed_window(delta: float, play_rect: Rect2) -> void:
	burst_greed_timer = maxf(0.0, burst_greed_timer - delta)
	burst_greed_spawn_timer -= delta
	while burst_greed_remaining > 0 and burst_greed_spawn_timer <= 0.0:
		var x := play_rect.end.x + rng.randf_range(70.0, 240.0)
		var y := rng.randf_range(play_rect.position.y + 70.0, play_rect.end.y - 70.0)
		spawn_entity(&"coin", Vector2(x, y))
		burst_greed_remaining -= 1
		burst_greed_spawn_timer += maxf(0.01, burst_greed_spawn_interval)
	if burst_greed_timer <= 0.0:
		burst_greed_remaining = 0
		wave_cooldown = maxf(wave_cooldown, 0.45)


func _param_float(params: Dictionary, key: String, fallback: float) -> float:
	if params.has(key):
		return float(params[key])
	return fallback


func _param_int(params: Dictionary, key: String, fallback: int) -> int:
	if params.has(key):
		return int(params[key])
	return fallback
