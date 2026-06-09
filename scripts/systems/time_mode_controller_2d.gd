class_name TimeModeController2D
extends Node

signal mode_changed(mode: int)
signal snap_activated(duration: float)
signal burst_requested(force: bool)
signal cooldowns_changed(snap_remaining: float, snap_total: float, burst_remaining: float, burst_total: float)
signal fast_overdrive_forced_recovery

enum SpeedMode { SLOW, NORMAL, FAST }

var config: Resource
var run_modifiers := {}
var time_throttle := 0.0
var throttle_velocity := 0.0
var fast_overdrive_time := 0.0
var fast_overdrive_exposure_time := 0.0
var slow_overload_time := 0.0
var speed_mode: SpeedMode = SpeedMode.NORMAL
var snap_cooldown_remaining := 0.0
var burst_cooldown_remaining := 0.0
var snap_timer := 0.0


func configure(p_config: Resource) -> void:
	config = _resource_property(p_config, &"time_mode_config", p_config) as Resource


func apply_run_modifiers(modifiers: Dictionary) -> void:
	run_modifiers = modifiers if modifiers is Dictionary else {}


func reset() -> void:
	time_throttle = 0.0
	throttle_velocity = 0.0
	fast_overdrive_time = 0.0
	fast_overdrive_exposure_time = 0.0
	slow_overload_time = 0.0
	speed_mode = SpeedMode.NORMAL
	snap_cooldown_remaining = 0.0
	burst_cooldown_remaining = 0.0
	snap_timer = 0.0
	_emit_cooldowns()


func reset_throttle_after_rewind() -> void:
	time_throttle = 0.0
	throttle_velocity = 0.0
	fast_overdrive_time = 0.0
	fast_overdrive_exposure_time = 0.0
	slow_overload_time = 0.0
	speed_mode = SpeedMode.NORMAL
	mode_changed.emit(speed_mode)


func update(delta: float, fast_pressed: bool, slow_pressed: bool, fever_active: bool) -> void:
	if config == null:
		return
	if snap_timer > 0.0:
		snap_timer = maxf(0.0, snap_timer - delta)
	snap_cooldown_remaining = maxf(0.0, snap_cooldown_remaining - delta)
	burst_cooldown_remaining = maxf(0.0, burst_cooldown_remaining - delta)
	if fever_active:
		time_throttle = 1.0
		throttle_velocity = config.fast_launch_max_speed * _modifier_float("fast_launch_max_speed_multiplier", 1.0)
		fast_overdrive_time = 0.0
		fast_overdrive_exposure_time = 0.0
		slow_overload_time = 0.0
	else:
		_update_throttle(delta, fast_pressed, slow_pressed)
	var new_mode: SpeedMode = get_speed_mode()
	if new_mode != speed_mode:
		speed_mode = new_mode
		mode_changed.emit(speed_mode)
	_emit_cooldowns()


func try_snap(current_energy: float, max_energy: float) -> bool:
	var cost: float = max_energy * _config_float(&"time_snap_energy_cost_ratio", 0.5)
	if not can_snap(current_energy, cost):
		return false
	mark_snap_used()
	return true


func can_snap(current_energy: float, energy_cost: float) -> bool:
	if config == null or snap_cooldown_remaining > 0.0:
		return false
	return current_energy >= maxf(0.0, energy_cost)


func mark_snap_used() -> void:
	if config == null:
		return
	snap_cooldown_remaining = _config_float(&"time_snap_cooldown", 8.0)
	snap_timer = _config_float(&"time_snap_duration", 1.0)
	snap_activated.emit(snap_timer)
	_emit_cooldowns()


func request_burst(force := false) -> void:
	if config == null:
		return
	if not force and burst_cooldown_remaining > 0.0:
		return
	burst_requested.emit(force)


func mark_burst_used(force := false) -> void:
	if config != null and not force:
		burst_cooldown_remaining = config.time_burst_cooldown
	_emit_cooldowns()


func get_world_scale() -> float:
	if config == null:
		return 1.0
	if snap_timer > 0.0 and not _config_bool(&"time_snap_preserve_world_scale", true):
		return _config_float(&"time_snap_engine_scale", 1.0)
	return _get_throttle_world_scale()


func _get_throttle_world_scale() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, config.fast_world_scale, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, config.slow_world_scale, -time_throttle)
	return 1.0


func get_timer_rate() -> float:
	if config == null:
		return 1.0
	if time_throttle > 0.0:
		var rate := lerpf(1.0, config.fast_timer_rate, time_throttle)
		var grace := _fast_overdrive_grace()
		if fast_overdrive_time > grace:
			var pressure := clampf((fast_overdrive_time - grace) / maxf(0.01, _fast_overdrive_ramp_seconds()), 0.0, 1.0)
			return lerpf(1.0, config.fast_overdrive_timer_rate, pressure)
		return rate
	if time_throttle < 0.0:
		if slow_overload_time > config.slow_overload_grace:
			var pressure := clampf((slow_overload_time - config.slow_overload_grace) / maxf(0.01, config.slow_overload_ramp_seconds), 0.0, 1.0)
			return lerpf(1.0, config.slow_timer_rate, pressure)
		return 1.0
	return 1.0


func get_speed_mode() -> SpeedMode:
	if time_throttle > 0.25:
		return SpeedMode.FAST
	if time_throttle < -0.25:
		return SpeedMode.SLOW
	return SpeedMode.NORMAL


func _update_throttle(delta: float, fast_pressed: bool, slow_pressed: bool) -> void:
	var active_fast := fast_pressed and not slow_pressed
	var active_slow := slow_pressed and not fast_pressed
	if active_fast:
		var max_speed: float = config.fast_launch_max_speed * _modifier_float("fast_launch_max_speed_multiplier", 1.0)
		var acceleration: float = config.fast_launch_acceleration * _modifier_float("fast_launch_acceleration_multiplier", 1.0)
		throttle_velocity = minf(throttle_velocity + acceleration * delta, max_speed)
		time_throttle = minf(1.0, time_throttle + throttle_velocity * delta)
	elif active_slow:
		throttle_velocity = minf(throttle_velocity, 0.0)
		time_throttle = move_toward(time_throttle, -1.0, config.brake_force * delta)
	else:
		throttle_velocity = move_toward(throttle_velocity, 0.0, config.throttle_coast_drag * delta)
		time_throttle = move_toward(time_throttle, 0.0, config.time_throttle_return_speed * delta)
	time_throttle = clampf(time_throttle, -1.0, 1.0)
	_update_fast_overdrive(delta, active_fast)
	_update_slow_overload(delta, active_slow)


func _update_fast_overdrive(delta: float, _fast_pressed: bool) -> void:
	var charge_threshold := clampf(
		_config_float(&"fast_overdrive_charge_threshold", config.fast_overdrive_threshold),
		0.0,
		0.99
	)
	var fast_depth := maxf(0.0, time_throttle)
	if fast_depth > charge_threshold:
		var denom := maxf(0.01, 1.0 - charge_threshold)
		var ramp_seconds: float = maxf(0.01, _fast_overdrive_ramp_seconds())
		fast_overdrive_time = minf(
			fast_overdrive_time + delta * ((fast_depth - charge_threshold) / denom),
			_fast_overdrive_grace() + ramp_seconds
		)
	else:
		fast_overdrive_time = maxf(0.0, fast_overdrive_time - delta * config.fast_overdrive_recovery_speed)
	_update_fast_overdrive_exposure(delta)


func _update_fast_overdrive_exposure(delta: float) -> void:
	if _fast_overdrive_pressure() > 0.0:
		fast_overdrive_exposure_time += delta
	else:
		fast_overdrive_exposure_time = maxf(0.0, fast_overdrive_exposure_time - delta * config.fast_overdrive_recovery_speed)
	var force_seconds := _config_float(&"fast_overdrive_force_recovery_seconds", 0.0)
	if force_seconds > 0.0 and fast_overdrive_exposure_time >= force_seconds:
		_force_fast_overdrive_recovery()


func _fast_overdrive_pressure() -> float:
	return clampf(
		(fast_overdrive_time - _fast_overdrive_grace()) / maxf(0.01, _fast_overdrive_ramp_seconds()),
		0.0,
		1.0
	)


func _force_fast_overdrive_recovery() -> void:
	time_throttle = 0.0
	throttle_velocity = 0.0
	fast_overdrive_time = 0.0
	fast_overdrive_exposure_time = 0.0
	fast_overdrive_forced_recovery.emit()


func _update_slow_overload(delta: float, slow_pressed: bool) -> void:
	var slow_depth := -time_throttle
	if slow_pressed and slow_depth > config.slow_overload_threshold:
		var denom := maxf(0.01, 1.0 - config.slow_overload_threshold)
		var ramp_seconds: float = maxf(0.01, config.slow_overload_ramp_seconds)
		slow_overload_time = minf(slow_overload_time + delta * ((slow_depth - config.slow_overload_threshold) / denom), config.slow_overload_grace + ramp_seconds)
	elif not slow_pressed:
		slow_overload_time = 0.0
	else:
		slow_overload_time = maxf(0.0, slow_overload_time - delta * config.slow_overload_recovery_speed)


func _emit_cooldowns() -> void:
	if config != null:
		cooldowns_changed.emit(snap_cooldown_remaining, config.time_snap_cooldown, burst_cooldown_remaining, config.time_burst_cooldown)


func _fast_overdrive_grace() -> float:
	return config.fast_overdrive_grace * _modifier_float("fast_overdrive_grace_multiplier", 1.0)


func _fast_overdrive_ramp_seconds() -> float:
	return config.fast_overdrive_ramp_seconds * _modifier_float("fast_overdrive_ramp_multiplier", 1.0)


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _config_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(config, property, fallback))


func _config_bool(property: StringName, fallback: bool) -> bool:
	return bool(_resource_property(config, property, fallback))


func _modifier_float(key: String, fallback: float) -> float:
	return float(run_modifiers.get(key, fallback))
