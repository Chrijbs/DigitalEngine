class_name SegmentPickupTableData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export var pickup_rules: Array[Resource] = []
@export var tags: Array[StringName] = []
@export_multiline var notes := ""


func rule_for_entity(entity_id: StringName) -> Resource:
	for rule in pickup_rules:
		if rule == null:
			continue
		var value = rule.get(&"entity_id")
		if StringName(value) == entity_id:
			return rule
	return null
