class_name DeathWallSystem2D
extends Node

signal damage_dealt(amount: float)
signal particle_spawned(pos: Vector2, vel: Vector2, color: Color, life: float)
signal pulse_requested(duration: float, strength: float)

const SPEED_MODE_SLOW := 0
const SPEED_MODE_FAST := 2

var config: Resource
var wall_x := -100.0
var contact_time := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func configure(game_config: Resource) -> void:
	config = game_config.death_wall_config if game_config != null and "death_wall_config" in game_config else null


func reset(play_rect: Rect2) -> void:
	contact_time = 0.0
	wall_x = play_rect.position.x - _config_float(&"start_offset", 110.0)


func update_wall(
	delta: float,
	play_rect: Rect2,
	speed_mode: int,
	time_throttle: float,
	difficulty_level: float,
	player_left_edge: float,
	player_position: Vector2,
	god_mode: bool
) -> void:
	if config == null or not _config_bool(&"enabled", true):
		return

	var start_offset := _config_float(&"start_offset", 110.0)
	var pressure_multiplier := _config_float(&"speed_multiplier", 1.0)
	pressure_multiplier *= _difficulty_scale(difficulty_level, _config_float(&"max_speed_multiplier", 1.75))
	pressure_multiplier = clampf(pressure_multiplier, 0.0, _config_float(&"max_speed_multiplier", 1.75))
	if speed_mode == SPEED_MODE_SLOW:
		var normal_speed := _config_float(&"normal_advance_speed", 10.0)
		var slow_speed := _config_float(&"slow_advance_speed", 72.0)
		wall_x += lerpf(normal_speed, slow_speed, clampf(-time_throttle, 0.0, 1.0)) * pressure_multiplier * delta
	elif speed_mode == SPEED_MODE_FAST:
		var retreat_speed := _config_float(&"fast_retreat_speed", 175.0)
		wall_x = maxf(play_rect.position.x - start_offset, wall_x - retreat_speed * maxf(time_throttle, 0.0) * delta)
	else:
		wall_x += _config_float(&"normal_advance_speed", 10.0) * pressure_multiplier * delta

	wall_x = clampf(wall_x, play_rect.position.x - start_offset, play_rect.end.x + 48.0)

	if player_left_edge <= wall_x:
		contact_time += delta
		var grace := maxf(0.01, _config_float(&"contact_grace", 0.85))
		var pressure := clampf(contact_time / grace, 0.0, 1.0)
		pulse_requested.emit(
			_config_float(&"pulse_duration", 0.12),
			lerpf(_config_float(&"pulse_strength_min", 3.0), _config_float(&"pulse_strength_max", 10.0), pressure)
		)
		if contact_time >= grace and not god_mode:
			damage_dealt.emit(_config_float(&"damage_per_second", 3.0) * delta)
		_spawn_contact_particle(player_position)
	else:
		contact_time = maxf(0.0, contact_time - delta * 2.0)


func contact_pressure() -> float:
	return clampf(contact_time / maxf(0.01, _config_float(&"contact_grace", 0.85)), 0.0, 1.0)


func is_visible(play_rect: Rect2) -> bool:
	return config != null and _config_bool(&"enabled", true) and wall_x > play_rect.position.x - _config_float(&"start_offset", 110.0) + 2.0


func _spawn_contact_particle(player_position: Vector2) -> void:
	if _rng.randf() > _config_float(&"contact_particle_chance", 0.35):
		return
	var spread: Vector2 = _config_vector2(&"contact_particle_spread", Vector2(8.0, 42.0))
	var pos := player_position + Vector2(_rng.randf_range(-spread.x, spread.x), _rng.randf_range(-spread.y, spread.y))
	var vel := Vector2(_rng.randf_range(0.35, 1.0), _rng.randf_range(-0.45, 0.45)).normalized()
	vel *= _rng.randf_range(_config_float(&"contact_particle_speed_min", 120.0), _config_float(&"contact_particle_speed_max", 260.0))
	particle_spawned.emit(pos, vel, Color(1.0, 0.15, 0.1, 0.9), _config_float(&"contact_particle_life", 0.42))


func _config_bool(property: StringName, fallback: bool) -> bool:
	if config != null:
		var value = config.get(property)
		if value != null:
			return bool(value)
	return fallback


func _config_float(property: StringName, fallback: float) -> float:
	if config != null:
		var value = config.get(property)
		if value != null:
			return float(value)
	return fallback


func _config_vector2(property: StringName, fallback: Vector2) -> Vector2:
	if config != null:
		var value = config.get(property)
		if value is Vector2:
			return value
	return fallback


func _difficulty_scale(level: float, max_value: float) -> float:
	level = maxf(0.0, level)
	if max_value <= 1.0:
		return 1.0
	return 1.0 + (max_value - 1.0) * (level / (level + 3.0))
