class_name PickupSpawnConfig2D
extends Resource

@export_group("Shared")
@export var pickup_edge_padding := 28.0

@export_group("Time Shards")
@export var time_shard_initial_timer := 3.4
@export var time_shard_spawn_x_offset := 44.0
@export var time_shard_y_jitter := 42.0
@export var time_shard_pattern_amount := 4
@export var time_shard_pattern_spacing := Vector2(48.0, 38.0)
@export var time_shard_arc_radius := 64.0

@export_group("Hearts")
@export var heart_initial_timer := 14.0
@export var heart_interval := Vector2(20.0, 32.0)
@export var heart_spawn_x_offset := 72.0

@export_group("Coins")
@export var coin_pattern_min_time := 3.0
@export var coin_spawn_x_offset := 70.0
@export var coin_ribbon_columns := 4
@export var coin_ribbon_initial_velocity := Vector2(-70.0, 0.0)
@export var coin_arc_initial_velocity := Vector2(-55.0, 0.0)
@export var coin_diamond_initial_velocity := Vector2(-60.0, 0.0)

@export_group("Burst")
@export var burst_shard_offset_x_range := Vector2(-60.0, 60.0)
@export var burst_shard_offset_y_range := Vector2(-80.0, 80.0)
