class_name RunLootSystem2D
extends Node

signal loot_changed(summary: Dictionary)

var config: Resource
var run_state: Node
var route_segment: Node
var rng := RandomNumberGenerator.new()
var _items_by_id := {}
var _segment_rows := {}


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	run_state = refs.get("run_state")
	route_segment = refs.get("route_segment")
	rng.randomize()


func reset() -> void:
	_items_by_id.clear()
	_segment_rows.clear()
	rng.randomize()
	loot_changed.emit(get_run_loot_summary())


func update_loot(_distance_meters: float) -> void:
	pass


func build_run_loot(_distance_meters: float) -> Dictionary:
	return get_run_loot_summary()


func collect_pickup(data: Resource) -> void:
	if data == null or String(_resource_property(data, &"kind", "")) != "cargo":
		return
	var pack := _resource_property(data, &"loot_pack", null) as Resource
	if pack == null:
		return
	var segment := _current_segment()
	if segment == null:
		return
	var loot_table := _resource_property(segment, &"loot_table", null) as Resource
	if loot_table == null:
		return
	var entry := _roll_entry_for_pack(loot_table, pack)
	if entry == null:
		return
	_record_segment(segment, loot_table)
	if _grant_entry_amount(entry, _entry_base_amount(entry)):
		loot_changed.emit(get_run_loot_summary())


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
		"loot_packs": _loot_pack_rows(item_rows),
		"segments": segment_rows,
	}


func _roll_entry_for_pack(loot_table: Resource, pack: Resource) -> Resource:
	var entries = _resource_property(loot_table, &"entries", [])
	if not (entries is Array):
		return null
	var candidates: Array[Resource] = []
	var total_weight := 0.0
	for entry in entries:
		if entry == null:
			continue
		var item := _resource_property(entry, &"item", null) as Resource
		if item == null or not _same_loot_pack(item, pack):
			continue
		var weight := clampf(float(_resource_property(entry, &"chance", 1.0)), 0.0, 1.0)
		if weight <= 0.0:
			continue
		candidates.append(entry)
		total_weight += weight
	if candidates.is_empty() or total_weight <= 0.0:
		return null
	var roll := rng.randf() * total_weight
	for entry in candidates:
		roll -= clampf(float(_resource_property(entry, &"chance", 1.0)), 0.0, 1.0)
		if roll <= 0.0:
			return entry
	return candidates.back()


func _entry_base_amount(entry: Resource) -> int:
	var min_amount := int(_resource_property(entry, &"min_amount", 1))
	var max_amount := int(_resource_property(entry, &"max_amount", min_amount))
	var low := maxi(0, mini(min_amount, max_amount))
	var high := maxi(0, maxi(min_amount, max_amount))
	return rng.randi_range(low, high)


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
			"sort_order": int(_resource_property(item, &"sort_order", 0)),
			"loot_pack": _loot_pack_row(item),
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


func _current_segment() -> Resource:
	if route_segment == null or not route_segment.has_method("get_current_segment"):
		return null
	return route_segment.get_current_segment()


func _same_loot_pack(item: Resource, pack: Resource) -> bool:
	return _resource_id(_resource_property(item, &"loot_pack", null) as Resource) == _resource_id(pack)


func _items_by_id_amount(items: Array[Dictionary]) -> Dictionary:
	var result := {}
	for item in items:
		var id := String(item.get("id", ""))
		if id == "":
			continue
		result[id] = int(item.get("amount", 0))
	return result


func _loot_pack_rows(items: Array[Dictionary]) -> Array[Dictionary]:
	var merged := {}
	var order: Array[String] = []
	for item in items:
		var amount := maxi(0, int(item.get("amount", 0)))
		if amount <= 0:
			continue
		var pack: Dictionary = item.get("loot_pack", {}) if item.get("loot_pack", {}) is Dictionary else {}
		var id := String(pack.get("id", ""))
		if id == "":
			continue
		if not merged.has(id):
			var row := pack.duplicate(true)
			row["amount"] = amount
			merged[id] = row
			order.append(id)
		else:
			var current: Dictionary = merged[id]
			current["amount"] = int(current.get("amount", 0)) + amount
			merged[id] = current
	var result: Array[Dictionary] = []
	for id in order:
		result.append(merged[id])
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var rank_a := int(a.get("rarity_rank", 0))
		var rank_b := int(b.get("rarity_rank", 0))
		if rank_a == rank_b:
			return int(a.get("sort_order", 0)) < int(b.get("sort_order", 0))
		return rank_a < rank_b
	)
	return result


func _loot_pack_row(item: Resource) -> Dictionary:
	var pack := _resource_property(item, &"loot_pack", null) as Resource
	if pack == null:
		return {
			"id": &"common_cargo",
			"display_name": "战利品",
			"rarity_rank": _rarity_rank(String(_resource_property(item, &"rarity", "common"))),
			"sort_order": 0,
		}
	return {
		"id": _resource_id(pack),
		"display_name": String(_resource_property(pack, &"display_name", "")),
		"rarity_rank": int(_resource_property(pack, &"rarity_rank", 0)),
		"sort_order": int(_resource_property(pack, &"sort_order", 0)),
	}


func _rarity_rank(rarity: String) -> int:
	match rarity:
		"uncommon":
			return 1
		"rare":
			return 2
		"epic":
			return 3
		_:
			return 0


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
