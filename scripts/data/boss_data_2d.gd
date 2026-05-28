class_name BossData2D
extends Resource

@export var id: StringName = &"boss_0"
@export var display_name := "Boss"
@export var boss_entity: Resource
@export var score_threshold := 100000.0
@export var health := 120.0
@export var wave_ids: Array[StringName] = []
@export var patterns: Array[Resource] = []
@export var coin_reward := 40
@export var unlock_tags: Array[StringName] = []
