extends CanvasLayer

signal fade_completed

var color_rect: ColorRect

func _ready() -> void:
	layer = 100
	
	if has_node("ColorRect"):
		color_rect = $ColorRect
	else:
		color_rect = ColorRect.new()
		add_child(color_rect)
		color_rect.name = "ColorRect"
		
	color_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	color_rect.anchors_preset = Control.PRESET_FULL_RECT
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	color_rect.visible = false

func fade_to_black(duration := 0.4) -> void:
	color_rect.visible = true
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(color_rect, "color:a", 1.0, duration)
	await tween.finished
	fade_completed.emit()

func fade_from_black(duration := 0.4) -> void:
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(color_rect, "color:a", 0.0, duration)
	await tween.finished
	color_rect.visible = false
	fade_completed.emit()
