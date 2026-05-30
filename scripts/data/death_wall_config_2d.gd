class_name DeathWallConfig2D
extends Resource

@export_multiline var description := ""

@export_group("Movement")
@export var enabled := true
@export var slow_advance_speed := 72.0
@export var normal_advance_speed := 10.0
@export var fast_retreat_speed := 175.0
@export var start_offset := 110.0
@export var speed_multiplier := 1.0
@export var max_speed_multiplier := 1.75

@export_group("Contact")
@export var contact_grace := 0.85
@export var damage_per_second := 3.0

@export_group("Feedback")
@export_range(0.0, 1.0, 0.01) var contact_particle_chance := 0.35
@export var contact_particle_life := 0.42
@export var contact_particle_speed_min := 120.0
@export var contact_particle_speed_max := 260.0
@export var contact_particle_spread := Vector2(8.0, 42.0)
@export var pulse_duration := 0.12
@export var pulse_strength_min := 3.0
@export var pulse_strength_max := 10.0
