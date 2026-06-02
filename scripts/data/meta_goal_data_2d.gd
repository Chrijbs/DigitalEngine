class_name MetaGoalData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export_enum("stage", "challenge") var category := "stage"
@export var sort_order := 0
@export var progress_stat: StringName = &""
@export_enum("best", "cumulative") var progress_mode := "best"
@export var target_value := 1.0
@export var required_goal_ids: Array[StringName] = []
