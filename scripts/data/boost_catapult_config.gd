class_name BoostCatapultConfig
extends Resource

@export_multiline var description := ""

@export_group("擦弹触发弹射")
@export var graze_catapult_duration := 0.45
@export var graze_catapult_velocity := 750.0

@export_group("道具收集弹射")
@export var collect_catapult_duration := 0.7
@export var collect_catapult_velocity := 950.0

@export_group("收集视觉反馈")
@export var collect_slowmo_duration := 0.45
@export var collect_pulse_duration := 0.12
@export var collect_pulse_strength := 6.0