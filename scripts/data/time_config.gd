class_name TimeConfig
extends Resource

@export_multiline var description := ""

@export_group("时间")
@export var start_time_seconds := 60.0
@export var slow_timer_rate := 2.0
@export var fast_timer_rate := 0.45
@export var max_time_seconds := 120.0
@export var time_throttle_acceleration := 2.8
@export var time_throttle_return_speed := 2.2
@export var fast_launch_acceleration := 2.4
@export var fast_launch_max_speed := 1.75
@export var brake_force := 5.6
@export var throttle_coast_drag := 2.4
@export var brake_forward_drift_speed := 400.0
@export var brake_forward_drift_decay := 600.0
