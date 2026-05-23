class_name DeathWallController
extends Node

signal damage_dealt(amount: float)
signal particle_spawned(pos: Vector2, vel: Vector2, color: Color, life: float)
signal pulse_requested(duration: float, strength: float)

@export var config: DeathWallConfig

# Laser wall state
var death_wall_x := -100.0
var death_wall_contact_time := 0.0

var rng := RandomNumberGenerator.new()

# Config parameters cached from config resource
var death_wall_slow_advance_speed := 16.0
var death_wall_normal_advance_speed := 46.0
var death_wall_fast_retreat_speed := 210.0
var death_wall_contact_grace := 0.22
var death_wall_damage_per_second := 14.0
var death_wall_start_offset := 340.0
var skill_death_wall_speed_increase_per_pick := 0.25
var skill_death_wall_speed_max_multiplier := 1.75

func _ready() -> void:
	rng.randomize()
	_init_configs()

func _init_configs() -> void:
	if config != null:
		death_wall_slow_advance_speed = config.death_wall_slow_advance_speed
		death_wall_normal_advance_speed = config.death_wall_normal_advance_speed
		death_wall_fast_retreat_speed = config.death_wall_fast_retreat_speed
		death_wall_contact_grace = config.death_wall_contact_grace
		death_wall_damage_per_second = config.death_wall_damage_per_second
		death_wall_start_offset = config.death_wall_start_offset
		skill_death_wall_speed_increase_per_pick = config.skill_death_wall_speed_increase_per_pick
		skill_death_wall_speed_max_multiplier = config.skill_death_wall_speed_max_multiplier

func reset(play_rect: Rect2) -> void:
	death_wall_x = play_rect.position.x - death_wall_start_offset
	death_wall_contact_time = 0.0

func update(
	delta: float,
	play_rect: Rect2,
	active_mode: int,
	time_throttle: float,
	death_wall_fast_retreat_bonus: float,
	player_left_edge: float,
	player_position: Vector2,
	god_mode: bool,
	is_near_death_grace: bool,
	skill_difficulty_level: int
) -> void:
	if death_wall_x == -100.0:
		death_wall_x = play_rect.position.x - death_wall_start_offset

	var wall_pressure := _get_skill_death_wall_speed_multiplier(skill_difficulty_level)
	if active_mode == 0: # SpeedMode.SLOW
		death_wall_x += lerpf(death_wall_normal_advance_speed, death_wall_slow_advance_speed, -time_throttle) * wall_pressure * delta
	elif active_mode == 2: # SpeedMode.FAST
		death_wall_x = maxf(play_rect.position.x - death_wall_start_offset, death_wall_x - (death_wall_fast_retreat_speed + death_wall_fast_retreat_bonus) * time_throttle * delta)
	else:
		death_wall_x += death_wall_normal_advance_speed * wall_pressure * delta

	death_wall_x = clampf(death_wall_x, play_rect.position.x - death_wall_start_offset, play_rect.end.x)
	
	if player_left_edge <= death_wall_x:
		death_wall_contact_time += delta
		var pressure := clampf(death_wall_contact_time / death_wall_contact_grace, 0.0, 1.0)
		pulse_requested.emit(0.12, lerpf(3.0, 10.0, pressure))
		if death_wall_contact_time >= death_wall_contact_grace:
			if not god_mode and not is_near_death_grace:
				damage_dealt.emit(death_wall_damage_per_second * delta)
		if rng.randf() < 0.35:
			var p_pos := player_position + Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0))
			var p_vel := Vector2(-rng.randf_range(80.0, 200.0), rng.randf_range(-60.0, 60.0))
			particle_spawned.emit(p_pos, p_vel, Color(1.0, 0.2, 0.2, 0.9), 0.35)
	else:
		death_wall_contact_time = maxf(death_wall_contact_time - delta * 2.0, 0.0)

func _get_skill_death_wall_speed_multiplier(skill_difficulty_level: int) -> float:
	var max_val := skill_death_wall_speed_max_multiplier
	var level := float(skill_difficulty_level)
	return 1.0 + (max_val - 1.0) * (level / (level + 3.0))
