class_name PermanentUpgradeData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var unlock_conditions: Array[Resource] = []
@export var max_level := 5
@export var base_cost := 100
@export var cost_growth := 1.65
@export var resource_costs: Array[Resource] = []
@export var effect_key: StringName = &""
@export var value_per_level := 0.0
@export var value_suffix := ""


func cost_for_next_level(current_level: int) -> int:
	current_level = clampi(current_level, 0, max_level)
	if current_level >= max_level:
		return 0
	return int(round(float(base_cost) * pow(cost_growth, float(current_level))))


func value_at_level(level: int) -> float:
	return value_per_level * float(clampi(level, 0, max_level))
