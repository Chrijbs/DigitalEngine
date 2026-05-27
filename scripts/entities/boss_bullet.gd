class_name BossBullet
extends Node2D

## Simple bullet fired by boss attack patterns.
## Moves in a set direction, damages player on contact.

var velocity: Vector2 = Vector2.LEFT * 200.0
var lifetime: float = 20.0
var damage: float = 1.0
@export var radius: float = 8.0
@export var boss_balance_config: BossBalanceConfig

var hit := false
var grazed := false
var passed := false
var dying := false
var fade_timer := 0.3

@export_group("Visuals")
@export var texture: Texture2D


func _ready() -> void:
	# Apply config values if available, keep hardcoded defaults as fallback
	if boss_balance_config != null:
		velocity = Vector2.LEFT * boss_balance_config.bullet_speed
		lifetime = boss_balance_config.bullet_lifetime
		damage = boss_balance_config.bullet_damage
	
	# Programmatically setup HitboxComponent
	var hb = HitboxComponent.new()
	hb.name = "HitboxComponent"
	hb.damage = int(damage)
	add_child(hb)
	
	var shape_node = CollisionShape2D.new()
	shape_node.name = "CollisionShape2D"
	var circle = CircleShape2D.new()
	circle.radius = radius
	shape_node.shape = circle
	hb.add_child(shape_node)


func mark_dying() -> void:
	if dying:
		return
	dying = true
	# Disable hitbox immediately so bullet can no longer damage player
	var hb := get_node_or_null("HitboxComponent") as HitboxComponent
	if hb:
		var shape_node := hb.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node:
			shape_node.set_deferred("disabled", true)


func _process(delta: float) -> void:
	var main_node = get_tree().current_scene
	if main_node != null:
		if ("paused" in main_node and main_node.paused) or \
		   ("preparation_active" in main_node and main_node.preparation_active) or \
		   ("game_over" in main_node and main_node.game_over) or \
		   ("evolution_screen_active" in main_node and main_node.evolution_screen_active):
			return

	if dying:
		fade_timer -= delta
		modulate.a = clampf(fade_timer / 0.3, 0.0, 1.0)
		if fade_timer <= 0.0:
			queue_free()
		queue_redraw()
		return

	var world_scale := 1.0
	if main_node != null and main_node.has_method("_get_world_scale"):
		world_scale = main_node._get_world_scale()

	var scaled_delta := delta * world_scale
	position += velocity * scaled_delta
	queue_redraw()

	# Clean up if completely off-screen (left, right, top, bottom)
	var cleanup_margin := boss_balance_config.bullet_cleanup_margin if boss_balance_config != null else 150.0
	if position.x < -cleanup_margin or position.x > 2100.0 or position.y < -cleanup_margin or position.y > 1200.0:
		queue_free()


func _draw() -> void:
	var sprite := get_node_or_null("VisualRoot/Sprite2D") as Sprite2D
	if sprite != null and sprite.texture != null:
		return

	if texture != null:
		draw_texture_rect(texture, Rect2(Vector2(-radius, -radius), Vector2(radius * 2.0, radius * 2.0)), false)
		return

	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.25, 0.1, 0.9))
	draw_circle(Vector2.ZERO, radius * 0.6, Color(1.0, 0.85, 0.3, 0.95))
