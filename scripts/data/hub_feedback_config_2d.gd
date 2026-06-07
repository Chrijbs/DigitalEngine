class_name HubFeedbackConfig2D
extends Resource

@export_group("Collector")
@export var collector_hold_seconds := 3.0
@export var collector_hold_decay_speed := 2.4
@export var collector_token_count := 18
@export var collector_stream_tokens_per_second_min := 10.0
@export var collector_stream_tokens_per_second_max := 34.0
@export var collector_stream_max_tokens_per_frame := 6
@export var collector_material_token_interval := 4
@export var collector_rare_material_token_interval := 8
@export var collector_token_absorb_seconds := 0.62
@export var collector_token_stagger_seconds := 0.018
@export var collector_throw_spawn_stagger_seconds := 0.014
@export var collector_throw_gravity := 1700.0
@export var collector_throw_initial_speed_min := 24.0
@export var collector_throw_initial_speed_max := 110.0
@export var collector_throw_initial_up_speed_min := 130.0
@export var collector_throw_initial_up_speed_max := 280.0
@export var collector_throw_floor_offset_min := 12.0
@export var collector_throw_floor_offset_max := 32.0
@export var collector_throw_absorb_delay_seconds := 0.02

@export_group("Mission Board")
@export var mission_token_count := 10
@export var mission_ground_collect_radius := 34.0
@export var mission_ground_magnet_radius := 96.0
@export var mission_ground_spawn_stagger_seconds := 0.025
@export var mission_ground_gravity := 1500.0
@export var mission_ground_initial_speed_min := 20.0
@export var mission_ground_initial_speed_max := 90.0
@export var mission_ground_initial_up_speed_min := 80.0
@export var mission_ground_initial_up_speed_max := 180.0
@export var mission_ground_floor_offset_min := 14.0
@export var mission_ground_floor_offset_max := 34.0
@export var mission_ground_bounce_damping := 0.25
@export var mission_ground_horizontal_damping := 0.45
@export var mission_ground_max_bounces := 1
@export var mission_ground_rest_velocity := 85.0
@export var mission_ground_collect_seconds := 0.22
@export var mission_floating_number_seconds := 0.72
@export var mission_floating_number_rise := 48.0

@export_group("Hangar")
@export var hangar_platform_move_seconds := 0.42
