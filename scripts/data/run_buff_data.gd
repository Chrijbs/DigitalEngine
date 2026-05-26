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