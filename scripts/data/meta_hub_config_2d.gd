class_name MetaHubConfig2D
extends Resource

@export_group("Pilot Level")
@export var pilot_level_xp_requirements: Array[int] = [0, 600, 1600, 3200, 5600, 9000]
@export var run_xp_minimum := 10
@export var run_xp_score_divisor := 12000.0
@export var run_xp_coin_multiplier := 0.25
@export var run_xp_survival_multiplier := 0.35

@export_group("Mastery")
@export var ship_mastery_score_divisor := 18000.0
@export var ship_mastery_survival_multiplier := 0.25
@export var skill_tree_mastery_score_divisor := 22000.0
@export var skill_tree_mastery_upgrade_multiplier := 8.0

@export_group("Facilities")
@export var facilities: Array[Resource] = []

@export_group("Goals")
@export var meta_goals: Array[Resource] = []


func pilot_level_for_xp(xp: int) -> int:
	var level := 1
	for i in range(pilot_level_xp_requirements.size()):
		if xp >= pilot_level_xp_requirements[i]:
			level = i + 1
	return level


func pilot_level_state(xp: int) -> Dictionary:
	var level := pilot_level_for_xp(xp)
	var current_xp := 0
	var next_xp := xp
	var level_index := level - 1
	if level_index >= 0 and level_index < pilot_level_xp_requirements.size():
		current_xp = pilot_level_xp_requirements[level_index]
	if level < pilot_level_xp_requirements.size():
		next_xp = pilot_level_xp_requirements[level]
	return {
		"level": level,
		"xp": xp,
		"current_level_xp": current_xp,
		"next_level_xp": next_xp,
		"progress": 1.0 if next_xp <= current_xp else clampf(float(xp - current_xp) / float(next_xp - current_xp), 0.0, 1.0),
	}
