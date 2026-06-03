class_name MetaFacilityData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var sort_order := 0
@export var max_level := 3
@export var base_cost := 500
@export var cost_growth := 1.75
@export var resource_costs: Array[Resource] = []
@export var unlock_pilot_level := 1
@export var effects := {}


func cost_for_next_level(current_level: int) -> int:
	current_level = clampi(current_level, 0, max_level)
	if current_level >= max_level:
		return 0
	return int(round(float(base_cost) * pow(cost_growth, float(current_level))))
