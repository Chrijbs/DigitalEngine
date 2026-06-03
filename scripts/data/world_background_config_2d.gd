class_name WorldBackgroundConfig2D
extends Resource

@export var layers: Array[Resource] = []

@export_group("Fallback")
@export var background_fill_color := Color(0.08, 0.09, 0.13, 1.0)
@export var draw_reserved_ui_bands := true
@export var reserved_ui_band_color := Color(0.025, 0.027, 0.04, 1.0)
@export var reserved_ui_band_border_color := Color(0.2, 0.36, 0.62, 0.35)
@export var reserved_ui_band_border_width := 2.0

@export_group("Starfield")
@export var starfield_texture: Texture2D
@export var starfield_tint := Color.WHITE
@export_range(0.0, 1.0, 0.01) var starfield_opacity := 1.0
@export var starfield_scale := Vector2.ONE
@export var starfield_fit_height_to_viewport := true
@export var starfield_scroll_speed := 12.0

@export_group("Cloud Band")
@export var cloud_band_enabled := false
@export var cloud_dark_texture: Texture2D
@export var cloud_light_texture: Texture2D
@export var cloud_source_rects: Array[Rect2] = []
@export var cloud_seed := 4817
@export var cloud_patch_count := 14
@export var cloud_spacing := 260.0
@export var cloud_scroll_speed := 44.0
@export var cloud_dark_scroll_speed := 32.0
@export var cloud_light_scroll_speed := 48.0
@export var cloud_dark_phase_offset := 0.0
@export var cloud_light_phase_offset := 1460.0
@export var cloud_dark_seed_offset := 0
@export var cloud_light_seed_offset := 89
@export var cloud_bottom_offset := -18.0
@export var cloud_scale_range := Vector2(0.72, 1.05)
@export var cloud_x_jitter := 220.0
@export var cloud_y_jitter := 8.0
@export var cloud_dark_tint := Color(0.29, 0.27, 0.45, 1.0)
@export_range(0.0, 1.0, 0.01) var cloud_dark_opacity := 1.0
@export var cloud_dark_vertical_offset := 0.0
@export var cloud_dark_scale_offset := 0.04
@export var cloud_light_tint := Color(0.86, 0.87, 0.94, 1.0)
@export_range(0.0, 1.0, 0.01) var cloud_light_opacity := 0.92
@export var cloud_light_vertical_offset := -6.0
@export var cloud_light_scale_offset := -0.02

@export_group("Guides")
@export var draw_play_area_guides := true
@export var background_streak_color := Color(0.18, 0.28, 0.38, 0.3)
@export var lane_line_color := Color(0.16, 0.2, 0.26, 0.32)
@export var formation_preview_color := Color(1.0, 0.7, 0.25, 0.35)
@export var background_streak_speed := 120.0
@export var background_streak_spacing := 180.0
@export var background_streak_count := 10
