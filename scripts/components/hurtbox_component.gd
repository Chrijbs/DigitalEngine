extends Area2D
class_name HurtboxComponent

signal hit_received(hitbox: HitboxComponent)

@export var health_component: HealthComponent

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is HitboxComponent:
		var hitbox := area as HitboxComponent
		if health_component != null:
			if health_component.is_invulnerable():
				return
			var success = health_component.damage(hitbox.damage)
			if success:
				hit_received.emit(hitbox)
		else:
			hit_received.emit(hitbox)
