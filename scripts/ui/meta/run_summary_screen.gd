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

func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	if has_node("Dim"):
		$Dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	restart_button.pressed.connect(_on_restart_pressed)
	meta_button.pressed.connect(_on_meta_pressed)
	hide()

func _on_viewport_size_changed() -> void:
	fit_to_viewport()


func fit_to_viewport() -> void:
	anchor_left = 0.0
	anchor_top = 0.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0

func set_result(score: int, best_score: int, earned_currency: int, total_currency: int) -> void:
	title_label.text = "本局结算"
	score_label.text = "得分 %07d    最高 %07d" % [score, best_score]
	reward_label.text = "获得金币 +%d" % earned_currency
	currency_label.text = "当前金币 %d" % total_currency
	show()
	restart_button.grab_focus()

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
