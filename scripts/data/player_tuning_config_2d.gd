class_name PlayerTuningConfig2D
extends Resource

@export_group("Visual")
@export var player_visual_config: Resource

@export_group("Movement")
@export var player_home_x := 180.0
@export var player_homing_strength := 4.0
@export var player_move_speed := 600.0
@export var player_acceleration := 2000.0
@export var player_drag := 900.0
@export var player_slow_speed_scale := 0.5
@export var player_fast_speed_scale := 2.0

@export_group("Survival")
@export var player_lives := 3
@export var player_collision_size := Vector2(52.0, 42.0)
@export var player_slow_collision_size := Vector2(24.0, 18.0)
@export var player_normal_graze_distance := 38.0
@export var player_slow_graze_distance := 64.0
@export var player_invulnerable_duration := 0.5
@export var fast_overdrive_hitbox_scale := 0.22

@export_group("Brake Drift")
@export var brake_forward_drift_speed := 400.0
@export var brake_forward_drift_decay := 600.0

@export_group("Catapult Stacking")
@export var boost_catapult_max_duration := 1.35
@export var boost_catapult_max_velocity := 1900.0
@export var boost_catapult_stack_duration_multiplier := 0.55
@export var boost_catapult_stack_velocity_multiplier := 0.5

@export_group("Interaction")
@export_range(0.0, 0.9, 0.01) var gravity_resistance := 0.5
