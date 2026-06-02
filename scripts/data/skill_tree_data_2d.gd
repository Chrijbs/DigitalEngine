class_name SkillTreeData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var price := 0
@export var default_unlocked := false
@export var unlock_conditions: Array[Resource] = []
@export var unlock_order := 0
@export var tags: Array[StringName] = []
