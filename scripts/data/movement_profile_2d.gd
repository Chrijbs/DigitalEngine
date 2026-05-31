class_name MovementProfile2D
extends Resource

enum Kind { LINEAR, SINE, RUSH, MISSILE, RESERVED_REMOVED, GRAVITY_HOLE, METEOR, BACK_TRACKER, TRACK_PLAYER_Y, MIRROR_PLAYER_Y }

@export var kind: Kind = Kind.LINEAR
@export var speed_factor := 1.0
@export var time_locked := false
@export var sine_amplitude := 0.0
@export var sine_frequency := 0.0
@export var rush_delay := -1.0
@export var rush_speed_factor := 2.8
@export var track_speed := 0.0
@export var track_duration := -1.0
@export var track_activation_threshold := 0.0
@export var lock_duration := 0.0
@export var lifetime := -1.0
@export var gravity_strength := 520.0
@export var gravity_radius := 450.0
@export var gravity_slow_pull_multiplier := 2.8
@export var gravity_fast_pull_multiplier := 1.0
@export var gravity_slingshot_y_force := 1800.0
@export var gravity_slingshot_x_force := 320.0
@export var gravity_minimum_pull_ratio := 0.28
