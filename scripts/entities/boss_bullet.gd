class_name BossBullet
extends Node2D

## Simple bullet fired by boss attack patterns.
## Moves in a set direction, damages player on contact.

var velocity: Vector2 = Vector2.LEFT * 200.0
var lifetime: float = 20.0
var damage: float = 1.0
@export var radius: float = 8.0

var hit := false
var grazed := false
var passed := false


func _ready() -> void:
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


func _process(delta: float) -> void:
	var world_scale := 1.0
	var main_node = get_tree().current_scene
	if main_node != null and main_node.has_method("_get_world_scale"):
		world_scale = main_node._get_world_scale()

	var scaled_delta := delta * world_scale
	position += velocity * scaled_delta
	queue_redraw()

	# Clean up if completely off-screen (left, right, top, bottom)
	if position.x < -150.0 or position.x > 2100.0 or position.y < -150.0 or position.y > 1200.0:
		queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.25, 0.1, 0.9))
	draw_circle(Vector2.ZERO, radius * 0.6, Color(1.0, 0.85, 0.3, 0.95))