class_name DamageConfig
extends Resource

@export_multiline var description := ""

@export_group("受伤与无敌")
@export var invulnerable_duration := 0.9
@export var near_death_grace_duration := 3.0
@export var rescue_slowmo_duration := 0.6
@export var lives_decrement_per_hit := 1
@export var rescue_flash_duration := 0.45

@export_group("受击视觉反馈")
@export var hit_shake_amount := 0.75
@export var hit_hitstop_duration := 0.3
@export var hit_pulse_duration := 0.25
@export var hit_pulse_strength := 0.5