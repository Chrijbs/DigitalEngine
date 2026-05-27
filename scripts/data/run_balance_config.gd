class_name RunBalanceConfig
extends Resource

@export_multiline var description := ""

@export_group("速度模式")
@export var base_scroll_speed := 360.0
@export var slow_world_scale := 0.52
@export var fast_world_scale := 3.0
@export var slow_score_multiplier := 0.45
@export var fast_score_multiplier := 3.0

@export_group("碰撞与奖励")
@export var time_shard_bonus_seconds := 2.0
@export var time_shard_bonus_reduction_per_skill := 0.5
@export var time_shard_min_bonus_seconds := 0.5
@export var boost_gate_bonus_seconds := 0.5
@export var near_miss_gap := 22.0
@export var normal_graze_distance := 38.0
@export var slow_graze_distance := 64.0
@export var near_miss_score := 90.0
@export var near_miss_fast_time_bonus := 0.1
@export var fast_combo_time_refund_per_stack := 0.045
@export var perfect_column_time_bonus := 0.22

@export_group("奖励分数")
@export var graze_score_slow := 300.0
@export var graze_score_normal := 190.0
@export var time_shard_score := 260.0
@export var boost_gate_score := 500.0
@export var hazard_hit_penalty := 120.0

@export_group("得分")
@export var base_score_per_second := 28.0

@export_group("Gravity Holes")
@export_range(0.0, 0.9, 0.01) var gravity_resistance := 0.0
@export var gravity_slingshot_multiplier := 1.0

@export_group("连锁")
@export var combo_window_seconds := 2.2
@export var combo_bonus_per_stack := 0.16
@export var max_combo_stacks := 12
@export var unstable_explosion_radius := 190.0
@export var unstable_explosion_score := 650.0

@export_group("高速过载")
@export var fast_overdrive_threshold := 0.72
@export var fast_overdrive_grace := 1.25
@export var fast_overdrive_hitbox_scale := 0.22
@export var fast_overdrive_timer_rate := 6.0
@export var boost_burst_threshold := 0.68

@export_group("局内进化")
@export var evolution_score_step := 100000.0
@export var evolution_max_stages := 3
@export var enemy_speed_difficulty_cap := 1.6

@export_group("局外成长调试")
@export var reset_progression_on_start := false
@export_range(-1, 999999, 1) var initial_currency_override := -1

@export_group("游戏区域")
@export var play_area_margin_left := 96.0
@export var play_area_margin_right := 96.0
@export var play_area_top := 180.0
@export var play_area_bottom_margin := 110.0

@export_group("视觉尺寸")
@export var hazard_texture_scale := 1.15
@export var time_shard_visual_size := Vector2(42.0, 42.0)
@export var boost_gate_visual_size := Vector2(54.0, 54.0)
@export var speed_effect_visual_size := Vector2(42.0, 42.0)

@export_group("玩家与连击参数")
@export var player_home_x := 180.0
@export var player_homing_strength := 4.0
@export var combo_time_refund_cap := 0.55
