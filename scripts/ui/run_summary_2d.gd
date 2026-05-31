class_name RunSummary2D
extends CanvasLayer

signal restart_requested()
signal title_requested()

@export var score_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ScoreValue"
@export var coins_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/CoinsValue"
@export var settlement_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/SettlementValue"
@export var restart_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/RestartButton"
@export var title_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/TitleButton"

@onready var score_label: Label = get_node(score_label_path) as Label
@onready var coins_label: Label = get_node(coins_label_path) as Label
@onready var settlement_label: Label = get_node(settlement_label_path) as Label
@onready var restart_button: Button = get_node(restart_button_path) as Button
@onready var title_button: Button = get_node(title_button_path) as Button


func _ready() -> void:
	hide()
	restart_button.pressed.connect(func(): restart_requested.emit())
	title_button.pressed.connect(func(): title_requested.emit())


func open(summary: Dictionary) -> void:
	var score := float(summary.get("score", 0.0))
	var coins := int(summary.get("coins", 0))
	var settlement_coins := int(summary.get("settlement_coins", coins))
	score_label.text = "SCORE %06d" % int(round(score))
	coins_label.text = "COIN +%05d" % settlement_coins
	if settlement_label != null:
		settlement_label.text = _format_settlement(summary)
	show()
	restart_button.grab_focus()


func _format_settlement(summary: Dictionary) -> String:
	var score := int(round(float(summary.get("score", 0.0))))
	var best_score := int(summary.get("best_score", score))
	var record_label := "NEW RECORD" if bool(summary.get("new_best_score", false)) else "BEST SCORE"
	var survival_time := float(summary.get("survival_time", 0.0))
	var time_left := float(summary.get("time_left", 0.0))
	var upgrade_level := int(summary.get("upgrade_level", 0))
	var upgrade_count := int(summary.get("upgrade_count", 0))
	var best_combo := int(summary.get("best_combo", 0))
	var wallet := int(summary.get("wallet", 0))
	var reason := String(summary.get("reason", "unknown"))
	return "%s %06d\nSURVIVAL %s\nTIME LEFT %02d\nUPGRADE LV %02d / MODULES %02d\nMAX COMBO %02d\nWALLET %05d\nCAUSE %s" % [
		record_label,
		best_score,
		_format_time(survival_time),
		int(ceil(maxf(time_left, 0.0))),
		upgrade_level,
		upgrade_count,
		best_combo,
		wallet,
		_reason_label(reason),
	]


func _format_time(seconds: float) -> String:
	var total := maxi(0, int(floor(seconds)))
	return "%02d:%02d" % [total / 60, total % 60]


func _reason_label(reason: String) -> String:
	match reason:
		"player_dead":
			return "HULL LOST"
		"time_out":
			return "TIME EMPTY"
		"death_wall":
			return "WALL CONTACT"
		_:
			return reason.to_upper()
