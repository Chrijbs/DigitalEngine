class_name SpawnConfig
extends Resource

@export_multiline var description := ""

@export_group("生成与难度")
@export var difficulty_speed_growth := 0.024
@export var hazard_width_range := Vector2(70.0, 118.0)
@export var hazard_height_range := Vector2(34.0, 62.0)
@export var hazard_speed_factor_range := Vector2(0.88, 1.18)
@export var formation_spawn_gap_min := 2.15
@export var formation_spawn_gap_max := 3.25
@export var formation_gap_difficulty_reduction := 0.009
@export var formation_min_cooldown := 0.95
@export var skill_formation_gap_reduction_per_pick := 0.3
@export var formation_lane_jitter := 0.0
@export var formation_column_jitter := 0.0
@export var skill_enemy_speed_increase_per_pick := 0.28
@export var skill_enemy_speed_max_multiplier := 1.55
@export var skill_timer_rate_increase_per_pick := 0.5
@export var skill_timer_rate_max_multiplier := 3.0

@export_group("碰撞与奖励")
@export var time_shard_spawn_min := 3.2
@export var time_shard_spawn_max := 4.8
@export var time_shard_edge_bias := 0.7
