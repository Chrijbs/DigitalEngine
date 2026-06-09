class_name UpgradeData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var tree_id: StringName = &""
@export var tree_display_name := ""
@export_enum("normal", "red") var upgrade_kind := "normal"
@export var tier := 1
@export var prerequisites: Array[StringName] = []
@export var source_tree_ids: Array[StringName] = []
@export_range(0.0, 20.0, 0.01, "or_greater") var offer_weight := 1.0
@export var effect_key: StringName = &""
@export var params := {}
