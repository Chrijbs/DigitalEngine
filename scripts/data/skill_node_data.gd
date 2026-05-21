extends Resource
class_name SkillNodeData

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var branch := ""
@export var cost := 0
@export var prerequisite_ids: PackedStringArray = []
@export var map_position := Vector2.ZERO

@export_group("Permanent Modifiers")
@export var start_time_bonus := 0.0
@export var max_time_bonus := 0.0
@export var time_shard_bonus_add := 0.0
@export var time_shard_magnet_add := 0.0
@export var max_energy_add := 0.0
@export var graze_gain_multiplier := 1.0
@export var fast_score_multiplier_add := 0.0
@export var base_score_multiplier := 1.0
@export var collision_penalty_multiplier := 1.0

func can_unlock(unlocked_ids: PackedStringArray) -> bool:
	for prerequisite_id in prerequisite_ids:
		if not unlocked_ids.has(prerequisite_id):
			return false
	return true
