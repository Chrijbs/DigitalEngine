class_name WaveData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export var min_time := 0.0
@export var weight := 1.0
@export var pattern_family: StringName = &""
@export var tutorial_stage := -1
@export var intent_tags: Array[StringName] = []
@export_multiline var review_notes := ""

@export_group("Composition")
@export var elements: Array[Resource] = []
@export var phase_switch_time := 180.0
@export var early_elements: Array[Resource] = []
@export var late_elements: Array[Resource] = []

@export_group("Pickup Formations")
@export var coin_formation_elements: Array[Resource] = []
@export var time_shard_formation_elements: Array[Resource] = []
@export var boost_gate_formation_elements: Array[Resource] = []
