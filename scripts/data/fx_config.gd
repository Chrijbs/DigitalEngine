class_name FXConfig
extends Resource

@export_multiline var description := ""

@export_group("冲击波")
@export var shockwave_speed := 2400.0
@export var shockwave_max_radius := 1200.0

@export_group("过载视觉")
@export var overdrive_pressure_divisor := 2.0
@export var overdrive_shake_mult := 6.8

@export_group("Fever 视觉")
@export var fever_base_shake := 4.0

@export_group("衰减率")
@export var backlash_decay_rate := 4.0
@export var vignette_decay_rate := 5.0
@export var time_snap_decay_rate := 4.0