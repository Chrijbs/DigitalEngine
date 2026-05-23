extends RefCounted
class_name RunModifiers

var max_lives := 3
var start_time_bonus := 0.0
var max_time_bonus := 0.0
var max_energy_bonus := 0.0
var move_speed_multiplier := 1.0
var acceleration_multiplier := 1.0
var drag_multiplier := 1.0
var slow_speed_scale_bonus := 0.0
var fast_speed_scale_bonus := 0.0
var collision_size_multiplier := 1.0
var visual_size_multiplier := 1.0
var tint := Color.WHITE

var time_shard_bonus_add := 0.0
var time_shard_magnet_add := 0.0
var graze_gain_multiplier := 1.0
var fast_score_multiplier_add := 0.0
var slow_timer_rate_multiplier := 1.0
var collision_penalty_multiplier := 1.0
var base_score_multiplier := 1.0
var coin_magnet_add := 0.0
var coin_value_multiplier := 1.0
var fever_min_duration_add := 0.0
var fever_coin_multiplier_add := 0.0
var fever_exit_combo_tolerance_add := 0
var gravity_resistance := 0.0
var gravity_slingshot_multiplier := 1.0

func apply_player_variant(variant: Resource) -> void:
	if variant == null:
		return
	max_lives = int(variant.get("max_lives"))
	start_time_bonus += float(variant.get("start_time_bonus"))
	max_time_bonus += float(variant.get("max_time_bonus"))
	max_energy_bonus += float(variant.get("max_energy_bonus"))
	move_speed_multiplier *= float(variant.get("move_speed_multiplier"))
	acceleration_multiplier *= float(variant.get("acceleration_multiplier"))
	drag_multiplier *= float(variant.get("drag_multiplier"))
	slow_speed_scale_bonus += float(variant.get("slow_speed_scale_bonus"))
	fast_speed_scale_bonus += float(variant.get("fast_speed_scale_bonus"))
	collision_size_multiplier *= float(variant.get("collision_size_multiplier"))
	visual_size_multiplier *= float(variant.get("visual_size_multiplier"))
	tint = variant.get("tint") as Color

func apply_module(module: Resource) -> void:
	if module == null:
		return
	start_time_bonus += float(module.get("start_time_bonus"))
	max_time_bonus += float(module.get("max_time_bonus"))
	time_shard_bonus_add += float(module.get("time_shard_bonus_add"))
	time_shard_magnet_add += float(module.get("time_shard_magnet_add"))
	max_energy_bonus += float(module.get("max_energy_add"))
	graze_gain_multiplier *= float(module.get("graze_gain_multiplier"))
	fast_score_multiplier_add += float(module.get("fast_score_multiplier_add"))
	slow_timer_rate_multiplier *= float(module.get("slow_timer_rate_multiplier"))
	collision_penalty_multiplier *= float(module.get("collision_penalty_multiplier"))
	coin_magnet_add += float(module.get("coin_magnet_add"))
	coin_value_multiplier *= float(module.get("coin_value_multiplier"))
	fever_min_duration_add += float(module.get("fever_min_duration_add"))
	fever_coin_multiplier_add += float(module.get("fever_coin_multiplier_add"))
	fever_exit_combo_tolerance_add += int(module.get("fever_exit_combo_tolerance_add"))
	gravity_resistance += float(module.get("gravity_resistance"))
	gravity_slingshot_multiplier *= float(module.get("gravity_slingshot_multiplier"))

func apply_skill(skill: Resource) -> void:
	if skill == null:
		return
	start_time_bonus += float(skill.get("start_time_bonus"))
	max_time_bonus += float(skill.get("max_time_bonus"))
	time_shard_bonus_add += float(skill.get("time_shard_bonus_add"))
	time_shard_magnet_add += float(skill.get("time_shard_magnet_add"))
	max_energy_bonus += float(skill.get("max_energy_add"))
	graze_gain_multiplier *= float(skill.get("graze_gain_multiplier"))
	fast_score_multiplier_add += float(skill.get("fast_score_multiplier_add"))
	base_score_multiplier *= float(skill.get("base_score_multiplier"))
	collision_penalty_multiplier *= float(skill.get("collision_penalty_multiplier"))
	coin_magnet_add += float(skill.get("coin_magnet_add"))
	coin_value_multiplier *= float(skill.get("coin_value_multiplier"))
	fever_min_duration_add += float(skill.get("fever_min_duration_add"))
	fever_coin_multiplier_add += float(skill.get("fever_coin_multiplier_add"))
	fever_exit_combo_tolerance_add += int(skill.get("fever_exit_combo_tolerance_add"))
	gravity_resistance += float(skill.get("gravity_resistance"))
	gravity_slingshot_multiplier *= float(skill.get("gravity_slingshot_multiplier"))
