class_name SpawnTelegraphConfig2D
extends Resource

@export var enabled := true
@export var spawn_modes: Array[StringName] = [&"left"]
@export var marker_scene: PackedScene
@export var lead_time_seconds := 2.0
@export var marker_x_offset := 48.0
@export var marker_y_offset := 0.0
@export var vertical_padding := 48.0
@export var marker_scale := Vector2.ONE
@export var marker_modulate := Color.WHITE
@export var z_index := 120
@export var blink_interval := 0.16
@export_range(0.0, 1.0, 0.01) var blink_low_alpha := 0.18
@export_range(0.0, 1.0, 0.01) var blink_high_alpha := 1.0
@export var pulse_amount := 0.12
@export var pulse_frequency := 5.0


func should_warn_for_spawn_mode(spawn_mode: StringName) -> bool:
	if spawn_modes.is_empty():
		return false
	return spawn_modes.has(spawn_mode)
