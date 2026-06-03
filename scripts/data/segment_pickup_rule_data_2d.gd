class_name SegmentPickupRuleData2D
extends Resource

@export var entity_id: StringName = &""
@export var enabled := true
@export var min_survival_time_seconds := -1.0
@export_range(0.05, 8.0, 0.05) var interval_multiplier := 1.0
@export_range(0.0, 8.0, 0.05) var amount_multiplier := 1.0
@export_multiline var notes := ""
