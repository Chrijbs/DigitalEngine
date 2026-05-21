extends Area2D
class_name HurtboxComponent

signal hit_received(hitbox: HitboxComponent)

@export var health_component: HealthComponent

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	# Auto-discover HealthComponent sibling if not set in the inspector
	if health_component == null:
		var parent_node = get_parent()
		if parent_node != null:
			health_component = parent_node.get_node_or_null("HealthComponent") as HealthComponent

func _on_area_entered(area: Area2D) -> void:
	if area is HitboxComponent:
		var hitbox := area as HitboxComponent
		# Gate on invulnerability only; damage logic is handled by the signal receiver
		if health_component != null and health_component.is_invulnerable():
			return
		hit_received.emit(hitbox)
