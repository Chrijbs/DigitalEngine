class_name SpawnTelegraphMarker2D
extends Node2D

@onready var warning_icon: Sprite2D = $WarningIcon

var _duration := 2.0
var _blink_interval := 0.16
var _blink_low_alpha := 0.18
var _blink_high_alpha := 1.0
var _pulse_amount := 0.12
var _pulse_frequency := 5.0
var _base_scale := Vector2.ONE
var _base_modulate := Color.WHITE
var _elapsed := 0.0


func configure(config: Resource, _context := {}) -> void:
	_duration = _config_float(config, &"lead_time_seconds", _duration)
	_blink_interval = maxf(0.01, _config_float(config, &"blink_interval", _blink_interval))
	_blink_low_alpha = clampf(_config_float(config, &"blink_low_alpha", _blink_low_alpha), 0.0, 1.0)
	_blink_high_alpha = clampf(_config_float(config, &"blink_high_alpha", _blink_high_alpha), 0.0, 1.0)
	_pulse_amount = maxf(0.0, _config_float(config, &"pulse_amount", _pulse_amount))
	_pulse_frequency = maxf(0.0, _config_float(config, &"pulse_frequency", _pulse_frequency))
	_base_scale = _config_vector2(config, &"marker_scale", _base_scale)
	_base_modulate = _config_color(config, &"marker_modulate", _base_modulate)
	z_index = int(_config_float(config, &"z_index", float(z_index)))
	scale = _base_scale
	modulate = _base_modulate
	_elapsed = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= _duration:
		queue_free()
		return
	var blink_on := int(floor(_elapsed / _blink_interval)) % 2 == 0
	var alpha := _blink_high_alpha if blink_on else _blink_low_alpha
	var pulse := 1.0 + sin(_elapsed * TAU * _pulse_frequency) * _pulse_amount
	scale = _base_scale * pulse
	modulate = Color(_base_modulate.r, _base_modulate.g, _base_modulate.b, _base_modulate.a * alpha)


func _config_float(config: Resource, property: StringName, fallback: float) -> float:
	if config == null:
		return fallback
	var value = config.get(property)
	return fallback if value == null else float(value)


func _config_vector2(config: Resource, property: StringName, fallback: Vector2) -> Vector2:
	if config == null:
		return fallback
	var value = config.get(property)
	return value if value is Vector2 else fallback


func _config_color(config: Resource, property: StringName, fallback: Color) -> Color:
	if config == null:
		return fallback
	var value = config.get(property)
	return value if value is Color else fallback
