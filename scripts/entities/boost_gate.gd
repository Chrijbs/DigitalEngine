@tool
extends Node2D
class_name BoostGate

@export var size := Vector2(54.0, 74.0)
@export var speed_factor := 1.0
@export var texture: Texture2D
@export var boost_gate_visual_size := Vector2(54.0, 54.0)

var passed := false
var hit := false

func get_rect() -> Rect2:
	return Rect2(position - size * 0.5, size)

func update_entity(delta: float, scroll_speed: float) -> void:
	if Engine.is_editor_hint():
		return
	position.x -= scroll_speed * speed_factor * delta
	queue_redraw()

func _draw() -> void:
	var half := size * 0.5
	var color := Color(1.0, 0.72, 0.18, 0.9)
	if texture != null:
		_draw_texture_centered(texture, Vector2.ZERO, boost_gate_visual_size, 0.0, color)
	
	# Draw borders relative to ZERO origin
	draw_line(Vector2(-half.x, -half.y), Vector2(half.x, -half.y), color, 4.0)
	draw_line(Vector2(-half.x, -half.y), Vector2(-half.x, half.y), color, 4.0)
	draw_line(Vector2(half.x, -half.y), Vector2(half.x, half.y), color, 4.0)

func _draw_texture_centered(tex: Texture2D, center: Vector2, target_size: Vector2, rot: float, mod: Color) -> void:
	draw_set_transform(center, rot, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-target_size * 0.5, target_size), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
