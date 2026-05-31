class_name RewardConfig2D
extends Resource

@export_group("Passive Score")
@export var base_score_per_second := 28.0
@export var fast_score_multiplier := 3.0
@export var slow_score_multiplier := 0.45

@export_group("Energy")
@export var max_energy := 60.0

@export_group("Fast Flow")
@export var fast_combo_time_refund_per_stack := 0.045
@export var combo_time_refund_cap := 0.55

@export_group("Graze Slow Motion")
@export var graze_slow_motion_bonus_seconds := 0.3
@export var graze_slow_motion_max_seconds := 1.2
@export_range(0.01, 1.0, 0.01) var graze_slow_motion_time_scale := 0.3

@export_group("Combo And Fever")
@export var combo_window_seconds := 1.0
@export var max_combo_stacks := 12
@export var combo_bonus_per_stack := 0.16
@export var fever_enter_combo_stacks := 12
@export var fever_exit_combo_stacks := 11
@export var fever_min_duration := 2.0
@export var fever_score_multiplier := 1.25

@export_group("Graze Rewards")
@export var graze_energy_slow := 8.0
@export var graze_energy_normal := 16.0
@export var graze_energy_fast := 24.0
@export var combo_drain_slow_mult := 1.9
@export var combo_drain_fast_mult := 0.65
@export var graze_score_slow := 300.0
@export var graze_score_normal := 190.0
@export var hazard_hit_penalty := 120.0

@export_group("Pickup Rewards")
@export var time_shard_bonus_seconds := 4.0
@export var time_shard_bonus_reduction_per_difficulty := 0.5
@export var time_shard_min_bonus_seconds := 0.5
@export var boost_gate_bonus_seconds := 0.5

@export_group("Boost Gate Rewards")
@export var boost_collect_catapult_duration := 0.7
@export var boost_collect_catapult_velocity := 950.0
@export var boost_collect_catapult_decay := 950.0

@export_group("Near Miss Rewards")
@export var near_miss_score := 90.0
