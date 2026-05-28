class_name PickupActor2D
extends "res://scripts/entities/actor_2d.gd"

func _ready() -> void:
	super._ready()
	collision_layer = 1 << 2
	collision_mask = 1 << 0
