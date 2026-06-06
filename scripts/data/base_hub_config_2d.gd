class_name BaseHubConfig2D
extends Resource

@export_group("Map")
@export var visual_pack: Resource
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
@export var terminal_camera_follow_speed := 2.8
@export var terminal_camera_zoom_speed := 2.6
@export var camera_limits_enabled := false
@export var camera_limit_margin := 0.0

@export_group("Scenes")
@export_file("*.tscn") var main_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var preparation_scene_path := "res://scenes/ui/preparation_screen_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"

@export_group("UI")
@export var prompt_prefix := ""
@export var idle_prompt_key := ""
@export var idle_prompt_title := ""
@export var status_format := ""
@export var status_coin_format := ""
@export var status_material_format := ""
@export var status_empty_material_text := ""
@export var status_best_format := ""
@export var collector_ready_text := ""
@export var collector_empty_text := ""
@export var core_level_format := ""
@export var core_progress_format := ""
@export var dock_terminal_panels := false
@export var terminal_panel_horizontal_margin := 260.0
@export var terminal_panel_bottom_margin := 34.0
@export var terminal_panel_height := 420.0
@export var terminal_panel_max_width := 1240.0
@export var local_terminal_split_layout := true
@export var local_terminal_side_margin := 56.0
@export var local_terminal_top_margin := 72.0
@export var local_terminal_bottom_margin := 56.0
@export var local_terminal_center_gap_min := 280.0
@export var local_terminal_header_reserved_height := 96.0
@export var local_terminal_list_width := 420.0
@export var local_terminal_right_width := 430.0
@export var local_terminal_detail_height := 230.0
@export var local_terminal_min_center_gap := 120.0
@export var local_terminal_slide_offset := 104.0
@export var local_terminal_slide_seconds := 0.24
@export var local_terminal_overlay_panel_style: StyleBox
@export_multiline var idle_prompt := ""
@export_multiline var facility_prompt_format := ""
@export_multiline var onboarding_status_suffix := ""
@export_multiline var onboarding_idle_prompt := ""
