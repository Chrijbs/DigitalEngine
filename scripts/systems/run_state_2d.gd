class_name RunState2D
extends Node

signal phase_changed(phase: int)
signal time_changed(time_left: float, max_time: float)
signal distance_changed(distance_meters: float)
signal run_finished(reason: StringName)

enum Phase { PREPARATION, TUTORIAL, PLAYING, PAUSED, BOSS, GAME_OVER }

var phase := Phase.PREPARATION:
	set(value):
		if phase == value:
			return
		phase = value
		phase_changed.emit(phase)
var survival_time := 0.0
var distance_meters := 0.0:
	set(value):
		distance_meters = maxf(0.0, value)
		distance_changed.emit(distance_meters)
var start_time := 60.0
var time_left := 60.0:
	set(value):
		time_left = value
		time_changed.emit(time_left, max_time)
var max_time := 120.0:
	set(value):
		max_time = maxf(1.0, value)
		time_changed.emit(time_left, max_time)
var run_active := false
var boss_active := false
var phase_before_pause := Phase.PLAYING


func reset(config: Resource, show_tutorial: bool, modifiers := {}) -> void:
	survival_time = 0.0
	distance_meters = 0.0
	_apply_time_config(config, modifiers)
	boss_active = false
	phase_before_pause = Phase.TUTORIAL if show_tutorial else Phase.PLAYING
	run_active = true
	phase = Phase.TUTORIAL if show_tutorial else Phase.PLAYING


func start_playing_from_tutorial(config: Resource, modifiers := {}) -> void:
	survival_time = 0.0
	distance_meters = 0.0
	_apply_time_config(config, modifiers)
	boss_active = false
	phase_before_pause = Phase.PLAYING
	run_active = true
	phase = Phase.PLAYING


func _apply_time_config(config: Resource, modifiers := {}) -> void:
	var run_config := _resource_property(config, &"run_balance_config", config) as Resource
	var max_time_bonus := float(modifiers.get("max_time_bonus", 0.0)) if modifiers is Dictionary else 0.0
	var start_time_bonus := float(modifiers.get("start_time_bonus", 0.0)) if modifiers is Dictionary else 0.0
	max_time = _resource_float(run_config, &"max_time_seconds", 120.0) + max_time_bonus
	start_time = minf(_resource_float(run_config, &"start_time_seconds", 60.0) + start_time_bonus, max_time)
	time_left = start_time


func update(delta: float, timer_rate: float) -> void:
	if not run_active or phase == Phase.PAUSED or phase == Phase.GAME_OVER:
		return
	survival_time += delta
	time_left -= delta * timer_rate
	if time_left <= 0.0:
		time_left = 0.0
		finish(&"time_out")


func is_time_advancing() -> bool:
	return run_active and phase != Phase.PAUSED and phase != Phase.GAME_OVER


func add_time(seconds: float) -> void:
	time_left = minf(time_left + maxf(0.0, seconds), max_time)


func advance_distance(meters: float) -> void:
	distance_meters += maxf(0.0, meters)


func set_paused(paused: bool) -> void:
	if phase == Phase.GAME_OVER:
		return
	if paused:
		if phase != Phase.PAUSED:
			phase_before_pause = phase
		phase = Phase.PAUSED
	else:
		phase = phase_before_pause if phase_before_pause != Phase.PAUSED else (Phase.BOSS if boss_active else Phase.PLAYING)


func start_boss() -> void:
	boss_active = true
	phase = Phase.BOSS


func finish_boss() -> void:
	boss_active = false
	phase = Phase.PLAYING


func finish(reason: StringName) -> void:
	if phase == Phase.GAME_OVER:
		return
	run_active = false
	phase = Phase.GAME_OVER
	run_finished.emit(reason)


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	var value = _resource_property(resource, property, fallback)
	return float(value)
