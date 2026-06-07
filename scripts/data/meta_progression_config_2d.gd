class_name MetaProgressionConfig2D
extends Resource

@export_group("Save")
@export var save_path := "user://progression.cfg"

@export_group("Skill Tree Slots")
@export var default_skill_tree_slots := 2
@export var max_skill_tree_slots := 4
@export var skill_tree_slot_costs := {
	3: 1200,
	4: 3200,
}

@export_group("Shop")
@export_range(0.0, 0.95, 0.01) var max_shop_discount := 0.6

@export_group("Mastery Display")
@export var mastery_points_per_level := 100
@export var mastery_min_level := 1

@export_group("Meta Hub")
@export var meta_hub_config: Resource

@export_group("Missions")
@export var mission_config: Resource
