class_name GrazeEnergyConfig
extends Resource

@export_multiline var description := ""

@export_group("擦弹能量")
@export var energy_gain_slow := 8.0
@export var energy_gain_normal := 16.0
@export var energy_gain_fast := 24.0
@export var max_energy := 60.0

@export_group("连击消耗")
@export var combo_drain_slow_mult := 1.9
@export var combo_drain_fast_mult := 0.65

@export_group("Boss 擦弹")
@export var graze_boss_damage := 0.25