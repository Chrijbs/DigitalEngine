class_name RouteSegmentData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export var start_distance_meters := 0.0
@export var end_distance_meters := 0.0
@export var open_ended := false
@export var background_config: Resource
@export var wave_pool: Array[Resource] = []
@export var pickup_table: Resource
@export var loot_table: Resource
@export var meta_goal_ids: Array[StringName] = []
@export var tags: Array[StringName] = []
@export_multiline var notes := ""


func contains_distance(distance_meters: float) -> bool:
	var distance := maxf(0.0, distance_meters)
	if distance < maxf(0.0, start_distance_meters):
		return false
	if open_ended:
		return true
	return end_distance_meters > start_distance_meters and distance < end_distance_meters


func distance_progress(distance_meters: float) -> float:
	if open_ended:
		return 0.0
	var length := end_distance_meters - start_distance_meters
	if length <= 0.0:
		return 0.0
	return clampf((maxf(0.0, distance_meters) - start_distance_meters) / length, 0.0, 1.0)
