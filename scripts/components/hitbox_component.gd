extends Area2D
class_name HitboxComponent

@export var damage := 1

# Reference to the owner Hazard/Entity
@onready var owner_entity: Node2D = (owner if owner != null else get_parent()) as Node2D
