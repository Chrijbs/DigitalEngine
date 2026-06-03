class_name ProgressMeter2D
extends VBoxContainer

@export var title_label_path: NodePath = ^"Header/TitleLabel"
@export var value_label_path: NodePath = ^"Header/ValueLabel"
@export var progress_bar_path: NodePath = ^"ProgressBar"
@export var completed_color := Color(0.62, 0.72, 0.26, 1.0)
@export var active_color := Color(0.52, 0.64, 0.94, 1.0)
@export var locked_color := Color(0.46, 0.55, 0.62, 1.0)

@onready var title_label: Label = get_node_or_null(title_label_path) as Label
@onready var value_label: Label = get_node_or_null(value_label_path) as Label
@onready var progress_bar: ProgressBar = get_node_or_null(progress_bar_path) as ProgressBar

var _title := ""
var _current := 0.0
var _target := 1.0
var _value_text := ""
var _completed := false
var _locked := false


func _ready() -> void:
	_apply()


func set_progress(title: String, current: float, target: float, value_text := "", completed := false, locked := false) -> void:
	_title = title
	_current = maxf(0.0, current)
	_target = maxf(1.0, target)
	_value_text = value_text
	_completed = completed
	_locked = locked
	_apply()


func _apply() -> void:
	var color := locked_color if _locked else completed_color if _completed else active_color
	if title_label != null:
		title_label.text = _title
		title_label.add_theme_color_override("font_color", color)
	if value_label != null:
		value_label.text = _value_text if _value_text != "" else "%d/%d" % [int(round(_current)), int(round(_target))]
		value_label.add_theme_color_override("font_color", color)
	if progress_bar != null:
		progress_bar.max_value = _target
		progress_bar.value = clampf(_current, 0.0, _target)
		progress_bar.modulate = color
