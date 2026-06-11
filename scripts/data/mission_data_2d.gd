class_name MissionData2D
extends Resource

@export var id: StringName = &""
@export_range(1, 3, 1) var difficulty := 1
@export var difficulty_label := "I"
@export var title := ""
@export_multiline var description := ""
@export var progress_stat: StringName = &""
@export_enum("cumulative", "best_run", "single_run") var progress_mode := "cumulative"
@export var target_value := 1.0
@export var reward_coins := 10
