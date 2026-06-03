class_name SegmentLootEntryData2D
extends Resource

@export var item: Resource
@export_range(0.0, 1.0, 0.01) var chance := 1.0
@export var min_amount := 1
@export var max_amount := 1
@export_range(0.0, 1.0, 0.01) var minimum_segment_progress := 0.0
@export var distance_step_meters := 0.0
@export var amount_per_step := 0
@export_multiline var notes := ""


func roll(distance_in_segment_meters: float, segment_progress: float, rng: RandomNumberGenerator) -> Dictionary:
	if item == null:
		return {}
	if segment_progress < minimum_segment_progress:
		return {}
	var roll_chance := clampf(chance, 0.0, 1.0)
	if roll_chance <= 0.0:
		return {}
	if roll_chance < 1.0 and rng.randf() > roll_chance:
		return {}
	var low := mini(min_amount, max_amount)
	var high := maxi(min_amount, max_amount)
	var amount := rng.randi_range(maxi(0, low), maxi(0, high))
	if distance_step_meters > 0.0 and amount_per_step > 0:
		amount += int(floor(maxf(0.0, distance_in_segment_meters) / distance_step_meters)) * amount_per_step
	if amount <= 0:
		return {}
	return {
		"id": _resource_id(item),
		"display_name": String(_resource_property(item, &"display_name", "")),
		"kind": String(_resource_property(item, &"kind", "material")),
		"rarity": String(_resource_property(item, &"rarity", "common")),
		"amount": amount,
	}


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
