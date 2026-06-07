class_name HubVisualPack2D
extends Resource

@export_group("Collector")
@export var collector_coin_color := Color(1.0, 0.76, 0.24, 1.0)
@export var collector_material_color := Color(0.34, 0.72, 1.0, 1.0)
@export var collector_rare_material_color := Color(0.82, 0.74, 1.0, 1.0)
@export var collector_data_color := Color(0.0, 0.95, 0.58, 1.0)
@export var collector_empty_color := Color(0.28, 0.34, 0.42, 1.0)
@export var coin_token_texture: Texture2D
@export var common_cargo_token_texture: Texture2D
@export var rare_cargo_token_texture: Texture2D
@export var hub_token_sprite_scale := Vector2(0.18, 0.18)
@export var cargo_token_sprite_scale := Vector2(0.42, 0.42)

@export_group("Mission Board")
@export var mission_reward_color := Color(1.0, 0.82, 0.2, 1.0)

@export_group("Core")
@export var core_progress_color := Color(0.0, 0.95, 0.58, 1.0)
@export var core_background_color := Color(0.08, 0.11, 0.16, 1.0)
@export var core_ready_color := Color(0.34, 0.58, 1.0, 1.0)

@export_group("Hangar")
@export var hangar_platform_color := Color(0.38, 0.56, 1.0, 1.0)
