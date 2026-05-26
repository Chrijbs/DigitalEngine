class_name CoinConfig
extends Resource

@export_multiline var description := ""

@export_group("Coins")
@export var coin_base_value := 1
@export var coin_score_value := 35.0
@export var coin_magnet_range := 160.0
@export var coin_magnet_speed_multiplier := 1.0
@export var coin_burst_speed_range := Vector2(260.0, 620.0)
@export var coin_burst_magnet_delay := 0.42
@export var fast_graze_coin_min := 4
@export var fast_graze_coin_max := 7
@export var max_combo_coin_bonus := 7
@export var unstable_kill_coin_amount := 1
@export var coin_pattern_spawn_min := 4.6
@export var coin_pattern_spawn_max := 7.2
@export var coin_pattern_amount := 9
@export var coin_pattern_min_time := 3.0
@export var coin_pattern_spacing := Vector2(46.0, 42.0)
@export var coin_collect_pitch_base := 1.0
@export var coin_collect_pitch_step := 0.06
@export var coin_collect_pitch_max := 1.75
@export var coin_text_color := Color(1.0, 0.86, 0.24)

@export_group("磁铁拉力常数")
@export var magnet_ultimate_max_speed := 800.0
@export var magnet_ultimate_range_offset := 400.0
@export var magnet_ultimate_mult := 12.0
@export var magnet_regular_max_speed := 450.0
@export var magnet_regular_mult := 7.0
