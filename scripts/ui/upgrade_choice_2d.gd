class_name UpgradeChoice2D
extends CanvasLayer

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

signal upgrade_selected(upgrade_id: StringName)

@export var ui_text: Resource = preload("res://data/ui/upgrade_choice_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")
@export var overlay_path: NodePath = ^"Overlay"
@export var panel_path: NodePath = ^"Overlay/Panel"
@export_range(0.0, 200.0, 1.0, "or_greater") var bottom_slide_padding := 24.0

@onready var overlay: Control = get_node_or_null(overlay_path) as Control
@onready var panel: Control = get_node_or_null(panel_path) as Control
@onready var buttons: Array[Button] = [
	$Overlay/Panel/Margin/VBox/ChoiceRow/ChoiceA,
	$Overlay/Panel/Margin/VBox/ChoiceRow/ChoiceB,
	$Overlay/Panel/Margin/VBox/ChoiceRow/ChoiceC,
]

var _options: Array[Resource] = []
var _tween: Tween
var _panel_rest_position := Vector2.ZERO


func _ready() -> void:
	if panel != null:
		_panel_rest_position = panel.position
	for i in range(buttons.size()):
		buttons[i].pressed.connect(_on_choice_pressed.bind(i))
		MenuMotion.wire_button(self, buttons[i], menu_motion_config)
	hide()


func open(options: Array, enter_seconds := 0.0) -> void:
	_kill_tween()
	_options.clear()
	for option in options:
		if option is Resource:
			_options.append(option)
	visible = true
	if overlay != null:
		overlay.show()
		overlay.modulate.a = 1.0
	if panel != null:
		_panel_rest_position = panel.position
		panel.modulate.a = 1.0
	for i in range(buttons.size()):
		var button := buttons[i]
		var has_option := i < _options.size()
		button.visible = has_option
		button.disabled = not has_option
		if has_option:
			button.text = _format_option(_options[i])
			MenuMotion.row_enter(self, button, menu_motion_config, i)
	var motion_enter := enter_seconds if enter_seconds > 0.0 else MenuMotion.duration(menu_motion_config, &"panel_in_seconds", 0.18)
	_play_enter_animation(motion_enter)
	call_deferred("_release_ui_focus")


func close(exit_seconds := 0.0) -> void:
	_kill_tween()
	var motion_exit := exit_seconds if exit_seconds > 0.0 else MenuMotion.duration(menu_motion_config, &"panel_out_seconds", 0.14)
	if motion_exit <= 0.0 or overlay == null:
		_reset_visual_state()
		hide()
		return
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(overlay, "modulate:a", 0.0, motion_exit).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if panel != null:
		_tween.tween_property(panel, "modulate:a", 0.0, motion_exit).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_tween.tween_property(panel, "position", _panel_bottom_offscreen_position(), motion_exit).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.finished.connect(func():
		_reset_visual_state()
		hide()
	)


func _on_choice_pressed(index: int) -> void:
	if index < 0 or index >= _options.size():
		return
	MenuMotion.button_press(self, buttons[index], menu_motion_config)
	for button in buttons:
		button.disabled = true
	var upgrade := _options[index]
	var value = upgrade.get(&"id")
	var upgrade_id: StringName = value if value is StringName else StringName(str(value))
	upgrade_selected.emit(upgrade_id)


func _format_option(upgrade: Resource) -> String:
	if upgrade == null:
		return ""
	var title := str(upgrade.get(&"display_name"))
	var desc := str(upgrade.get(&"description"))
	var tree := str(upgrade.get(&"tree_display_name"))
	if tree.is_empty():
		tree = str(upgrade.get(&"tree_id"))
	var tier := int(upgrade.get(&"tier")) if upgrade.get(&"tier") != null else 1
	if desc.is_empty():
		return _ui(&"option_without_description_format") % [title, tree, tier, _ui(&"instant_effect_text")]
	return _ui(&"option_format") % [title, tree, tier, desc, _ui(&"instant_effect_text")]


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)


func _release_ui_focus() -> void:
	get_viewport().gui_release_focus()


func _play_enter_animation(enter_seconds: float) -> void:
	if overlay == null or enter_seconds <= 0.0:
		_reset_visual_state()
		return
	overlay.modulate.a = 0.0
	if panel != null:
		panel.modulate.a = 0.0
		panel.position = _panel_bottom_offscreen_position()
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(overlay, "modulate:a", 1.0, enter_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if panel != null:
		_tween.tween_property(panel, "modulate:a", 1.0, enter_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(panel, "position", _panel_rest_position, enter_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _reset_visual_state() -> void:
	if overlay != null:
		overlay.modulate.a = 1.0
	if panel != null:
		panel.position = _panel_rest_position
		panel.scale = Vector2.ONE
		panel.modulate.a = 1.0


func _panel_bottom_offscreen_position() -> Vector2:
	var bottom_y := get_viewport().get_visible_rect().size.y + bottom_slide_padding
	if overlay != null:
		bottom_y = overlay.size.y + bottom_slide_padding
	return Vector2(_panel_rest_position.x, bottom_y)


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
