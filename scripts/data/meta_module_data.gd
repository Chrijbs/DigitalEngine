extends Resource
class_name MetaModuleData

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var cost := 0
@export var unlocked_by_default := false

# ── Module tree fields ──
@export var parent_id := ""
@export var level := 1
@export var prerequisite_id := ""
@export var branch := ""

@export_group("Stat Modifiers")
@export var start_time_bonus := 0.0
@export var max_time_bonus := 0.0
@export var time_shard_bonus_add := 0.0
@export var time_shard_magnet_add := 0.0
@export var max_energy_add := 0.0
@export var graze_gain_multiplier := 1.0
@export var fast_score_multiplier_add := 0.0
@export var slow_timer_rate_multiplier := 1.0
@export var collision_penalty_multiplier := 1.0
@export var coin_magnet_add := 0.0
@export var coin_value_multiplier := 1.0
@export var fever_min_duration_add := 0.0
@export var fever_coin_multiplier_add := 0.0
@export var fever_exit_combo_tolerance_add := 0
@export_range(0.0, 0.9, 0.01) var gravity_resistance := 0.0
@export var gravity_slingshot_multiplier := 1.0

func get_summary() -> String:
	var branch_text := branch if not branch.is_empty() else "通用"
	return "%s [%s]" % [display_name, branch_text]
