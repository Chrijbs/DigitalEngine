class_name BossBullet
extends Node2D

## Simple bullet fired by boss attack patterns.
## Moves in a set direction, damages player on contact.

var velocity: Vector2 = Vector2.LEFT * 200.0
var lifetime: float = 4.0
var damage: float = 1.0
@export var radius: float = 8.0


func _process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return

	position += velocity * delta
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.25, 0.1, 0.9))
	draw_circle(Vector2.ZERO, radius * 0.6, Color(1.0, 0.85, 0.3, 0.95))