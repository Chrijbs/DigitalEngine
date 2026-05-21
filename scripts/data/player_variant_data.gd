extends Resource
class_name PlayerVariantData

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var cost := 0
@export var unlocked_by_default := false

@export_group("Run Stats")
@export var max_lives := 3
@export var start_time_bonus := 0.0
@export var max_time_bonus := 0.0
@export var max_energy_bonus := 0.0

@export_group("Movement")
@export var move_speed_multiplier := 1.0
@export var acceleration_multiplier := 1.0
@export var drag_multiplier := 1.0
@export var slow_speed_scale_bonus := 0.0
@export var fast_speed_scale_bonus := 0.0

@export_group("Collision And Visual")
@export var collision_size_multiplier := 1.0
@export var visual_size_multiplier := 1.0
@export var tint := Color.WHITE

func get_summary() -> String:
	return "%s  生命:%d  速度:%.0f%%" % [display_name, max_lives, move_speed_multiplier * 100.0]
