class_name HubVisualPack2D
extends Resource

@export_group("Map")
@export var tile_set: TileSet

@export_group("Camera")
@export var focus_transition_speed := 7.0

@export_group("Collector")
@export var collector_hold_seconds := 0.85
@export var collector_hold_decay_speed := 2.4
@export var collector_token_count := 18
@export var collector_stream_tokens_per_second_min := 10.0
@export var collector_stream_tokens_per_second_max := 34.0
@export var collector_stream_max_tokens_per_frame := 6
@export var collector_material_token_interval := 4
@export var collector_token_burst_radius := 96.0
@export var collector_token_absorb_seconds := 0.62
@export var collector_token_stagger_seconds := 0.018
@export var collector_coin_color := Color(1.0, 0.76, 0.24, 1.0)
@export var collector_material_color := Color(0.34, 0.72, 1.0, 1.0)
@export var collector_data_color := Color(0.0, 0.95, 0.58, 1.0)
@export var collector_empty_color := Color(0.28, 0.34, 0.42, 1.0)

@export_group("Mission Board")
@export var mission_token_count := 12
@export var mission_token_burst_radius := 72.0
@export var mission_token_absorb_seconds := 0.46
@export var mission_reward_color := Color(1.0, 0.82, 0.2, 1.0)

@export_group("Core")
@export var core_progress_color := Color(0.0, 0.95, 0.58, 1.0)
@export var core_background_color := Color(0.08, 0.11, 0.16, 1.0)
@export var core_ready_color := Color(0.34, 0.58, 1.0, 1.0)

@export_group("Hangar")
@export var hangar_platform_move_seconds := 0.42
@export var hangar_platform_color := Color(0.38, 0.56, 1.0, 1.0)
