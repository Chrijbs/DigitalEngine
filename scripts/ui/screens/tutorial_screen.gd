extends Control
class_name TutorialScreen

@onready var prompt_label: Label = $CenterContainer/VBoxContainer/PromptLabel

var pulse_time := 0.0

func _process(delta: float) -> void:
	if visible:
		pulse_time += delta
		var alpha := 0.4 + 0.6 * (0.5 + 0.5 * sin(pulse_time * 5.0))
		if prompt_label != null:
			prompt_label.modulate.a = alpha
