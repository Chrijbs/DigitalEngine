class_name TimeSnapBurstConfig
extends Resource

@export_multiline var description := ""

@export_group("时间定格")
@export var time_snap_duration := 0.5
@export var time_snap_cooldown := 8.0
@export var time_snap_energy_cost_ratio := 0.5
@export var time_snap_engine_scale := 0.05

@export_group("时间爆发")
@export var time_burst_cooldown := 20.0

@export_group("时间后坐力")
@export var time_backlash_duration := 5.0
@export var time_backlash_spawn_mult := 3.0