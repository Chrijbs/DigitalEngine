class_name ResourceCostData2D
extends Resource

@export var item: Resource
@export var amount := 1
@export var min_current_level := 0
@export var max_current_level := -1


func item_id() -> StringName:
	if item == null:
		return &""
	var value = item.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func display_name() -> String:
	if item == null:
		return ""
	var value = item.get(&"display_name")
	return String(value) if value != null else String(item_id())


func applies_to_level(current_level: int) -> bool:
	if current_level < min_current_level:
		return false
	return max_current_level < 0 or current_level <= max_current_level
