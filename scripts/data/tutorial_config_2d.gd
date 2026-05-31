class_name TutorialConfig2D
extends Resource

@export var steps: Array[Resource] = []
@export var step_complete_delay := 0.45
@export var pause_timer := true
@export var disable_death_wall := true
@export var completion_title := "教程完成"
@export_multiline var completion_body := "现在开始第一局正式游戏。"
