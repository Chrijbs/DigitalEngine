class_name DeathWallConfig
extends Resource

@export_multiline var description := ""

@export_group("激光墙")
@export var death_wall_slow_advance_speed := 72.0
@export var death_wall_normal_advance_speed := 10.0
@export var death_wall_fast_retreat_speed := 175.0
@export var death_wall_contact_grace := 0.85
@export var death_wall_damage_per_second := 3.0
@export var death_wall_start_offset := 110.0
@export var skill_death_wall_speed_increase_per_pick := 0.36
@export var skill_death_wall_speed_max_multiplier := 1.75
