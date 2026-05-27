class_name TutorialData
extends Resource

@export_multiline var description := ""

@export_group("教程提示文本")
@export var hint_movement := "移动：用 W / S 或方向键上下移动，穿过安全通道。"
@export var hint_fast_mode := "加速：按住鼠标左键进入 FAST。速度更快、分数倍率更高，也能拉开左侧崩塌墙。"
@export var hint_overdrive := "加速惩罚：不要一直按住加速。持续过载会让时间加速流失，最高可达400%流速！"
@export var hint_slow_mode := "减速：按住鼠标右键进入 SLOW。只有减速状态可以收集蓝色时间碎片。"
@export var hint_time_snap := "Time Snap：能量过半时按 Q，短暂冻结全场，用来躲过密集阵列或调整位置。"
@export var hint_time_burst := "Time Burst：能量满时按 E，清理全屏危险并恢复生命，适合用来救场。"
@export var hint_near_death := "濒死复活：生命归零后会进入短暂濒死模式。立刻释放 E 大招，清场并把自己拉回来。"

@export_group("教程阶段配置")
@export var tutorial_spawn_rate_multiplier := 0.6
@export var stage_duration := 5.0
@export var stage_complete_fade_duration := 2.0
@export var movement_stage_graze_count := 3
@export var fast_required_seconds := 2.0
@export var slow_graze_count := 3
@export var snap_hold_after_use := 1.2
@export var burst_hold_after_use := 1.2
@export var hint_offset := Vector2(0.0, 80.0)


func get_hint(stage: int) -> String:
	match stage:
		0: # MOVEMENT
			return hint_movement
		1: # FAST_MODE
			return hint_fast_mode
		2: # OVERDRIVE_PENALTY
			return hint_overdrive
		3: # SLOW_MODE
			return hint_slow_mode
		4: # TIME_SNAP
			return hint_time_snap
		5: # TIME_BURST
			return hint_time_burst
		6: # NEAR_DEATH_RESCUE
			return hint_near_death
		_:
			return ""
