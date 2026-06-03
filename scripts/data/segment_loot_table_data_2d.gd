class_name SegmentLootTableData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export var entries: Array[Resource] = []
@export var tags: Array[StringName] = []
@export_multiline var notes := ""


func roll(distance_in_segment_meters: float, segment_progress: float, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in entries:
		if entry == null or not entry.has_method("roll"):
			continue
		var item: Variant = entry.roll(distance_in_segment_meters, segment_progress, rng)
		if item is Dictionary and not item.is_empty():
			result.append(item)
	return result
