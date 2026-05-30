class_name GameConfig2D
extends Resource

@export_group("Run")
@export var feedback_visual_config: Resource
@export var world_background_config: Resource
@export var pickup_spawn_config: Resource
@export var rewind_config: Resource
@export var death_wall_config: Resource
@export var start_time_seconds := 60.0
@export var max_time_seconds := 120.0
@export var base_score_per_second := 28.0
@export var boss_score_threshold := 100000.0

@export_group("Playfield")
@export var play_margin_left := 0.0
@export var play_margin_right := 0.0
@export var play_margin_top := 0.0
@export var play_margin_bottom := 0.0
@export var lane_count := 6

@export_group("Player")
@export var player_visual_config: Resource
@export var player_home_x := 180.0
@export var player_homing_strength := 4.0
@export var player_move_speed := 600.0
@export var player_acceleration := 2000.0
@export var player_drag := 900.0
@export var player_lives := 3
@export var player_collision_size := Vector2(52.0, 42.0)
@export var player_slow_collision_size := Vector2(24.0, 18.0)
@export var player_normal_graze_distance := 38.0
@export var player_slow_graze_distance := 64.0
@export var player_slow_speed_scale := 0.5
@export var player_fast_speed_scale := 2.0
@export var player_invulnerable_duration := 0.5

@export_group("Time Modes")
@export var fast_world_scale := 3.0
@export var slow_world_scale := 0.52
@export var fast_score_multiplier := 3.0
@export var slow_score_multiplier := 0.45
@export var fast_timer_rate := 0.45
@export var slow_timer_rate := 2.0
@export var time_throttle_acceleration := 2.8
@export var time_throttle_return_speed := 2.2
@export var fast_launch_acceleration := 2.4
@export var fast_launch_max_speed := 1.75
@export var brake_force := 5.6
@export var throttle_coast_drag := 2.4
@export var brake_forward_drift_speed := 400.0
@export var brake_forward_drift_decay := 600.0
@export var fast_overdrive_threshold := 0.72
@export var fast_overdrive_grace := 1.25
@export var fast_overdrive_hitbox_scale := 0.22
@export var fast_overdrive_timer_rate := 6.0
@export var boost_burst_threshold := 0.68
@export_range(0.0, 0.9, 0.01) var gravity_resistance := 0.5
@export var fast_combo_time_refund_per_stack := 0.045
@export var combo_time_refund_cap := 0.55
@export var graze_slow_motion_bonus_seconds := 0.0
@export var graze_slow_motion_max_seconds := 0.0
@export_range(0.01, 1.0, 0.01) var graze_slow_motion_time_scale := 0.3

@export_group("Run Difficulty")
@export var difficulty_stage_seconds := 45.0
@export var timer_rate_difficulty_max_multiplier := 3.0

@export_group("Upgrade Progression")
@export var upgrade_base_score := 20000.0
@export var upgrade_score_growth := 1.65
@export var upgrade_choice_count := 3

@export_group("Time Skills")
@export var time_snap_duration := 1.0
@export var time_snap_cooldown := 8.0
@export_range(0.0, 1.0, 0.01) var time_snap_energy_cost_ratio := 0.5
@export var time_snap_engine_scale := 0.05
@export var time_burst_cooldown := 20.0
@export var max_energy := 60.0
@export var burst_shard_count := 5

@export_group("Reward")
@export var combo_window_seconds := 0.5
@export var max_combo_stacks := 12
@export var combo_bonus_per_stack := 0.16
@export var fever_enter_combo_stacks := 12
@export var fever_exit_combo_stacks := 11
@export var fever_min_duration := 2.0
@export var fever_score_multiplier := 1.25
@export var graze_energy_slow := 8.0
@export var graze_energy_normal := 16.0
@export var graze_energy_fast := 24.0
@export var combo_drain_slow_mult := 1.9
@export var combo_drain_fast_mult := 0.65
@export var graze_score_slow := 300.0
@export var graze_score_normal := 190.0
@export var hazard_hit_penalty := 120.0
@export var time_shard_bonus_seconds := 2.0
@export var time_shard_bonus_reduction_per_difficulty := 0.5
@export var time_shard_min_bonus_seconds := 0.5
@export var boost_gate_bonus_seconds := 0.5
@export var boost_collect_catapult_duration := 0.7
@export var boost_collect_catapult_velocity := 950.0
@export var boost_collect_catapult_decay := 950.0
@export var near_miss_gap := 22.0
@export var near_miss_score := 90.0
@export var near_miss_fast_time_bonus := 0.1
@export var perfect_column_time_bonus := 0.22

@export_group("Spawn")
@export var base_scroll_speed := 360.0
@export var wave_gap_min := 2.15
@export var wave_gap_max := 3.25
@export var wave_gap_difficulty_reduction := 0.009
@export var wave_min_cooldown := 0.95
@export var time_shard_interval := Vector2(3.2, 4.8)
@export var time_shard_edge_bias := 0.7
@export var time_shard_magnet_base_speed := 450.0
@export var coin_interval := Vector2(4.6, 7.2)
@export var coin_pattern_min_time := 3.0
@export var coin_pattern_amount := 9
@export var coin_pattern_spacing := Vector2(46.0, 42.0)
@export var coin_magnet_range := 160.0
@export var coin_magnet_base_speed := 980.0
@export var coin_magnet_acceleration := 1400.0
@export var coin_magnet_speed_multiplier := 1.0
@export var time_shard_magnet_range := 220.0
@export var ultimate_magnet_range_offset := 400.0
@export var ultimate_magnet_base_speed := 800.0
@export var ultimate_magnet_speed_multiplier := 12.0
@export var regular_magnet_speed_multiplier := 7.0

@export_group("Feedback")
@export var hit_flash_color := Color(1.0, 0.15, 0.1, 0.55)
@export var burst_flash_color := Color(0.2, 0.95, 1.0, 0.45)
@export var snap_flash_color := Color(0.45, 0.78, 1.0, 0.34)
@export var fever_color := Color(1.0, 0.9, 0.25)
