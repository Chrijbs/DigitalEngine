class_name PlayerVariantData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var price := 0
@export var default_unlocked := false
@export var unlock_conditions: Array[Resource] = []
@export var entity_data: Resource
@export var visual_config: Resource
@export_range(0.1, 3.0, 0.01) var move_speed_multiplier := 1.0
@export_range(0.1, 3.0, 0.01) var acceleration_multiplier := 1.0
@export_range(0.25, 2.0, 0.01) var collision_scale := 1.0
@export var lives_bonus := 0
@export var invulnerable_bonus := 0.0
@export_range(0.1, 4.0, 0.01) var coin_magnet_multiplier := 1.0
@export_range(0.1, 4.0, 0.01) var time_shard_magnet_multiplier := 1.0
@export var start_time_bonus := 0.0
@export var variant_rule_id: StringName = &""
@export var variant_rule_params := {}
