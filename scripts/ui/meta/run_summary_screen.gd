extends Control
class_name RunSummaryScreen

signal restart_requested
signal meta_requested

@onready var title_label: Label = $Panel/Margin/Root/TitleLabel
@onready var score_label: Label = $Panel/Margin/Root/ScoreLabel
@onready var reward_label: Label = $Panel/Margin/Root/RewardLabel
@onready var currency_label: Label = $Panel/Margin/Root/CurrencyLabel
@onready var restart_button: Button = $Panel/Margin/Root/Buttons/RestartButton
@onready var meta_button: Button = $Panel/Margin/Root/Buttons/MetaButton

@export var centered_panel_size := Vector2(720.0, 480.0)

func _ready() -> void:
	fit_to_viewport()
	get_viewport().size_changed.connect(fit_to_viewport)
	if has_node("Dim"):
		$Dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	restart_button.pressed.connect(_on_restart_pressed)
	meta_button.pressed.connect(_on_meta_pressed)
	hide()

func set_result(score: int, best_score: int, earned_currency: int, total_currency: int) -> void:
	fit_to_viewport()
	title_label.text = "本局结算"
	score_label.text = "得分 %07d    最高 %07d" % [score, best_score]
	reward_label.text = "获得时间残片 +%d" % earned_currency
	currency_label.text = "当前时间残片 %d" % total_currency
	show()
	restart_button.grab_focus()

func fit_to_viewport() -> void:
	var viewport_size := get_viewport_rect().size
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2.ZERO
	size = viewport_size
	offset_left = 0.0
	offset_top = 0.0
	offset_right = viewport_size.x
	offset_bottom = viewport_size.y

	var dim := $Dim as ColorRect
	dim.set_anchors_preset(Control.PRESET_TOP_LEFT)
	dim.position = Vector2.ZERO
	dim.size = viewport_size

	var panel := $Panel as Control
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.size = centered_panel_size
	panel.position = (viewport_size - centered_panel_size) * 0.5

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index != MOUSE_BUTTON_LEFT or not mouse_event.pressed:
			return
		if restart_button.get_global_rect().has_point(mouse_event.position):
			get_viewport().set_input_as_handled()
			_on_restart_pressed()
		elif meta_button.get_global_rect().has_point(mouse_event.position):
			get_viewport().set_input_as_handled()
			_on_meta_pressed()

func _on_restart_pressed() -> void:
	restart_requested.emit()

func _on_meta_pressed() -> void:
	meta_requested.emit()
