class_name RunLootSystem2D
extends Node

signal loot_changed(summary: Dictionary)

var config: Resource
var run_state: Node
var route_segment: Node
var rng := RandomNumberGenerator.new()
var _items_by_id := {}
var _entry_states := {}
var _segment_rows := {}


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	run_state = refs.get("run_state")
	route_segment = refs.get("route_segment")
	rng.randomize()


func reset() -> void:
	_items_by_id.clear()
	_entry_states.clear()
	_segment_rows.clear()
	rng.randomize()
	loot_changed.emit(get_run_loot_summary())


func update_loot(distance_meters: float) -> void:
	var changed := false
	for segment in _reached_segments(distance_meters):
		if segment == null:
			continue
		changed = _update_segment_loot(segment, distance_meters) or changed
	if changed:
		loot_changed.emit(get_run_loot_summary())


func build_run_loot(distance_meters: float) -> Dictionary:
	reset()
	update_loot(distance_meters)
	return get_run_loot_summary()


func get_run_loot_summary() -> Dictionary:
	var item_rows: Array[Dictionary] = []
	for item in _items_by_id.values():
		item_rows.append(item)
	item_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a.get("id", "")) < String(b.get("id", ""))
	)
	var segment_rows: Array[Dictionary] = []
	for row in _segment_rows.values():
		segment_rows.append(row)
	segment_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a.get("id", "")) < String(b.get("id", ""))
	)
	return {
		"items": item_rows,
		"by_id": _items_by_id_amount(item_rows),
		"segments": segment_rows,
	}


func _update_segment_loot(segment: Resource, distance_meters: float) -> bool:
	var loot_table := _resource_property(segment, &"loot_table", null) as Resource
	if loot_table == null:
		return false
	_record_segment(segment, loot_table)
	var entries = _resource_property(loot_table, &"entries", [])
	if not (entries is Array):
		return false
	var changed := false
	var distance_in_segment := _distance_in_segment(segment, distance_meters)
	var progress := _segment_progress(segment, distance_meters)
	for i in range(entries.size()):
		var entry: Resource = entries[i]
		if entry == null:
			continue
		changed = _update_entry_loot(segment, i, entry, distance_in_segment, progress) or changed
	return changed


func _update_entry_loot(segment: Resource, entry_index: int, entry: Resource, distance_in_segment: float, progress: float) -> bool:
	var minimum_progress := clampf(float(_resource_property(entry, &"minimum_segment_progress", 0.0)), 0.0, 1.0)
	if progress < minimum_progress:
		return false
	var key := "%s:%d" % [String(_resource_id(segment)), entry_index]
	var state: Dictionary = _entry_states.get(key, {
		"rolled": false,
		"accepted": false,
		"last_step_count": 0,
	})
	if not bool(state.get("rolled", false)):
		state["rolled"] = true
		state["accepted"] = _roll_entry_accepted(entry)
		_entry_states[key] = state
		if bool(state["accepted"]):
			var base_amount := _entry_base_amount(entry)
			var step_count := _entry_step_count(entry, distance_in_segment)
			state["last_step_count"] = step_count
			_entry_states[key] = state
			return _grant_entry_amount(entry, base_amount + _entry_step_amount(entry) * step_count)
		return false
	if not bool(state.get("accepted", false)):
		return false
	var current_step_count := _entry_step_count(entry, distance_in_segment)
	var previous_step_count := int(state.get("last_step_count", 0))
	if current_step_count <= previous_step_count:
		return false
	var extra_amount := (current_step_count - previous_step_count) * _entry_step_amount(entry)
	state["last_step_count"] = current_step_count
	_entry_states[key] = state
	return _grant_entry_amount(entry, extra_amount)


func _roll_entry_accepted(entry: Resource) -> bool:
	var chance := clampf(float(_resource_property(entry, &"chance", 1.0)), 0.0, 1.0)
	return chance >= 1.0 or rng.randf() <= chance


func _entry_base_amount(entry: Resource) -> int:
	var min_amount := int(_resource_property(entry, &"min_amount", 1))
	var max_amount := int(_resource_property(entry, &"max_amount", min_amount))
	var low := maxi(0, mini(min_amount, max_amount))
	var high := maxi(0, maxi(min_amount, max_amount))
	return rng.randi_range(low, high)


func _entry_step_count(entry: Resource, distance_in_segment: float) -> int:
	var distance_step := float(_resource_property(entry, &"distance_step_meters", 0.0))
	if distance_step <= 0.0:
		return 0
	return int(floor(maxf(0.0, distance_in_segment) / distance_step))


func _entry_step_amount(entry: Resource) -> int:
	return maxi(0, int(_resource_property(entry, &"amount_per_step", 0)))


func _grant_entry_amount(entry: Resource, amount: int) -> bool:
	if amount <= 0:
		return false
	var item: Resource = _resource_property(entry, &"item", null) as Resource
	if item == null:
		return false
	var id := String(_resource_id(item))
	if id == "":
		return false
	if _items_by_id.has(id):
		_items_by_id[id]["amount"] = int(_items_by_id[id]["amount"]) + amount
	else:
		_items_by_id[id] = {
			"id": _resource_id(item),
			"display_name": String(_resource_property(item, &"display_name", "")),
			"kind": String(_resource_property(item, &"kind", "material")),
			"rarity": String(_resource_property(item, &"rarity", "common")),
			"amount": amount,
		}
	return true


func _record_segment(segment: Resource, loot_table: Resource) -> void:
	var id := String(_resource_id(segment))
	if id == "":
		return
	if _segment_rows.has(id):
		return
	_segment_rows[id] = {
		"id": _resource_id(segment),
		"display_name": String(_resource_property(segment, &"display_name", "")),
		"loot_table_id": _resource_id(loot_table),
	}


func _reached_segments(distance_meters: float) -> Array:
	if route_segment != null and route_segment.has_method("get_segments_reached"):
		return route_segment.get_segments_reached(distance_meters)
	return []


func _distance_in_segment(segment: Resource, distance_meters: float) -> float:
	var start := float(_resource_property(segment, &"start_distance_meters", 0.0))
	var end := float(_resource_property(segment, &"end_distance_meters", start))
	var open_ended := bool(_resource_property(segment, &"open_ended", false))
	var capped_distance := distance_meters if open_ended else minf(distance_meters, end)
	return maxf(0.0, capped_distance - start)


func _segment_progress(segment: Resource, distance_meters: float) -> float:
	if bool(_resource_property(segment, &"open_ended", false)):
		return 1.0 if distance_meters >= float(_resource_property(segment, &"start_distance_meters", 0.0)) else 0.0
	if segment != null and segment.has_method("distance_progress"):
		return segment.distance_progress(distance_meters)
	return 0.0


func _items_by_id_amount(items: Array[Dictionary]) -> Dictionary:
	var result := {}
	for item in items:
		var id := String(item.get("id", ""))
		if id == "":
			continue
		result[id] = int(item.get("amount", 0))
	return result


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


func _dictionary_value(dictionary: Dictionary, key: StringName, fallback: Variant = null) -> Variant:
	if dictionary.has(key):
		return dictionary[key]
	var string_key := String(key)
	if dictionary.has(string_key):
		return dictionary[string_key]
	return fallback
