class_name RunDistanceSystem2D
extends Node

var config: Resource
var run_config: Resource
var run_state: Node


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	run_config = _resource_property(config, &"run_balance_config", config) as Resource
	run_state = refs.get("run_state")


func reset() -> void:
	pass


func update_distance(delta: float, timer_rate: float, world_scale: float, base_scroll_speed: float) -> void:
	if run_state == null or not run_state.has_method("advance_distance"):
		return
	if run_state.has_method("is_time_advancing") and not run_state.is_time_advancing():
		return
	if timer_rate <= 0.0:
		return
	var meters := delta * maxf(0.0, base_scroll_speed) * maxf(0.0, world_scale) / _distance_pixels_per_meter()
	run_state.advance_distance(meters)


func _distance_pixels_per_meter() -> float:
	return maxf(1.0, _resource_float(run_config, &"distance_pixels_per_meter", 100.0))


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(resource, property, fallback))
