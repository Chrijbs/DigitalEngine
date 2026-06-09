class_name SpawnSystem2D
extends Node

signal actor_spawned(actor)
signal wave_announced(name: String)
signal spawn_telegraph_requested(position: Vector2, context: Dictionary)
signal spawn_telegraphs_cleared

var config: Resource
var catalog: Resource
var scheduler := preload("res://scripts/systems/wave_scheduler_2d.gd").new()
var factory := preload("res://scripts/systems/spawn_factory_2d.gd").new()
var request_builder := preload("res://scripts/systems/spawn_request_builder_2d.gd").new()
var rng := RandomNumberGenerator.new()
var pending: Array[Dictionary] = []
var wave_cooldown := 1.0
var shard_timer := 4.0
var heart_timer := 14.0
var coin_timer := 5.5
var pickup_spawn_config: Resource
var run_config: Resource
var spawn_config: Resource
var spawn_telegraph_config: Resource
var burst_greed_timer := 0.0
var burst_greed_spawn_timer := 0.0
var burst_greed_remaining := 0
var burst_greed_spawn_interval := 0.055
var generic_pickup_timers := {}
var upgrade_system: Node
var route_segment: Node
var entity_container: Node2D
var run_modifiers := {}


func configure(p_config: Resource, p_catalog: Resource) -> void:
	config = p_config
	catalog = p_catalog
	pickup_spawn_config = _resource_property(config, &"pickup_spawn_config", null) as Resource
	run_config = _resource_property(config, &"run_balance_config", config) as Resource
	spawn_config = _resource_property(config, &"spawn_tuning_config", config) as Resource
	spawn_telegraph_config = _resource_property(config, &"spawn_telegraph_config", null) as Resource
	factory.configure(catalog, config)
	request_builder.configure(config, catalog)
	rng.randomize()


func bind_upgrade_system(system: Node) -> void:
	upgrade_system = system


func bind_route_segment(system: Node) -> void:
	route_segment = system
	if route_segment != null and route_segment.has_signal("segment_changed"):
		var callback := Callable(self, "_on_route_segment_changed")
		if not route_segment.is_connected("segment_changed", callback):
			route_segment.connect("segment_changed", callback)


func bind_entity_container(container: Node2D) -> void:
	entity_container = container


func apply_run_modifiers(modifiers: Dictionary) -> void:
	run_modifiers = modifiers


func reset() -> void:
	pending.clear()
	spawn_telegraphs_cleared.emit()
	generic_pickup_timers.clear()
	wave_cooldown = _spawn_float(&"initial_wave_cooldown", 0.8)
	_reset_pickup_timers_for_segment()
	burst_greed_timer = 0.0
	burst_greed_spawn_timer = 0.0
	burst_greed_remaining = 0
	burst_greed_spawn_interval = 0.055


func update(delta: float, survival_time: float, play_rect: Rect2, fever_active: bool, spawn_rate_multiplier := 1.0, suppress_pickups := false, tutorial_stage := -1) -> void:
	if burst_greed_timer > 0.0:
		_update_burst_greed_window(delta, play_rect)
		return
	for i in range(pending.size() - 1, -1, -1):
		var entry: Dictionary = pending[i]
		entry["delay"] = float(entry["delay"]) - delta
		if _try_start_spawn_telegraph(entry, play_rect):
			pending[i] = entry
			continue
		if float(entry["delay"]) <= 0.0:
			_spawn_pending(entry, play_rect)
			pending.remove_at(i)
		else:
			pending[i] = entry
	if pending.is_empty():
		wave_cooldown -= delta * spawn_rate_multiplier
		if wave_cooldown <= 0.0:
			_start_wave(survival_time, play_rect, fever_active, tutorial_stage)
	if not suppress_pickups:
		_update_pickup_timers(delta, survival_time, play_rect)


func spawn_entity(entity_id: StringName, spawn_position: Vector2):
	var actor = factory.create_actor(entity_id, spawn_position)
	if actor != null:
		actor_spawned.emit(actor)
	return actor


func spawn_high_speed_time_shard_lane(origin: Vector2, params := {}) -> void:
	var count := maxi(1, int(params.get("shard_count", 5)))
	var x_offset := float(params.get("lane_x_offset", 170.0))
	var spacing := float(params.get("lane_spacing", 58.0))
	var y_step := float(params.get("lane_y_step", 10.0))
	var half := float(count - 1) * 0.5
	for i in range(count):
		var pos := origin + Vector2(x_offset + spacing * float(i), (float(i) - half) * y_step)
		var actor = spawn_entity(&"time_shard", pos)
		if actor != null and "slow_collect_absorb_committed" in actor:
			actor.slow_collect_absorb_committed = true


func start_burst_greed_window(cleared_count: int, params := {}) -> void:
	if cleared_count <= 0:
		return
	if not pending.is_empty():
		pending.clear()
		spawn_telegraphs_cleared.emit()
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
	var coin_count := int(round(float(mini(max_coins, min_coins + cleared_count * coins_per_enemy)) * _coin_spawn_multiplier()))
	burst_greed_remaining = maxi(burst_greed_remaining, coin_count)
	wave_cooldown = maxf(wave_cooldown, burst_greed_timer)


func _start_wave(survival_time: float, _play_rect: Rect2, fever_active: bool, tutorial_stage := -1) -> void:
	var wave_source := _wave_source(tutorial_stage)
	var wave: Resource = scheduler.select_wave(wave_source, survival_time, tutorial_stage, fever_active)
	if wave == null:
		return
	var requests := request_builder.build_requests(wave, _play_rect, survival_time)
	_apply_boost_gate_concentration(requests, _play_rect)
	pending.append_array(requests)
	wave_cooldown = maxf(
		_spawn_float(&"wave_min_cooldown", 0.95),
		rng.randf_range(_spawn_float(&"wave_gap_min", 2.15), _spawn_float(&"wave_gap_max", 3.25)) - survival_time * _spawn_float(&"wave_gap_difficulty_reduction", 0.009)
	)
	wave_announced.emit(request_builder.get_wave_display_name(wave))


func _wave_source(tutorial_stage: int) -> Array:
	if catalog == null:
		return []
	if tutorial_stage >= 0 and not catalog.tutorial_waves.is_empty():
		return catalog.tutorial_waves
	var route_pool := _route_wave_pool()
	return route_pool if not route_pool.is_empty() else catalog.waves


func _route_wave_pool() -> Array:
	if route_segment == null or not route_segment.has_method("get_current_segment"):
		return []
	var segment: Resource = route_segment.get_current_segment()
	if segment == null:
		return []
	var value = segment.get(&"wave_pool")
	return value if value is Array else []


func _spawn_pending(entry: Dictionary, play_rect: Rect2) -> void:
	var entity_id := StringName(entry.get("entity_id", &""))
	if entity_id == &"":
		return
	var spawn_position := entry.get("position", Vector2(play_rect.end.x + 32.0, play_rect.get_center().y)) as Vector2
	spawn_entity(entity_id, spawn_position)


func _try_start_spawn_telegraph(entry: Dictionary, play_rect: Rect2) -> bool:
	if bool(entry.get("telegraph_started", false)):
		return false
	if not _should_telegraph_entry(entry):
		return false
	var lead_time := _telegraph_float(&"lead_time_seconds", 0.0)
	if lead_time <= 0.0:
		return false
	if float(entry.get("delay", 0.0)) > lead_time:
		return false
	entry["telegraph_started"] = true
	entry["delay"] = lead_time
	spawn_telegraph_requested.emit(_telegraph_position(entry, play_rect), entry.duplicate(true))
	return true


func _should_telegraph_entry(entry: Dictionary) -> bool:
	if spawn_telegraph_config == null or not bool(_resource_property(spawn_telegraph_config, &"enabled", true)):
		return false
	if _resource_property(spawn_telegraph_config, &"marker_scene", null) == null:
		return false
	var spawn_mode := StringName(entry.get("spawn_mode", &""))
	if spawn_telegraph_config.has_method("should_warn_for_spawn_mode"):
		return spawn_telegraph_config.should_warn_for_spawn_mode(spawn_mode)
	var spawn_modes = _resource_property(spawn_telegraph_config, &"spawn_modes", [])
	return spawn_modes is Array and spawn_modes.has(spawn_mode)


func _telegraph_position(entry: Dictionary, play_rect: Rect2) -> Vector2:
	var spawn_position := entry.get("position", play_rect.get_center()) as Vector2
	var y := float(entry.get("preview_y", spawn_position.y)) + _telegraph_float(&"marker_y_offset", 0.0)
	var padding := _telegraph_float(&"vertical_padding", 0.0)
	if padding > 0.0:
		y = clampf(y, play_rect.position.y + padding, play_rect.end.y - padding)
	return Vector2(play_rect.position.x + _telegraph_float(&"marker_x_offset", 0.0), y)


func _update_pickup_timers(delta: float, survival_time: float, play_rect: Rect2) -> void:
	if _pickup_enabled(&"time_shard"):
		shard_timer -= delta
		if shard_timer <= 0.0:
			_spawn_time_shard_pattern(play_rect, survival_time)
			shard_timer = _rand_range(_time_shard_interval(survival_time))
	if _pickup_enabled(&"heart"):
		heart_timer -= delta
		if heart_timer <= 0.0:
			_spawn_heart(play_rect)
			heart_timer = _rand_range(_heart_interval())
	if _pickup_enabled(&"coin"):
		var coin_min_time := _pickup_min_survival_time(&"coin", _pickup_float(&"coin_pattern_min_time", 3.0))
		if survival_time >= coin_min_time:
			coin_timer -= delta
			if coin_timer <= 0.0:
				_spawn_coin_pattern(play_rect)
				coin_timer = _rand_range(_coin_interval())
	_update_generic_pickup_timers(delta, survival_time, play_rect)


func _spawn_time_shard_pattern(play_rect: Rect2, survival_time: float) -> void:
	var amount := maxi(1, _time_shard_pattern_amount(survival_time))
	match rng.randi_range(0, 2):
		0:
			_spawn_time_shard_ribbon(play_rect, amount)
		1:
			_spawn_time_shard_arc(play_rect, amount)
		_:
			_spawn_time_shard_stagger(play_rect, amount)


func _spawn_time_shard_ribbon(play_rect: Rect2, amount: int) -> void:
	var spacing: Vector2 = pickup_spawn_config.time_shard_pattern_spacing if pickup_spawn_config != null else Vector2(48.0, 38.0)
	var spawn_x_offset: float = pickup_spawn_config.time_shard_spawn_x_offset if pickup_spawn_config != null else 44.0
	var base_y := _time_shard_base_y(play_rect)
	for i in range(amount):
		var t: float = float(i) / maxf(1.0, float(amount - 1))
		var x := play_rect.end.x + spawn_x_offset + spacing.x * float(i)
		var y := base_y + sin(t * PI) * spacing.y
		_spawn_pickup_in_play_rect(&"time_shard", Vector2(x, y), play_rect)


func _spawn_time_shard_arc(play_rect: Rect2, amount: int) -> void:
	var spawn_x_offset: float = pickup_spawn_config.time_shard_spawn_x_offset if pickup_spawn_config != null else 44.0
	var radius: float = pickup_spawn_config.time_shard_arc_radius if pickup_spawn_config != null else 64.0
	var center := Vector2(play_rect.end.x + spawn_x_offset + radius, _time_shard_base_y(play_rect))
	for i in range(amount):
		var t: float = float(i) / maxf(1.0, float(amount - 1))
		var angle: float = lerpf(-PI * 0.55, PI * 0.55, t)
		_spawn_pickup_in_play_rect(&"time_shard", center + Vector2(cos(angle) * radius, sin(angle) * radius), play_rect)


func _spawn_time_shard_stagger(play_rect: Rect2, amount: int) -> void:
	var spacing: Vector2 = pickup_spawn_config.time_shard_pattern_spacing if pickup_spawn_config != null else Vector2(48.0, 38.0)
	var spawn_x_offset: float = pickup_spawn_config.time_shard_spawn_x_offset if pickup_spawn_config != null else 44.0
	var base_y := _time_shard_base_y(play_rect)
	for i in range(amount):
		var x := play_rect.end.x + spawn_x_offset + spacing.x * float(i)
		var direction := -1.0 if i % 2 == 0 else 1.0
		var y := base_y + direction * spacing.y * 0.7
		_spawn_pickup_in_play_rect(&"time_shard", Vector2(x, y), play_rect)


func _time_shard_base_y(play_rect: Rect2) -> float:
	var edge_bias := _pickup_float(&"time_shard_edge_bias", 0.7)
	var use_top := rng.randf() < 0.5
	var edge_y := lerpf(play_rect.position.y, play_rect.end.y, 1.0 - edge_bias if use_top else edge_bias)
	var jitter: float = pickup_spawn_config.time_shard_y_jitter if pickup_spawn_config != null else 42.0
	return edge_y + rng.randf_range(-jitter, jitter)


func _spawn_heart(play_rect: Rect2) -> void:
	var padding: float = pickup_spawn_config.pickup_edge_padding if pickup_spawn_config != null else 28.0
	var spawn_x_offset: float = pickup_spawn_config.heart_spawn_x_offset if pickup_spawn_config != null else 72.0
	var y := rng.randf_range(play_rect.position.y + padding, play_rect.end.y - padding)
	spawn_entity(&"heart", Vector2(play_rect.end.x + spawn_x_offset, y))


func _spawn_pickup_in_play_rect(entity_id: StringName, pickup_position: Vector2, play_rect: Rect2) -> void:
	var padding: float = pickup_spawn_config.pickup_edge_padding if pickup_spawn_config != null else 28.0
	pickup_position.y = clampf(pickup_position.y, play_rect.position.y + padding, play_rect.end.y - padding)
	spawn_entity(entity_id, pickup_position)


func _spawn_coin_pattern(play_rect: Rect2) -> void:
	var base_amount := int(round(_pickup_float(&"coin_pattern_amount", 9.0) * _coin_spawn_multiplier()))
	var amount := maxi(1, _pickup_amount(&"coin", base_amount))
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
	var lane_height: float = play_rect.size.y / float(maxi(1, _run_int(&"lane_count", 6)))
	var lane_margin := _pickup_float(&"coin_ribbon_lane_margin", 1.2)
	var spacing := _pickup_vector2(&"coin_pattern_spacing", Vector2(46.0, 42.0))
	var base_y: float = rng.randf_range(play_rect.position.y + lane_height * lane_margin, play_rect.end.y - lane_height * lane_margin)
	for i in range(amount):
		var x: float = play_rect.end.x + spawn_x_offset + float(i % columns) * spacing.x
		var t: float = float(i) / maxf(1.0, float(amount - 1))
		var y: float = base_y + sin(t * TAU) * lane_height * _pickup_float(&"coin_ribbon_amplitude_multiplier", 1.05)
		spawn_entity(&"coin", Vector2(x, clampf(y, play_rect.position.y + 28.0, play_rect.end.y - 28.0)))


func _spawn_coin_arc(play_rect: Rect2, amount: int) -> void:
	amount = maxi(3, amount)
	var y_padding := _pickup_float(&"coin_arc_y_padding", 120.0)
	var center := Vector2(play_rect.end.x + _pickup_float(&"coin_arc_center_x_offset", 150.0), rng.randf_range(play_rect.position.y + y_padding, play_rect.end.y - y_padding))
	var radius: float = _pickup_vector2(&"coin_pattern_spacing", Vector2(46.0, 42.0)).y * _pickup_float(&"coin_arc_radius_multiplier", 1.8)
	for i in range(amount):
		var t: float = float(i) / maxf(1.0, float(amount - 1))
		var angle_half_turns := _pickup_float(&"coin_arc_angle_half_turns", 0.72)
		var angle: float = lerpf(-PI * angle_half_turns, PI * angle_half_turns, t)
		spawn_entity(&"coin", center + Vector2(cos(angle) * radius, sin(angle) * radius))


func _spawn_coin_diamond(play_rect: Rect2, amount: int) -> void:
	var y_padding := _pickup_float(&"coin_diamond_y_padding", 115.0)
	var center := Vector2(play_rect.end.x + _pickup_float(&"coin_diamond_center_x_offset", 150.0), rng.randf_range(play_rect.position.y + y_padding, play_rect.end.y - y_padding))
	var spacing := _pickup_vector2(&"coin_pattern_spacing", Vector2(46.0, 42.0))
	var vertical_multiplier := _pickup_float(&"coin_diamond_vertical_multiplier", 1.35)
	var points := [
		Vector2(0.0, -spacing.y * vertical_multiplier),
		Vector2(spacing.x, 0.0),
		Vector2(0.0, spacing.y * vertical_multiplier),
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
		var x_range := _pickup_vector2(&"burst_greed_x_range", Vector2(70.0, 240.0))
		var y_padding := _pickup_float(&"burst_greed_y_padding", 70.0)
		var x := play_rect.end.x + rng.randf_range(x_range.x, x_range.y)
		var y := rng.randf_range(play_rect.position.y + y_padding, play_rect.end.y - y_padding)
		spawn_entity(&"coin", Vector2(x, y))
		burst_greed_remaining -= 1
		burst_greed_spawn_timer += maxf(0.01, burst_greed_spawn_interval)
	if burst_greed_timer <= 0.0:
		burst_greed_remaining = 0
		wave_cooldown = maxf(wave_cooldown, _pickup_float(&"burst_greed_end_wave_cooldown", 0.45))


func _param_float(params: Dictionary, key: String, fallback: float) -> float:
	if params.has(key):
		return float(params[key])
	return fallback


func _param_int(params: Dictionary, key: String, fallback: int) -> int:
	if params.has(key):
		return int(params[key])
	return fallback


func _apply_boost_gate_concentration(requests: Array, play_rect: Rect2) -> void:
	if not _has_upgrade(&"boost_gate_cluster"):
		return
	var params := _upgrade_params(&"boost_gate_cluster")
	var extra_count := int(params.get("extra_count", 2))
	var x_step := float(params.get("x_step", 72.0))
	var delay_step := float(params.get("delay_step", 0.12))
	var lane_spread := maxi(1, int(params.get("lane_spread", params.get("lane_step", 1))))
	var center_lane_chance := clampf(float(params.get("center_lane_chance", 0.0)), 0.0, 1.0)
	var x_jitter := maxf(0.0, float(params.get("x_jitter", 0.0)))
	var y_jitter := maxf(0.0, float(params.get("y_jitter", 0.0)))
	var delay_jitter := maxf(0.0, float(params.get("delay_jitter", 0.0)))
	var lane_count := _run_int(&"lane_count", 6)
	var additions: Array[Dictionary] = []
	for request in requests:
		if StringName(request.get("entity_id", &"")) != &"boost_gate":
			continue
		var lane := int(request.get("lane", 0))
		for i in range(extra_count):
			var lane_offset := 0
			if rng.randf() >= center_lane_chance:
				lane_offset = rng.randi_range(-lane_spread, lane_spread)
				if lane_offset == 0 and lane_count > 1:
					lane_offset = -1 if rng.randf() < 0.5 else 1
			var new_lane := clampi(lane + lane_offset, 0, maxi(0, lane_count - 1))
			var extra_request: Dictionary = request.duplicate()
			extra_request["lane"] = new_lane
			extra_request["delay"] = maxf(0.0, float(request.get("delay", 0.0)) + delay_step * float(i + 1) + rng.randf_range(-delay_jitter, delay_jitter))
			var request_position: Vector2 = request.get("position", Vector2.ZERO)
			var lane_height: float = play_rect.size.y / float(maxi(1, lane_count))
			extra_request["position"] = request_position + Vector2(
				x_step * float(i + 1) + rng.randf_range(-x_jitter, x_jitter),
				float(new_lane - lane) * lane_height + rng.randf_range(-y_jitter, y_jitter)
			)
			additions.append(extra_request)
	requests.append_array(additions)


func _coin_spawn_multiplier() -> float:
	var multiplier := 1.0
	if _has_upgrade(&"magnet_more_coins"):
		multiplier *= _upgrade_float(&"magnet_more_coins", "spawn_multiplier", 1.45)
	return multiplier


func _time_shard_initial_timer() -> float:
	if _is_time_shard_early(0.0):
		var early_initial := _pickup_float(&"time_shard_early_initial_timer", 0.0)
		if early_initial > 0.0:
			return _pickup_interval_seconds(&"time_shard", early_initial)
	return _pickup_interval_seconds(&"time_shard", _pickup_float(&"time_shard_initial_timer", 3.4))


func _time_shard_interval(survival_time: float) -> Vector2:
	if _is_time_shard_early(survival_time):
		var early_interval := _pickup_vector2(&"time_shard_early_interval", Vector2.ZERO)
		if early_interval.x > 0.0 and early_interval.y > 0.0:
			return _pickup_interval(&"time_shard", Vector2(minf(early_interval.x, early_interval.y), maxf(early_interval.x, early_interval.y)))
	var interval := _pickup_vector2(&"time_shard_interval", Vector2(3.2, 4.8))
	return _pickup_interval(&"time_shard", Vector2(minf(interval.x, interval.y), maxf(interval.x, interval.y)))


func _time_shard_pattern_amount(survival_time: float) -> int:
	var base_amount := 0
	if _is_time_shard_early(survival_time):
		var early_amount := int(_resource_property(pickup_spawn_config, &"time_shard_early_pattern_amount", 0))
		if early_amount > 0:
			base_amount = early_amount
	if base_amount <= 0:
		base_amount = int(_resource_property(pickup_spawn_config, &"time_shard_pattern_amount", 4))
	return maxi(1, _pickup_amount(&"time_shard", base_amount))


func _is_time_shard_early(survival_time: float) -> bool:
	var duration := _pickup_float(&"time_shard_early_duration_seconds", 0.0)
	return duration > 0.0 and survival_time < duration


func _on_route_segment_changed(_segment: Resource, _state: Dictionary) -> void:
	_reset_pickup_timers_for_segment()


func _reset_pickup_timers_for_segment() -> void:
	shard_timer = _time_shard_initial_timer()
	heart_timer = _heart_initial_timer()
	coin_timer = _rand_range(_coin_interval())
	generic_pickup_timers.clear()
	for rule in _generic_pickup_rules():
		var entity_id := StringName(_resource_property(rule, &"entity_id", &""))
		if entity_id == &"":
			continue
		generic_pickup_timers[entity_id] = _generic_initial_timer(rule)


func _update_generic_pickup_timers(delta: float, survival_time: float, play_rect: Rect2) -> void:
	for rule in _generic_pickup_rules():
		if not bool(_resource_property(rule, &"enabled", true)):
			continue
		var entity_id := StringName(_resource_property(rule, &"entity_id", &""))
		if entity_id == &"":
			continue
		var min_time := float(_resource_property(rule, &"min_survival_time_seconds", -1.0))
		if min_time >= 0.0 and survival_time < min_time:
			continue
		if not generic_pickup_timers.has(entity_id):
			generic_pickup_timers[entity_id] = _generic_initial_timer(rule)
		var timer := float(generic_pickup_timers.get(entity_id, _generic_initial_timer(rule))) - delta
		if timer <= 0.0:
			_spawn_generic_pickup_pattern(entity_id, rule, play_rect)
			timer = _rand_range(_generic_interval(rule))
		generic_pickup_timers[entity_id] = timer


func _spawn_generic_pickup_pattern(entity_id: StringName, rule: Resource, play_rect: Rect2) -> void:
	var amount := maxi(1, int(round(float(_resource_property(rule, &"pattern_amount", 1)) * maxf(0.0, float(_resource_property(rule, &"amount_multiplier", 1.0))))))
	var spacing := _rule_vector2(rule, &"pattern_spacing", Vector2(56.0, 0.0))
	var spawn_x_offset := float(_resource_property(rule, &"spawn_x_offset", 72.0))
	var y_padding := float(_resource_property(rule, &"y_padding", 68.0))
	var y_min := play_rect.position.y + y_padding
	var y_max := play_rect.end.y - y_padding
	var base_y := play_rect.get_center().y if y_min > y_max else rng.randf_range(y_min, y_max)
	base_y = _dangerous_resource_y(entity_id, base_y)
	for i in range(amount):
		var direction := -1.0 if i % 2 == 0 else 1.0
		var offset := Vector2(spacing.x * float(i), spacing.y * direction * ceilf(float(i) * 0.5))
		_spawn_pickup_in_play_rect(entity_id, Vector2(play_rect.end.x + spawn_x_offset, base_y) + offset, play_rect)


func _generic_pickup_rules() -> Array[Resource]:
	var table := _route_pickup_table()
	if table == null:
		return []
	var rules = _resource_property(table, &"pickup_rules", [])
	if not (rules is Array):
		return []
	var result: Array[Resource] = []
	for rule in rules:
		if rule == null:
			continue
		var entity_id := StringName(_resource_property(rule, &"entity_id", &""))
		if _is_builtin_pickup(entity_id):
			continue
		var interval := _rule_vector2(rule, &"interval_seconds", Vector2.ZERO)
		if interval.x <= 0.0 or interval.y <= 0.0:
			continue
		result.append(rule)
	return result


func _dangerous_resource_y(entity_id: StringName, fallback: float) -> float:
	if not _collector_dangerous_resource_active(entity_id):
		return fallback
	if entity_container == null:
		return fallback
	var hazards: Array[Node] = []
	for child in entity_container.get_children():
		if child == null or not is_instance_valid(child) or not ("data" in child) or child.data == null:
			continue
		if String(child.data.kind) == "hazard" or String(child.data.kind) == "boss_bullet":
			hazards.append(child)
	if hazards.is_empty():
		return fallback
	var hazard: Node = hazards[rng.randi_range(0, hazards.size() - 1)]
	if not ("position" in hazard):
		return fallback
	var bias := clampf(float(run_modifiers.get("dangerous_resource_bias", 0.0)), 0.0, 1.0)
	return lerpf(fallback, hazard.position.y + rng.randf_range(-36.0, 36.0), bias)


func _collector_dangerous_resource_active(entity_id: StringName) -> bool:
	if float(run_modifiers.get("dangerous_resource_bias", 0.0)) <= 0.0:
		return false
	if entity_id == &"common_cargo" or entity_id == &"rare_cargo":
		return true
	return false


func _generic_initial_timer(rule: Resource) -> float:
	var initial := float(_resource_property(rule, &"initial_timer_seconds", -1.0))
	if initial >= 0.0:
		return maxf(0.05, initial * _rule_interval_multiplier(rule))
	return _rand_range(_generic_interval(rule))


func _generic_interval(rule: Resource) -> Vector2:
	var interval := _rule_vector2(rule, &"interval_seconds", Vector2(20.0, 28.0))
	var multiplier := _rule_interval_multiplier(rule)
	return Vector2(maxf(0.05, minf(interval.x, interval.y) * multiplier), maxf(0.05, maxf(interval.x, interval.y) * multiplier))


func _rule_interval_multiplier(rule: Resource) -> float:
	return maxf(0.05, float(_resource_property(rule, &"interval_multiplier", 1.0)))


func _is_builtin_pickup(entity_id: StringName) -> bool:
	return entity_id == &"coin" or entity_id == &"time_shard" or entity_id == &"heart" or entity_id == &"boost_gate"


func _heart_initial_timer() -> float:
	return _pickup_interval_seconds(&"heart", _pickup_float(&"heart_initial_timer", 14.0))


func _heart_interval() -> Vector2:
	var interval := _pickup_vector2(&"heart_interval", Vector2(20.0, 32.0))
	return _pickup_interval(&"heart", Vector2(minf(interval.x, interval.y), maxf(interval.x, interval.y)))


func _coin_interval() -> Vector2:
	var interval := _pickup_vector2(&"coin_interval", Vector2(4.6, 7.2))
	return _pickup_interval(&"coin", Vector2(minf(interval.x, interval.y), maxf(interval.x, interval.y)))


func _pickup_enabled(entity_id: StringName) -> bool:
	var rule := _pickup_rule(entity_id)
	if rule == null:
		return true
	return bool(_resource_property(rule, &"enabled", true))


func _pickup_min_survival_time(entity_id: StringName, fallback: float) -> float:
	var rule := _pickup_rule(entity_id)
	if rule == null:
		return fallback
	var value := float(_resource_property(rule, &"min_survival_time_seconds", -1.0))
	return value if value >= 0.0 else fallback


func _pickup_interval(entity_id: StringName, base_interval: Vector2) -> Vector2:
	var multiplier := _pickup_interval_multiplier(entity_id)
	return Vector2(maxf(0.05, base_interval.x * multiplier), maxf(0.05, base_interval.y * multiplier))


func _pickup_interval_seconds(entity_id: StringName, seconds: float) -> float:
	return maxf(0.05, seconds * _pickup_interval_multiplier(entity_id))


func _pickup_interval_multiplier(entity_id: StringName) -> float:
	var rule := _pickup_rule(entity_id)
	if rule == null:
		return 1.0
	return maxf(0.05, float(_resource_property(rule, &"interval_multiplier", 1.0)))


func _pickup_amount(entity_id: StringName, base_amount: int) -> int:
	var rule := _pickup_rule(entity_id)
	if rule == null:
		return base_amount
	var multiplier := maxf(0.0, float(_resource_property(rule, &"amount_multiplier", 1.0)))
	return int(round(float(base_amount) * multiplier))


func _pickup_rule(entity_id: StringName) -> Resource:
	var table := _route_pickup_table()
	if table == null or not table.has_method("rule_for_entity"):
		return null
	return table.rule_for_entity(entity_id)


func _route_pickup_table() -> Resource:
	if route_segment == null or not route_segment.has_method("get_current_segment"):
		return null
	var segment: Resource = route_segment.get_current_segment()
	if segment == null:
		return null
	return _resource_property(segment, &"pickup_table", null) as Resource


func _has_upgrade(upgrade_id: StringName) -> bool:
	return upgrade_system != null and upgrade_system.has_method("has_upgrade") and upgrade_system.has_upgrade(upgrade_id)


func _upgrade_params(upgrade_id: StringName) -> Dictionary:
	if upgrade_system == null or not upgrade_system.has_method("get_upgrade_params"):
		return {}
	return upgrade_system.get_upgrade_params(upgrade_id)


func _upgrade_float(upgrade_id: StringName, key: String, fallback: float) -> float:
	var params := _upgrade_params(upgrade_id)
	return float(params[key]) if params.has(key) else fallback


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _pickup_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(pickup_spawn_config, property, fallback))


func _pickup_vector2(property: StringName, fallback: Vector2) -> Vector2:
	var value = _resource_property(pickup_spawn_config, property, fallback)
	return value if value is Vector2 else fallback


func _rule_vector2(rule: Resource, property: StringName, fallback: Vector2) -> Vector2:
	var value = _resource_property(rule, property, fallback)
	return value if value is Vector2 else fallback


func _spawn_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(spawn_config, property, fallback))


func _telegraph_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(spawn_telegraph_config, property, fallback))


func _run_int(property: StringName, fallback: int) -> int:
	return int(_resource_property(run_config, property, fallback))


func _rand_range(interval: Vector2) -> float:
	return rng.randf_range(interval.x, interval.y)
