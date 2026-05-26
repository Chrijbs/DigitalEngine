extends Control
class_name ConfirmDialog

signal confirmed()
signal cancelled()

@onready var message_label: Label = $DimPanel/Panel/Margin/VBox/MessageLabel
@onready var confirm_button: Button = $DimPanel/Panel/Margin/VBox/Buttons/ConfirmButton
@onready var cancel_button: Button = $DimPanel/Panel/Margin/VBox/Buttons/CancelButton

@export var dialog_message: String = "":
	set(value):
		dialog_message = value
		if message_label != null:
			message_label.text = value

func _ready() -> void:
	if dialog_message.is_empty():
		dialog_message = "Start a new game?\n(Current save will be overwritten)"
	message_label.text = dialog_message
	confirm_button.pressed.connect(func() -> void: confirmed.emit())
	cancel_button.pressed.connect(func() -> void: cancelled.emit())
	confirm_button.grab_focus()

func open() -> void:
	show()

func close() -> void:
	hide()
