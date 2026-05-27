extends Resource
class_name RunBuffData

# Identity
@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var weight := 1.0
@export var max_stacks := 1

# Immediate effects — applied once when buff is acquired
@export var immediate_heal := 0
@export var immediate_shield := 0
@export var immediate_max_hp := 0

# Persistent stat modifiers — accumulated while buff is active
# mult_ fields are multipliers (stacked multiplicatively)
# add_ fields are additives (stacked additively)
@export var mult_speed := 1.0
@export var add_magnet_range := 0.0
@export var mult_shard_value := 1.0
@export var mult_graze_gain := 1.0
@export var mult_coin_value := 1.0
@export var mult_slow_penalty := 1.0
@export var add_fever_duration := 0.0
@export var mult_score := 1.0

# Style buffs
@export var mult_overdrive_score := 1.0
@export var mult_overdrive_damage_interval := 1.0
@export var mult_slow_graze_gain := 1.0
@export var add_fast_score_multiplier := 0.0
@export var fever_enter_combo_override := 0
@export var fever_min_duration_override := -1.0
@export var shard_collect_any_mode := false
@export var shard_any_mode_bonus_seconds := -1.0
@export var rusher_missile_damage_multiplier := 1.0
@export var rusher_missile_speed_multiplier := 1.0
