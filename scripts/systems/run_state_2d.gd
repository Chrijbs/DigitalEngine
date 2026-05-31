class_name RunState2D
extends Node

signal phase_changed(phase: int)
signal time_changed(time_left: float, max_time: float)
signal run_finished(reason: StringName)

enum Phase { PREPARATION, TUTORIAL, PLAYING, PAUSED, BOSS, GAME_OVER }

var phase := Phase.PREPARATION:
	set(value):
		if phase == value:
			return
		phase = value
		phase_changed.emit(phase)
var survival_time := 0.0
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


func reset(config: Resource, show_tutorial: bool, modifiers := {}) -> void:
	survival_time = 0.0
	var max_time_bonus := float(modifiers.get("max_time_bonus", 0.0)) if modifiers is Dictionary else 0.0
	var start_time_bonus := float(modifiers.get("start_time_bonus", 0.0)) if modifiers is Dictionary else 0.0
	max_time = config.max_time_seconds + max_time_bonus
	start_time = minf(config.start_time_seconds + start_time_bonus, max_time)
	time_left = start_time
	boss_active = false
	run_active = true
	phase = Phase.TUTORIAL if show_tutorial else Phase.PLAYING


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


func set_paused(paused: bool) -> void:
	if phase == Phase.GAME_OVER:
		return
	phase = Phase.PAUSED if paused else (Phase.BOSS if boss_active else Phase.PLAYING)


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
