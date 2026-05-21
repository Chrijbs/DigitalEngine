extends Area2D
class_name GrazeComponent

signal grazed(hitbox: HitboxComponent)

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is HitboxComponent:
		var hitbox := area as HitboxComponent
		# The owner of HitboxComponent is the Hazard root node
		if hitbox.owner_entity != null and "grazed" in hitbox.owner_entity:
			if not hitbox.owner_entity.grazed and not hitbox.owner_entity.hit:
				grazed.emit(hitbox)
