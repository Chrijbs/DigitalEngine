class_name HudUIText2D
extends Resource

@export_group("Gameplay HUD")
@export var score_label := ""
@export var coin_label := ""
@export var score_value_format := "%06d"
@export var time_value_format := "%03d"
@export var coin_value_format := "%05d"
@export var dial_value_format := "%02d"
@export var reserve_format := "%d/%d"
@export var reserve_empty_text := ""
@export var distance_format := "DIST %04dm"
@export var route_segment_format := "ROUTE %s"
@export var route_segment_empty_text := ""
@export var upgrade_applied_format := "UPGRADE %s"

@export_group("Pause")
@export var pause_title := ""
@export var pause_subtitle := ""
@export var pause_score_label := ""
@export var pause_time_label := ""
@export var pause_coin_label := ""
@export var pause_level_label := ""
@export var pause_level_value_format := "%02d"
@export var mission_title := ""
@export var mission_empty_text := ""
@export var mission_format := ""
@export var resume_button_text := ""
@export var restart_button_text := ""
@export var title_button_text := ""
@export var settings_button_text := ""
@export var base_button_text := ""

@export_group("Pause Settings")
@export var settings_title := ""
@export var audio_title := ""
@export var master_volume_label := ""
@export var music_volume_label := ""
@export var sfx_volume_label := ""
@export var display_title := ""
@export var resolution_label := ""
@export var fullscreen_text := ""
@export var vsync_text := ""
@export var reset_button_text := ""
@export var back_button_text := ""
@export var percent_format := "%d%%"

@export_group("Run End")
@export var game_over_label := ""
