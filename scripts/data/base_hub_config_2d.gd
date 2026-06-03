class_name BaseHubConfig2D
extends Resource

@export_group("Map")
@export var tile_set: TileSet
@export var map_size := Vector2i(34, 20)
@export var tile_size := Vector2i(32, 32)
@export var background_color := Color.BLACK
@export var player_start_position := Vector2(544, 320)
@export var movement_bounds := Rect2(Vector2(64, 64), Vector2(960, 512))

@export_group("Player")
@export var fallback_player_texture: Texture2D
@export var player_speed := 260.0
@export var player_sprite_scale := Vector2.ONE
@export var player_acceleration := 1100.0
@export var player_deceleration := 1500.0
@export var player_gravity := 1450.0
@export var player_jump_velocity := 430.0
@export var player_max_fall_speed := 900.0
@export var player_floor_snap_length := 8.0

@export_group("Camera")
@export var camera_zoom := Vector2.ONE
@export var camera_follow_offset := Vector2.ZERO
@export var camera_follow_speed := 0.0
@export var camera_limits_enabled := false
@export var camera_limit_margin := 0.0

@export_group("Scenes")
@export_file("*.tscn") var main_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var preparation_scene_path := "res://scenes/ui/preparation_screen_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"

@export_group("UI")
@export var prompt_prefix := ""
@export var status_format := ""
@export_multiline var idle_prompt := ""
@export_multiline var facility_prompt_format := ""
