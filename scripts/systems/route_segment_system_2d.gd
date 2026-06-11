class_name RouteSegmentSystem2D
extends Node

signal segment_changed(segment: Resource, state: Dictionary)

var config: Resource
var route_map_config: Resource
var run_state: Node
var current_segment: Resource
var current_segment_index := -1
var current_distance_meters := 0.0


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	route_map_config = refs.get("route_map_config") as Resource
	if route_map_config == null:
		route_map_config = _resource_property(config, &"route_map_config", null) as Resource
	run_state = refs.get("run_state")
	if run_state != null and run_state.has_signal("distance_changed"):
		var callback := Callable(self, "_on_distance_changed")
		if not run_state.is_connected("distance_changed", callback):
			run_state.connect("distance_changed", callback)
	_select_segment(_run_distance(), true)


func set_route_map_config(p_route_map_config: Resource) -> void:
	route_map_config = p_route_map_config
	_select_segment(_run_distance(), true)


func reset() -> void:
	current_segment = null
	current_segment_index = -1
	_select_segment(_run_distance(), true)


func get_current_segment() -> Resource:
	return current_segment


func get_current_segment_state() -> Dictionary:
	var id := _resource_id(current_segment)
	var start := _segment_float(current_segment, &"start_distance_meters", 0.0)
	var end := _segment_float(current_segment, &"end_distance_meters", 0.0)
	var open_ended := bool(_resource_property(current_segment, &"open_ended", false))
	var pickup_table := _resource_property(current_segment, &"pickup_table", null) as Resource
	var loot_table := _resource_property(current_segment, &"loot_table", null) as Resource
	var progress := 0.0
	if current_segment != null and current_segment.has_method("distance_progress"):
		progress = current_segment.distance_progress(current_distance_meters)
	return {
		"id": id,
		"display_name": String(_resource_property(current_segment, &"display_name", "")),
		"index": current_segment_index,
		"start_distance_meters": start,
		"end_distance_meters": end,
		"open_ended": open_ended,
		"distance_meters": current_distance_meters,
		"progress": progress,
		"pickup_table_id": _resource_id(pickup_table),
		"loot_table_id": _resource_id(loot_table),
		"meta_goal_ids": _string_name_array(_resource_property(current_segment, &"meta_goal_ids", [])),
		"route_map_id": _resource_id(route_map_config),
		"route_map_display_name": String(_resource_property(route_map_config, &"display_name", "")),
	}


func get_segments_reached(distance_meters: float) -> Array[Resource]:
	var result: Array[Resource] = []
	if route_map_config == null:
		return result
	var segments_value = route_map_config.get(&"segments")
	if not (segments_value is Array):
		return result
	var distance := maxf(0.0, distance_meters)
	for segment in segments_value:
		if segment == null:
			continue
		var start := _segment_float(segment, &"start_distance_meters", 0.0)
		if distance >= start:
			result.append(segment)
	return result


func _on_distance_changed(distance_meters: float) -> void:
	_select_segment(distance_meters, false)


func _select_segment(distance_meters: float, force_emit: bool) -> void:
	current_distance_meters = maxf(0.0, distance_meters)
	var next_segment := _segment_for_distance(current_distance_meters)
	if not force_emit and next_segment == current_segment:
		return
	current_segment = next_segment
	current_segment_index = _segment_index(current_segment)
	segment_changed.emit(current_segment, get_current_segment_state())


func _segment_for_distance(distance_meters: float) -> Resource:
	if route_map_config != null and route_map_config.has_method("segment_for_distance"):
		return route_map_config.segment_for_distance(distance_meters)
	return null


func _segment_index(segment: Resource) -> int:
	if route_map_config == null:
		return -1
	var segments_value = route_map_config.get(&"segments")
	if not (segments_value is Array):
		return -1
	for i in range(segments_value.size()):
		if segments_value[i] == segment:
			return i
	return -1


func _run_distance() -> float:
	if run_state != null and "distance_meters" in run_state:
		return float(run_state.distance_meters)
	return 0.0


func _segment_float(segment: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(segment, property, fallback))


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _string_name_array(value: Variant) -> Array[StringName]:
	var result: Array[StringName] = []
	if not (value is Array):
		return result
	for item in value:
		result.append(StringName(item))
	return result
