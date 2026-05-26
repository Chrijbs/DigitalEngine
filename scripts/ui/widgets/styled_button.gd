extends Button
class_name StyledButton

@export var button_text: String = "":
	set(value):
		button_text = value
		text = value

func _ready() -> void:
	text = button_text
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	pass
