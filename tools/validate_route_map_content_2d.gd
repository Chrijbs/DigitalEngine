extends SceneTree

const CATALOG_PATH := "res://data/content/content_catalog_2d.tres"
const EXPECTED_ROUTE_IDS := [&"outer_line", &"scrap_belt", &"deep_signal"]
const EXPECTED_ENEMY_IDS := [&"lane_guard", &"needle_interceptor", &"signal_sweeper"]
const EXPECTED_WAVE_IDS := [
	&"outer_threading_lane",
	&"scrap_lane_cage",
	&"scrap_cargo_risk",
	&"deep_signal_sweeper",
	&"deep_interceptor_gate",
	&"deep_resource_thread",
]
const EXPECTED_SEGMENT_STARTS := [0.0, 800.0, 1800.0]
const EXPECTED_SEGMENT_ENDS := [800.0, 1800.0, 0.0]
const EXPECTED_LOOT := {
	&"outer_line": [
		[&"scrap"],
		[&"scrap", &"alloy"],
		[&"alloy", &"data_core"],
	],
	&"scrap_belt": [
		[&"scrap", &"alloy"],
		[&"alloy", &"data_core"],
		[&"alloy", &"data_core", &"blueprint_fragment"],
	],
	&"deep_signal": [
		[&"alloy", &"data_core"],
		[&"data_core", &"blueprint_fragment"],
		[&"data_core", &"blueprint_fragment", &"biome_sample"],
	],
}
const ADVANCED_MATERIAL_IDS := [&"blueprint_fragment", &"biome_sample"]

var _failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var catalog := load(CATALOG_PATH) as Resource
	_assert(catalog != null, "content catalog should load")
	if _failed:
		return
	_validate_catalog_entries(catalog)
	_validate_route_maps(catalog)
	_validate_permanent_upgrade_costs(catalog)
	if _failed:
		return
	print("Route map content validation passed.")
	quit(0)


func _validate_catalog_entries(catalog: Resource) -> void:
	var enemies := _resource_array(catalog, &"enemies")
	for enemy_id in EXPECTED_ENEMY_IDS:
		var enemy := _find_resource_by_id(enemies, enemy_id)
		_assert(enemy != null, "enemy '%s' should be registered in content catalog" % String(enemy_id))
		if enemy != null:
			_assert(String(enemy.get(&"visual_shape")) != "auto", "enemy '%s' should use an explicit visual shape" % String(enemy_id))
			_assert(enemy.get(&"scene") != null, "enemy '%s' should assign a reusable actor scene" % String(enemy_id))
	var waves := _resource_array(catalog, &"waves")
	for wave_id in EXPECTED_WAVE_IDS:
		_assert(_find_resource_by_id(waves, wave_id) != null, "wave '%s' should be registered in content catalog" % String(wave_id))


func _validate_route_maps(catalog: Resource) -> void:
	var route_maps := _resource_array(catalog, &"route_maps")
	_assert(route_maps.size() == EXPECTED_ROUTE_IDS.size(), "catalog should expose exactly three route maps")
	var referenced_wave_ids: Array[StringName] = []
	for route_id in EXPECTED_ROUTE_IDS:
		var route_map := _find_resource_by_id(route_maps, route_id)
		_assert(route_map != null, "route map '%s' should be registered in content catalog" % String(route_id))
		if route_map == null:
			continue
		_validate_route_map(route_map, referenced_wave_ids)
	for wave_id in EXPECTED_WAVE_IDS:
		_assert(referenced_wave_ids.has(wave_id), "wave '%s' should be referenced by at least one route segment" % String(wave_id))


func _validate_route_map(route_map: Resource, referenced_wave_ids: Array[StringName]) -> void:
	var route_id := _resource_id(route_map)
	var segments := _resource_array(route_map, &"segments")
	_assert(segments.size() == 3, "route map '%s' should expose three distance segments" % String(route_id))
	for i in range(mini(3, segments.size())):
		var segment := segments[i] as Resource
		_assert(segment != null, "route map '%s' segment %d should load" % [String(route_id), i])
		if segment == null:
			continue
		var start := _resource_float(segment, &"start_distance_meters", 0.0)
		var end := _resource_float(segment, &"end_distance_meters", 0.0)
		_assert(is_equal_approx(start, EXPECTED_SEGMENT_STARTS[i]), "route map '%s' segment %d should start at %.0fm" % [String(route_id), i, EXPECTED_SEGMENT_STARTS[i]])
		_assert(is_equal_approx(end, EXPECTED_SEGMENT_ENDS[i]), "route map '%s' segment %d should end at %.0fm" % [String(route_id), i, EXPECTED_SEGMENT_ENDS[i]])
		_assert(segment.get(&"background_config") != null, "route map '%s' segment %d should assign a background config" % [String(route_id), i])
		var wave_pool := _resource_array(segment, &"wave_pool")
		_assert(not wave_pool.is_empty(), "route map '%s' segment %d should assign a wave pool" % [String(route_id), i])
		for wave in wave_pool:
			var wave_id := _resource_id(wave as Resource)
			if wave_id != &"" and not referenced_wave_ids.has(wave_id):
				referenced_wave_ids.append(wave_id)
		_assert(segment.get(&"pickup_table") != null, "route map '%s' segment %d should assign a pickup table" % [String(route_id), i])
		var loot_table := segment.get(&"loot_table") as Resource
		_assert(loot_table != null, "route map '%s' segment %d should assign a loot table" % [String(route_id), i])
		if loot_table != null:
			_validate_segment_loot(route_id, i, loot_table)


func _validate_segment_loot(route_id: StringName, segment_index: int, loot_table: Resource) -> void:
	var expected_items: Array = EXPECTED_LOOT.get(route_id, [])[segment_index]
	var actual_items := _loot_item_ids(loot_table)
	for item_id in expected_items:
		_assert(actual_items.has(item_id), "route '%s' segment %d loot should include '%s'" % [String(route_id), segment_index, String(item_id)])
	for item_id in actual_items:
		_assert(expected_items.has(item_id), "route '%s' segment %d loot should not include unexpected '%s'" % [String(route_id), segment_index, String(item_id)])


func _validate_permanent_upgrade_costs(catalog: Resource) -> void:
	for upgrade in _resource_array(catalog, &"permanent_upgrades"):
		var resource := upgrade as Resource
		_assert(resource != null, "permanent upgrade entry should load")
		if resource == null:
			continue
		var costs := _resource_array(resource, &"resource_costs")
		_assert(not costs.is_empty(), "permanent upgrade '%s' should have resource costs" % String(_resource_id(resource)))
		for cost in costs:
			var cost_resource := cost as Resource
			if cost_resource == null:
				continue
			var item := cost_resource.get(&"item") as Resource
			var item_id := _resource_id(item)
			if ADVANCED_MATERIAL_IDS.has(item_id):
				_assert(
					int(cost_resource.get(&"min_current_level") if cost_resource.get(&"min_current_level") != null else 0) >= 4,
					"advanced material '%s' should only gate deep permanent upgrades" % String(item_id)
				)


func _loot_item_ids(loot_table: Resource) -> Array[StringName]:
	var result: Array[StringName] = []
	for entry in _resource_array(loot_table, &"entries"):
		var resource := entry as Resource
		if resource == null:
			continue
		var item := resource.get(&"item") as Resource
		var id := _resource_id(item)
		if id != &"" and not result.has(id):
			result.append(id)
	return result


func _find_resource_by_id(resources: Array, id: StringName) -> Resource:
	for resource in resources:
		var candidate := resource as Resource
		if candidate != null and _resource_id(candidate) == id:
			return candidate
	return null


func _resource_array(resource: Resource, property: StringName) -> Array:
	if resource == null:
		return []
	var value = resource.get(property)
	return value if value is Array else []


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return float(value) if value != null else fallback


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error(message)
	quit(1)
