extends Resource
class_name MetaModuleData

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var cost := 0
@export var unlocked_by_default := false
@export var tags: PackedStringArray = []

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

func get_summary() -> String:
	var tag_text := ", ".join(tags)
	if tag_text.is_empty():
		tag_text = "通用"
	return "%s [%s]" % [display_name, tag_text]
