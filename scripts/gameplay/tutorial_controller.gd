class_name TutorialController
extends Node

enum TutorialStage {
	MOVEMENT,
	FAST_MODE,
	OVERDRIVE_PENALTY,
	SLOW_MODE,
	TIME_SNAP,
	TIME_BURST,
	NEAR_DEATH_RESCUE,
	COMPLETE
}

signal tutorial_completed()

@export var tutorial_data: TutorialData = preload("res://data/tutorial_data_default.tres")

# Runtime values, initialized from tutorial_data in start() — fallbacks are safe defaults
var tutorial_spawn_rate_multiplier := 0.6
var stage_duration := 5.0
var stage_complete_fade_duration := 2.0
var hint_offset := Vector2(0.0, 80.0)
var movement_stage_graze_count := 3
var fast_required_seconds := 2.0
var slow_graze_count := 3
var snap_hold_after_use := 1.2
var burst_hold_after_use := 1.2

var current_stage: int = TutorialStage.MOVEMENT
var stage_timer := 0.0
var completed := false

var movement_graze_count := 0
var fast_mode_accumulated := 0.0
var _slow_graze_accumulated := 0
var _snap_used := false
var _burst_used := false


func start() -> void:
	if tutorial_data != null:
		tutorial_spawn_rate_multiplier = tutorial_data.tutorial_spawn_rate_multiplier
		stage_duration = tutorial_data.stage_duration
		stage_complete_fade_duration = tutorial_data.stage_complete_fade_duration
		hint_offset = tutorial_data.hint_offset
		movement_stage_graze_count = tutorial_data.movement_stage_graze_count
		fast_required_seconds = tutorial_data.fast_required_seconds
		slow_graze_count = tutorial_data.slow_graze_count
		snap_hold_after_use = tutorial_data.snap_hold_after_use
		burst_hold_after_use = tutorial_data.burst_hold_after_use

	current_stage = TutorialStage.MOVEMENT
	stage_timer = 0.0
	completed = false
	movement_graze_count = 0
	fast_mode_accumulated = 0.0
	_slow_graze_accumulated = 0
	_snap_used = false
	_burst_used = false


func get_hint() -> String:
	if tutorial_data != null:
		return tutorial_data.get_hint(current_stage)
	return ""


func get_min_energy_ratio() -> float:
	match current_stage:
		TutorialStage.TIME_SNAP:
			return 0.5
		TutorialStage.TIME_BURST:
			return 1.0
		_:
			return 0.0


func update(
	delta: float,
	_player_pos: Vector2,
	player_mode: int,
	_player_energy: float,
	_player_max_energy: float,
	graze_occurred: bool
) -> void:
	if completed:
		return

	stage_timer += delta

	match current_stage:
		TutorialStage.MOVEMENT:
			if graze_occurred:
				movement_graze_count += 1
			if _stage_timed_out() or movement_graze_count >= movement_stage_graze_count:
				_advance_stage()

		TutorialStage.FAST_MODE:
			if player_mode == 2:
				fast_mode_accumulated += delta
			if _stage_timed_out() or fast_mode_accumulated >= fast_required_seconds:
				_advance_stage()

		TutorialStage.OVERDRIVE_PENALTY:
			if _stage_timed_out():
				_advance_stage()

		TutorialStage.SLOW_MODE:
			if player_mode == 0 and graze_occurred:
				_slow_graze_accumulated += 1
			if _stage_timed_out() or _slow_graze_accumulated >= slow_graze_count:
				_advance_stage()

		TutorialStage.TIME_SNAP:
			if (_snap_used and stage_timer >= snap_hold_after_use) or _stage_timed_out():
				_advance_stage()

		TutorialStage.TIME_BURST:
			if (_burst_used and stage_timer >= burst_hold_after_use) or _stage_timed_out():
				_advance_stage()

		TutorialStage.NEAR_DEATH_RESCUE:
			if _stage_timed_out():
				_advance_stage()

		TutorialStage.COMPLETE:
			_complete()


func on_snap_used() -> void:
	if current_stage == TutorialStage.TIME_SNAP:
		_snap_used = true
		stage_timer = 0.0


func on_burst_used() -> void:
	if current_stage == TutorialStage.TIME_BURST:
		_burst_used = true
		stage_timer = 0.0


func skip() -> void:
	_complete()


func _stage_timed_out() -> bool:
	return stage_timer >= stage_duration


func _advance_stage() -> void:
	if current_stage < TutorialStage.COMPLETE:
		current_stage += 1
		stage_timer = 0.0

	if current_stage == TutorialStage.COMPLETE:
		_complete()


func _complete() -> void:
	if completed:
		return
	completed = true
	tutorial_completed.emit()


func is_active() -> bool:
	return not completed and current_stage < TutorialStage.COMPLETE
