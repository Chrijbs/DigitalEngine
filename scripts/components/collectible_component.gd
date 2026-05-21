extends Area2D
class_name CollectibleComponent

signal collected()

@export var type := "time_shard"

# Reference to the owner entity (TimeShard, BoostGate, etc.)
@onready var owner_entity: Node2D = (owner if owner != null else get_parent()) as Node2D

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		# Only collect if not already hit/collected
		if owner_entity != null and not owner_entity.hit:
			collected.emit()
