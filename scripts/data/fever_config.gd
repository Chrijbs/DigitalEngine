class_name FeverConfig
extends Resource

@export_multiline var description := ""

@export_group("Fever")
@export var fever_enter_combo_stacks := 12
@export var fever_exit_combo_stacks := 11
@export var fever_min_duration := 2.0
@export var fever_coin_multiplier := 2.0
@export var fever_score_multiplier := 1.25
@export var fever_coin_magnet_bonus := 120.0
@export var fever_coin_magnet_speed_multiplier := 1.4
@export var fever_coin_pattern_interval := 1.15
@export var fever_coin_pattern_amount := 8
@export var fever_text_color := Color(1.0, 0.72, 0.18)
@export_range(0.0, 1.0, 0.01) var fever_overlay_alpha := 0.22
@export var fever_speed_line_count := 28
@export var fever_speed_line_alpha := 0.42
@export var fever_exit_throttle := 0.0
