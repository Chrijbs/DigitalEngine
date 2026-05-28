class_name InputController2D
extends Node

signal snap_pressed()
signal burst_pressed()
signal pause_pressed()
signal cheat_panel_pressed()

var vertical_axis := 0.0
var fast_pressed := false
var slow_pressed := false
var gameplay_input_enabled := true


func _process(_delta: float) -> void:
	vertical_axis = 0.0
	if gameplay_input_enabled:
		vertical_axis = Input.get_axis("ui_up", "ui_down")
		if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			vertical_axis -= 1.0
		if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			vertical_axis += 1.0
	vertical_axis = clampf(vertical_axis, -1.0, 1.0)
	fast_pressed = gameplay_input_enabled and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	slow_pressed = gameplay_input_enabled and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Q:
				if gameplay_input_enabled:
					snap_pressed.emit()
					get_viewport().set_input_as_handled()
			KEY_E:
				if gameplay_input_enabled:
					burst_pressed.emit()
					get_viewport().set_input_as_handled()
			KEY_ESCAPE:
				pause_pressed.emit()
				get_viewport().set_input_as_handled()
			KEY_QUOTELEFT:
				cheat_panel_pressed.emit()
				get_viewport().set_input_as_handled()
