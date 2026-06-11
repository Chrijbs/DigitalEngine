class_name RouteMapConfig2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var difficulty_label := ""
@export var reward_summary := ""
@export var feature_tags: Array[StringName] = []
@export var unlock_conditions: Array[Resource] = []
@export var default_segment_id: StringName = &""
@export var segments: Array[Resource] = []


func segment_for_distance(distance_meters: float) -> Resource:
	for segment in _sorted_segments():
		if segment != null and segment.has_method("contains_distance") and segment.contains_distance(distance_meters):
			return segment
	return _segment_by_id(default_segment_id)


func _segment_by_id(segment_id: StringName) -> Resource:
	if segment_id == &"":
		return null
	for segment in segments:
		if segment != null and _resource_id(segment) == segment_id:
			return segment
	return null


func _sorted_segments() -> Array:
	var result := segments.duplicate()
	result.sort_custom(func(a: Resource, b: Resource) -> bool:
		return _segment_start(a) < _segment_start(b)
	)
	return result


func _segment_start(segment: Resource) -> float:
	if segment == null:
		return INF
	var value = segment.get(&"start_distance_meters")
	return float(value) if value != null else INF


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
