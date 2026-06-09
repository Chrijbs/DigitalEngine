class_name HubTerminalItemRow2D
extends Button

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

@export var title_label_path: NodePath = ^"Margin/VBox/Header/TitleLabel"
@export var status_label_path: NodePath = ^"Margin/VBox/Header/StatusLabel"
@export var body_label_path: NodePath = ^"Margin/VBox/BodyLabel"
@export var cost_label_path: NodePath = ^"Margin/VBox/CostLabel"
@export var selected_color := Color(0.0, 0.86, 0.62, 1.0)
@export var normal_color := Color(0.84, 0.92, 0.92, 1.0)
@export var muted_color := Color(0.46, 0.55, 0.62, 1.0)
@export var warning_color := Color(1.0, 0.43, 0.22, 1.0)
@export var cost_color := Color(0.98, 0.72, 0.24, 1.0)
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")

@onready var title_label: Label = get_node_or_null(title_label_path) as Label
@onready var status_label: Label = get_node_or_null(status_label_path) as Label
@onready var body_label: Label = get_node_or_null(body_label_path) as Label
@onready var cost_label: Label = get_node_or_null(cost_label_path) as Label

var _hovered := false


func _ready() -> void:
	text = ""
	toggle_mode = true
	button_pressed = false
	mouse_entered.connect(func() -> void:
		_hovered = true
		_refresh_motion_focus()
	)
	mouse_exited.connect(func() -> void:
		_hovered = false
		_refresh_motion_focus()
	)
	focus_entered.connect(_refresh_motion_focus)
	focus_exited.connect(_refresh_motion_focus)
	pressed.connect(func() -> void:
		MenuMotion.button_press(self, self, menu_motion_config)
	)


func set_row(title: String, body: String, status: String, cost_text := "", selected := false, locked := false, warning := false, active_selected := false) -> void:
	text = ""
	button_pressed = active_selected
	var highlighted := selected or active_selected
	var title_color := selected_color if highlighted else muted_color if locked else normal_color
	var status_color := warning_color if warning else selected_color if highlighted else muted_color if locked else normal_color
	if title_label != null:
		title_label.text = title
		title_label.add_theme_color_override("font_color", title_color)
	if status_label != null:
		status_label.text = status
		status_label.add_theme_color_override("font_color", status_color)
		status_label.visible = status != ""
	if body_label != null:
		body_label.text = body
		body_label.add_theme_color_override("font_color", muted_color if locked else normal_color)
	if cost_label != null:
		cost_label.text = cost_text
		cost_label.visible = cost_text != ""
		cost_label.add_theme_color_override("font_color", warning_color if warning else cost_color)
	_refresh_motion_focus()


func set_active_selected(active_selected: bool) -> void:
	button_pressed = active_selected
	_refresh_motion_focus()


func set_momentary_mode() -> void:
	toggle_mode = false
	button_pressed = false
	_refresh_motion_focus()


func _refresh_motion_focus() -> void:
	MenuMotion.row_focus(self, self, _hovered or has_focus() or button_pressed, menu_motion_config)
