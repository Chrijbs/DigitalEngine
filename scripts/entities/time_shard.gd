@tool
extends Node2D
class_name TimeShard

@export var size := Vector2(34.0, 34.0)
@export var speed_factor := 0.92
@export var texture: Texture2D
@export var shard_visual_size := Vector2(42.0, 42.0)

var passed := false
var hit := false
var magnetized := false
var ultimate_shard := false
var locked_hint := false

func get_rect() -> Rect2:
	return Rect2(position - size * 0.5, size)

func update_entity(delta: float, scroll_speed: float, player_pos: Vector2, can_absorb: bool, magnet_range: float) -> void:
	if Engine.is_editor_hint():
		return

	# Base movement left
	position.x -= scroll_speed * speed_factor * delta

	# Magnet attraction logic
	if not hit:
		var is_ultimate := ultimate_shard
		var effective_range := magnet_range if can_absorb else 0.0
		if effective_range > 0.0 or is_ultimate:
			var to_player := player_pos - position
			var dist := to_player.length()
			if is_ultimate or dist < effective_range:
				var speed := maxf(800.0, (400.0 - dist) * 12.0) if is_ultimate else maxf(450.0, (effective_range - dist) * 7.0)
				position += to_player.normalized() * speed * delta

	queue_redraw()

func _draw() -> void:
	var can_absorb := false
	if not Engine.is_editor_hint():
		var main = get_tree().current_scene
		if main != null and "active_mode" in main:
			can_absorb = main.active_mode == 0
		if main != null and "boost_catapult_time" in main:
			can_absorb = can_absorb or main.boost_catapult_time > 0.0

	var alpha := 1.0 if can_absorb else 0.4
	if texture != null:
		_draw_texture_centered(texture, Vector2.ZERO, shard_visual_size, 0.0, Color(1.0, 1.0, 1.0, alpha))
	else:
		var shard_color := Color(0.25, 0.95, 1.0, alpha)
		var center_color := Color(0.9, 1.0, 1.0, alpha)
		draw_polygon(PackedVector2Array([Vector2(0.0, -17.0), Vector2(17.0, 0.0), Vector2(0.0, 17.0), Vector2(-17.0, 0.0)]), PackedColorArray([shard_color, shard_color, shard_color, shard_color]))
		draw_circle(Vector2.ZERO, 6.0, center_color)

func _draw_texture_centered(tex: Texture2D, center: Vector2, target_size: Vector2, rot: float, mod: Color) -> void:
	draw_set_transform(center, rot, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-target_size * 0.5, target_size), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
