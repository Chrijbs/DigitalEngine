class_name SpawnRequestBuilder2D
extends RefCounted

var config: Resource
var run_config: Resource
var catalog: Resource
var rng := RandomNumberGenerator.new()


func configure(p_config: Resource, p_catalog: Resource = null) -> void:
	config = p_config
	run_config = _resource_property(config, &"run_balance_config", config) as Resource
	catalog = p_catalog
	rng.randomize()


func build_requests(wave: Resource, play_rect: Rect2, survival_time := 0.0) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if wave == null or config == null:
		return result
	for element in _wave_elements(wave, survival_time):
		var lane := _element_lane(element)
		var entity_id := _element_entity_id(element)
		var entity_data: Resource = catalog.find_entity(entity_id) if catalog != null and catalog.has_method("find_entity") else null
		var spawn_mode := "default"
		var y: float = _lane_y(lane, play_rect) + _element_y_offset(element)
		var x: float = play_rect.end.x + _element_x_offset(element)
		if entity_data != null:
			var mode_value = entity_data.get("spawn_mode")
			spawn_mode = String(mode_value) if mode_value != null else spawn_mode
			var data_x_offset := float(entity_data.get("spawn_x_offset")) if entity_data.get("spawn_x_offset") != null else 32.0
			var data_y_offset := float(entity_data.get("spawn_y_offset")) if entity_data.get("spawn_y_offset") != null else 0.0
			match spawn_mode:
				"meteor":
					x = play_rect.end.x + data_x_offset
					y = play_rect.position.y + data_y_offset
				"left":
					x = play_rect.position.x + data_x_offset
		result.append({
			"entity_id": entity_id,
			"position": Vector2(x, y),
			"delay": _element_delay(element),
			"lane": lane,
			"preview_y": _lane_y(lane, play_rect),
			"spawn_mode": StringName(spawn_mode),
		})
	return result


func get_wave_display_name(wave: Resource) -> String:
	var display = wave.get("display_name")
	if display != null and String(display) != "":
		return String(display)
	return ""


func _lane_y(lane: int, play_rect: Rect2) -> float:
	var lane_count := maxi(1, int(_resource_property(run_config, &"lane_count", 6)))
	var t := (float(clampi(lane, 0, lane_count - 1)) + 0.5) / float(lane_count)
	return lerpf(play_rect.position.y, play_rect.end.y, t)


func _wave_elements(wave: Resource, survival_time: float) -> Array:
	var result := []
	result.append_array(_resource_array(wave, &"elements"))
	var phase_switch_time := float(_resource_property(wave, &"phase_switch_time", 180.0))
	if survival_time < phase_switch_time:
		result.append_array(_resource_array(wave, &"early_elements"))
	else:
		result.append_array(_resource_array(wave, &"late_elements"))
	result.append_array(_resource_array(wave, &"coin_formation_elements"))
	result.append_array(_resource_array(wave, &"time_shard_formation_elements"))
	result.append_array(_resource_array(wave, &"boost_gate_formation_elements"))
	return result


func _element_entity_id(element: Resource) -> StringName:
	var entity_id = element.get("entity_id")
	if entity_id != null and String(entity_id) != "":
		return StringName(entity_id)
	return &"grunt"


func _element_lane(element: Resource) -> int:
	var lane = element.get("lane")
	return int(lane) if lane != null else 0


func _element_delay(element: Resource) -> float:
	var delay = element.get("delay")
	return float(delay) if delay != null else 0.0


func _element_x_offset(element: Resource) -> float:
	var offset = element.get("x_offset")
	return float(offset) if offset != null else 32.0


func _element_y_offset(element: Resource) -> float:
	var offset = element.get("y_offset")
	return float(offset) if offset != null else 0.0


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_array(resource: Resource, property: StringName) -> Array:
	var value = _resource_property(resource, property, [])
	return value if value is Array else []
