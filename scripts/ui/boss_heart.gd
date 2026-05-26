class_name BossHeart
extends Control

## Boss health heart display.
## Draws heart shape procedurally with fill ratio.
## Artists can optionally assign a texture to replace the procedural heart.

@export_group("Visuals")
@export var fill_color := Color(1.0, 0.24, 0.15, 1.0):
	set(value):
		fill_color = value
		queue_redraw()
@export var empty_color := Color(0.22, 0.06, 0.08, 0.85):
	set(value):
		empty_color = value
		queue_redraw()
@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()

var fill_ratio: float = 1.0:
	set(value):
		fill_ratio = clampf(value, 0.0, 1.0)
		queue_redraw()


func _draw() -> void:
	if texture != null:
		var tex_size := size
		draw_texture_rect(texture, Rect2(Vector2.ZERO, tex_size), false, fill_color)
		return
	_draw_heart_shape(empty_color, 1.0)
	_draw_heart_shape(fill_color, fill_ratio)


func _draw_heart_shape(color: Color, width_ratio: float) -> void:
	var center := size * 0.5
	var heart_scale := minf(size.x, size.y)
	var points := PackedVector2Array()
	for i in range(28):
		var t := float(i) / 28.0 * TAU
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		var point := center + Vector2(x, y + 2.5) * (heart_scale * 0.026)
		if point.x <= size.x * width_ratio:
			points.append(point)
	if points.size() >= 3:
		draw_polygon(points, PackedColorArray([color]))
