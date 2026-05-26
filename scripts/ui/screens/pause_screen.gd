extends Control
class_name PauseScreen

signal menu_requested()

@onready var menu_button: StyledButton = $CenterContainer/VBoxContainer/MenuButton

func _ready() -> void:
	menu_button.pressed.connect(func(): menu_requested.emit())

func _process(_delta: float) -> void:
	pass
