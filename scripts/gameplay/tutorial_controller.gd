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

@export var tutorial_spawn_rate_multiplier := 0.6
@export var stage_duration := 5.0
@export var stage_complete_fade_duration := 2.0
@export var hint_offset := Vector2(0.0, 80.0)
@export var movement_stage_graze_count := 3
@export var fast_required_seconds := 2.0
@export var slow_graze_count := 3
@export var snap_hold_after_use := 1.2
@export var burst_hold_after_use := 1.2

var current_stage: int = TutorialStage.MOVEMENT
var stage_timer := 0.0
var completed := false

var movement_graze_count := 0
var fast_mode_accumulated := 0.0
var _slow_graze_accumulated := 0
var _snap_used := false
var _burst_used := false

var _hints: Array[String] = [
	"移动：用 W / S 或方向键上下移动，穿过安全通道。",
	"加速：按住鼠标左键进入 FAST。速度更快、分数倍率更高，也能拉开左侧崩塌墙。",
	"加速惩罚：不要一直按住加速。持续过载会让时间加速流失，最高可达400%流速！",
	"减速：按住鼠标右键进入 SLOW。只有减速状态可以收集蓝色时间碎片。",
	"Time Snap：能量过半时按 Q，短暂冻结全场，用来躲过密集阵列或调整位置。",
	"Time Burst：能量满时按 E，清理全屏危险并恢复生命，适合用来救场。",
	"濒死复活：生命归零后会进入短暂濒死模式。立刻释放E大招或成功擦边敌人，可以把自己拉回来。",
	"",
]


func start() -> void:
	current_stage = TutorialStage.MOVEMENT
	stage_timer = 0.0
	completed = false
	movement_graze_count = 0
	fast_mode_accumulated = 0.0
	_slow_graze_accumulated = 0
	_snap_used = false
	_burst_used = false


func get_hint() -> String:
	return _hints[current_stage] if current_stage < TutorialStage.COMPLETE else ""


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
