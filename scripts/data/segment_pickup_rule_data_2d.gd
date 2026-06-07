class_name SegmentPickupRuleData2D
extends Resource

@export var entity_id: StringName = &""
@export var enabled := true
@export var min_survival_time_seconds := -1.0
@export_range(0.05, 8.0, 0.05) var interval_multiplier := 1.0
@export_range(0.0, 8.0, 0.05) var amount_multiplier := 1.0
@export_group("Generic Pickup Spawn")
@export var initial_timer_seconds := -1.0
@export var interval_seconds := Vector2.ZERO
@export var pattern_amount := 1
@export var pattern_spacing := Vector2(56.0, 0.0)
@export var spawn_x_offset := 72.0
@export var y_padding := 68.0
@export_multiline var notes := ""
