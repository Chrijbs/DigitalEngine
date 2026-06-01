class_name PickupSpawnConfig2D
extends Resource

@export_group("Shared")
@export var pickup_edge_padding := 28.0

@export_group("Time Shards")
@export var time_shard_initial_timer := 3.4
@export var time_shard_interval := Vector2(3.2, 4.8)
@export_range(0.0, 1.0, 0.01) var time_shard_edge_bias := 0.7
@export var time_shard_spawn_x_offset := 44.0
@export var time_shard_y_jitter := 42.0
@export var time_shard_pattern_amount := 4
@export var time_shard_pattern_spacing := Vector2(48.0, 38.0)
@export var time_shard_arc_radius := 64.0

@export_group("Early Time Shards")
@export var time_shard_early_duration_seconds := 0.0
@export var time_shard_early_initial_timer := 0.0
@export var time_shard_early_interval := Vector2.ZERO
@export var time_shard_early_pattern_amount := 0

@export_group("Time Shard Collection")
@export var time_shard_magnet_base_speed := 450.0
@export var time_shard_magnet_range := 220.0
@export var ultimate_magnet_range_offset := 400.0
@export var ultimate_magnet_base_speed := 800.0
@export var ultimate_magnet_speed_multiplier := 12.0
@export var regular_magnet_speed_multiplier := 7.0

@export_group("Hearts")
@export var heart_initial_timer := 14.0
@export var heart_interval := Vector2(20.0, 32.0)
@export var heart_spawn_x_offset := 72.0

@export_group("Coins")
@export var coin_pattern_min_time := 3.0
@export var coin_interval := Vector2(4.6, 7.2)
@export var coin_pattern_amount := 9
@export var coin_pattern_spacing := Vector2(46.0, 42.0)
@export var coin_spawn_x_offset := 70.0
@export var coin_ribbon_columns := 4
@export var coin_ribbon_lane_margin := 1.2
@export var coin_ribbon_amplitude_multiplier := 1.05
@export var coin_arc_center_x_offset := 150.0
@export var coin_arc_y_padding := 120.0
@export var coin_arc_radius_multiplier := 1.8
@export var coin_arc_angle_half_turns := 0.72
@export var coin_diamond_center_x_offset := 150.0
@export var coin_diamond_y_padding := 115.0
@export var coin_diamond_vertical_multiplier := 1.35
@export var coin_ribbon_initial_velocity := Vector2(-70.0, 0.0)
@export var coin_arc_initial_velocity := Vector2(-55.0, 0.0)
@export var coin_diamond_initial_velocity := Vector2(-60.0, 0.0)
@export var coin_magnet_range := 160.0
@export var coin_magnet_base_speed := 980.0
@export var coin_magnet_acceleration := 1400.0
@export var coin_magnet_speed_multiplier := 1.0

@export_group("Burst")
@export var burst_shard_offset_x_range := Vector2(-60.0, 60.0)
@export var burst_shard_offset_y_range := Vector2(-80.0, 80.0)
@export var burst_greed_x_range := Vector2(70.0, 240.0)
@export var burst_greed_y_padding := 70.0
@export var burst_greed_end_wave_cooldown := 0.45
