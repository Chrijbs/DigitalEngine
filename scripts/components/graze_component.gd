extends Area2D
class_name GrazeComponent

signal grazed(hitbox: HitboxComponent)

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if not area is HitboxComponent:
		return
	var hitbox := area as HitboxComponent
	if hitbox.owner_entity == null or not "grazed" in hitbox.owner_entity:
		return
	# Block graze during post-hit invulnerability
	var health := get_parent().get_node_or_null("HealthComponent") as HealthComponent
	if health != null and health.is_invulnerable():
		return
	if hitbox.owner_entity.grazed or hitbox.owner_entity.hit:
		return
	# Prevent graze on full collision: check if hurtbox also overlaps this hitbox
	var hurtbox := get_parent().get_node_or_null("HurtboxComponent") as HurtboxComponent
	if hurtbox != null and hurtbox.overlaps_area(hitbox):
		return
	grazed.emit(hitbox)
