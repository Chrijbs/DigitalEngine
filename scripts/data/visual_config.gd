class_name VisualConfig
extends Resource

@export_multiline var description := ""

@export_group("背景")
@export var background_texture: Texture2D
@export var background_tint := Color(0.7, 0.75, 0.95, 1.0)
@export var background_fill_color := Color(0.022, 0.028, 0.043)

@export_group("布局")
@export var play_margin_left := 96.0
@export var play_margin_right := 96.0
@export var play_margin_top := 180.0
@export var play_margin_bottom := 110.0
@export var vertical_slots := 6

@export_group("游玩区域")
@export var play_area_fill_color := Color(0.04, 0.048, 0.065)
@export var play_area_border_color := Color(0.08, 0.095, 0.12, 0.82)
@export var play_area_edge_color := Color(0.28, 0.38, 0.48, 0.75)

@export_group("字体")
@export var default_font: Font

@export_group("死亡墙")
@export var death_wall_start_offset := 0.0
@export var death_wall_contact_grace := 0.0
@export var death_wall_fill_color := Color(1.0, 0.15, 0.15, 0.14)
@export var death_wall_line_color := Color(1.0, 0.2, 0.2, 0.8)

@export_group("狂热模式")
@export var fever_text_color := Color.WHITE
@export var fever_overlay_alpha := 0.0
@export var fever_speed_line_count := 0
@export var fever_speed_line_alpha := 0.0