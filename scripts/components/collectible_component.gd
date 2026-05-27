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
		_collect_if_available()

func collect_overlapping_hurtboxes() -> void:
	for area in get_overlapping_areas():
		if area is HurtboxComponent:
			_collect_if_available()
			return

func _collect_if_available() -> void:
	if owner_entity == null:
		return
	if "hit" in owner_entity and owner_entity.hit:
		return
	collected.emit()
