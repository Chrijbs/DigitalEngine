extends Label
class_name FloatyText

@export var speed := 45.0
@export var duration := 0.8
var elapsed := 0.0
var velocity := Vector2.ZERO

func setup(text_val: String, color_val: Color, start_pos: Vector2, vel_val: Vector2 = Vector2.ZERO) -> void:
	text = text_val
	add_theme_color_override("font_color", color_val)
	# Center the label (assuming custom_minimum_size or width of 200)
	position = start_pos - Vector2(100.0, 12.0)
	velocity = vel_val

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= duration:
		queue_free()
		return
	
	var alpha := 1.0 - (elapsed / duration)
	modulate.a = alpha
	position += (velocity + Vector2(0.0, -speed)) * delta
