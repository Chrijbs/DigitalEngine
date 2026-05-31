class_name WorldBackgroundConfig2D
extends Resource

@export var layers: Array[Resource] = []

@export_group("Fallback")
@export var background_fill_color := Color(0.08, 0.09, 0.13, 1.0)
@export var draw_reserved_ui_bands := true
@export var reserved_ui_band_color := Color(0.025, 0.027, 0.04, 1.0)
@export var reserved_ui_band_border_color := Color(0.2, 0.36, 0.62, 0.35)
@export var reserved_ui_band_border_width := 2.0

@export_group("Guides")
@export var draw_play_area_guides := true
@export var background_streak_color := Color(0.18, 0.28, 0.38, 0.3)
@export var lane_line_color := Color(0.16, 0.2, 0.26, 0.32)
@export var formation_preview_color := Color(1.0, 0.7, 0.25, 0.35)
@export var background_streak_speed := 120.0
@export var background_streak_spacing := 180.0
@export var background_streak_count := 10
