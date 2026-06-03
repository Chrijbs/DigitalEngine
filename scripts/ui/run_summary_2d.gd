class_name RunSummary2D
extends CanvasLayer

signal restart_requested()
signal preparation_requested()
signal title_requested()

@export var score_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ResultStrip/Margin/HBox/ScoreValue"
@export var coins_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ResultStrip/Margin/HBox/CoinsValue"
@export var settlement_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ResultStrip/Margin/HBox/SettlementValue"
@export var details_scroll_path: NodePath = ^"Root/Center/Panel/Margin/VBox/DetailsScroll"
@export var details_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/DetailsScroll/DetailsValue"
@export var details_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/DetailsButton"
@export var restart_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/RestartButton"
@export var preparation_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/PreparationButton"
@export var title_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/TitleButton"
@export var ui_text: Resource = preload("res://data/ui/run_summary_ui_text_default.tres")

@onready var score_label: Label = get_node(score_label_path) as Label
@onready var coins_label: Label = get_node(coins_label_path) as Label
@onready var settlement_label: Label = get_node(settlement_label_path) as Label
@onready var details_scroll: Control = get_node_or_null(details_scroll_path) as Control
@onready var details_label: Label = get_node_or_null(details_label_path) as Label
@onready var details_button: Button = get_node_or_null(details_button_path) as Button
@onready var restart_button: Button = get_node(restart_button_path) as Button
@onready var preparation_button: Button = get_node(preparation_button_path) as Button
@onready var title_button: Button = get_node(title_button_path) as Button

var _details_open := false
var _current_summary := {}


func _ready() -> void:
	hide()
	if details_button != null:
		details_button.pressed.connect(_toggle_details)
	restart_button.pressed.connect(func(): restart_requested.emit())
	preparation_button.pressed.connect(func(): preparation_requested.emit())
	title_button.pressed.connect(func(): title_requested.emit())


func open(summary: Dictionary) -> void:
	_current_summary = summary.duplicate(true)
	_details_open = false
	var score := float(summary.get("score", 0.0))
	var coins := int(summary.get("coins", 0))
	var settlement_coins := int(summary.get("settlement_coins", coins))
	score_label.text = _ui(&"score_format") % int(round(score))
	coins_label.text = _ui(&"coins_format") % settlement_coins
	if settlement_label != null:
		settlement_label.text = _format_settlement(summary)
	_refresh_details()
	show()
	restart_button.grab_focus()


func _format_settlement(summary: Dictionary) -> String:
	var score := int(round(float(summary.get("score", 0.0))))
	var best_score := int(summary.get("best_score", score))
	var record_label := _ui(&"new_record_label") if bool(summary.get("new_best_score", false)) else _ui(&"best_record_label")
	var survival_time := float(summary.get("survival_time", 0.0))
	var distance_meters := float(summary.get("distance_meters", 0.0))
	var time_left := float(summary.get("time_left", 0.0))
	var upgrade_level := int(summary.get("upgrade_level", 0))
	var upgrade_count := int(summary.get("upgrade_count", 0))
	var best_combo := int(summary.get("best_combo", 0))
	var wallet := int(summary.get("wallet", 0))
	var reason := String(summary.get("reason", "unknown"))
	var meta_line := _format_meta_gain(summary)
	var base := _ui(&"settlement_format") % [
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
	var distance_format := _ui(&"distance_format")
	if distance_format != "":
		base = "%s\n%s" % [base, distance_format % int(round(maxf(distance_meters, 0.0)))]
	return _ui(&"settlement_with_meta_format") % [base, meta_line] if meta_line != "" else base


func _toggle_details() -> void:
	_details_open = not _details_open
	_refresh_details()


func _refresh_details() -> void:
	if details_label != null:
		details_label.text = _format_details(_current_summary) if _details_open else ""
		details_label.visible = _details_open
	if details_scroll != null:
		details_scroll.visible = _details_open
	if details_button != null:
		details_button.text = _ui(&"details_button_open_text") if _details_open else _ui(&"details_button_closed_text")


func _format_details(summary: Dictionary) -> String:
	var stats: Dictionary = summary.get("run_stats", {}) if summary.get("run_stats", {}) is Dictionary else {}
	var upgrades: Array = summary.get("upgrades", []) if summary.get("upgrades", []) is Array else []
	var lines: Array[String] = []
	lines.append(_ui(&"details_score_sources_title"))
	lines.append(_ui(&"details_score_fast_slow_format") % [_stat_int(stats, "score_fast_mode"), _stat_int(stats, "score_slow_mode")])
	lines.append(_ui(&"details_score_normal_passive_format") % [_stat_int(stats, "score_normal_mode"), _stat_int(stats, "score_passive")])
	lines.append(_ui(&"details_score_pickup_graze_format") % [
		_stat_int(stats, "score_coin") + _stat_int(stats, "score_time_shard") + _stat_int(stats, "score_heart") + _stat_int(stats, "score_boost_gate"),
		_stat_int(stats, "score_graze"),
	])
	lines.append(_ui(&"details_score_destroy_near_miss_format") % [_stat_int(stats, "score_hazard_destroy"), _stat_int(stats, "score_near_miss")])
	lines.append(_ui(&"details_score_penalty_format") % [_stat_int(stats, "score_hit_penalty") + _stat_int(stats, "score_rewind_penalty")])
	lines.append("")
	lines.append(_ui(&"details_actions_title"))
	lines.append(_ui(&"details_pickup_time_format") % [
		_stat_int(stats, "time_shards_collected"),
		_stat_float(stats, "time_gained_shards"),
		_stat_int(stats, "boost_gates_collected"),
		_stat_float(stats, "time_gained_boost_gates"),
	])
	lines.append(_ui(&"details_pickup_coin_format") % [
		_stat_int(stats, "coins_collected"),
		_stat_int(stats, "coin_value_collected"),
		_stat_int(stats, "hearts_collected"),
	])
	lines.append(_ui(&"details_graze_format") % [
		_stat_int(stats, "grazes_total"),
		_stat_int(stats, "grazes_slow"),
		_stat_int(stats, "grazes_fast"),
		_stat_int(stats, "grazes_normal"),
		_stat_float(stats, "graze_energy_gained"),
	])
	lines.append(_ui(&"details_burst_snap_format") % [
		_stat_int(stats, "burst_uses"),
		_stat_int(stats, "burst_hazards_cleared"),
		_stat_int(stats, "snap_uses"),
		_stat_float(stats, "snap_energy_spent"),
	])
	lines.append(_ui(&"details_hit_rewind_format") % [
		_stat_int(stats, "hits_taken"),
		_stat_int(stats, "fever_rewinds"),
	])
	lines.append("")
	lines.append(_ui(&"details_time_usage_title"))
	lines.append(_ui(&"details_time_fast_format") % [_format_time_short(_stat_float(stats, "seconds_fast")), _stat_float(stats, "time_drain_fast")])
	lines.append(_ui(&"details_time_slow_format") % [_format_time_short(_stat_float(stats, "seconds_slow")), _stat_float(stats, "time_drain_slow")])
	lines.append(_ui(&"details_time_normal_format") % [_format_time_short(_stat_float(stats, "seconds_normal")), _stat_float(stats, "time_drain_normal")])
	if not upgrades.is_empty():
		lines.append("")
		lines.append(_ui(&"details_upgrades_title"))
		for upgrade in upgrades:
			lines.append(_ui(&"details_upgrade_item_format") % String(upgrade))
	return "\n".join(lines)


func _format_meta_gain(summary: Dictionary) -> String:
	var gains: Dictionary = summary.get("meta_gains", {}) if summary.get("meta_gains", {}) is Dictionary else {}
	if gains.is_empty():
		return ""
	var pilot_xp := int(gains.get("pilot_xp", 0))
	var ship_mastery := int(gains.get("ship_mastery", 0))
	var tree_mastery := int(gains.get("skill_tree_mastery", 0))
	var pilot: Dictionary = summary.get("pilot", {}) if summary.get("pilot", {}) is Dictionary else {}
	var pilot_level := int(pilot.get("level", gains.get("pilot_level", 1)))
	var format := _ui(&"meta_gain_format")
	if format == "":
		return ""
	return format % [
		pilot_level,
		pilot_xp,
		ship_mastery,
		tree_mastery,
	]


func _format_time(seconds: float) -> String:
	var total := maxi(0, int(floor(seconds)))
	return "%02d:%02d" % [int(floor(float(total) / 60.0)), total % 60]


func _format_time_short(seconds: float) -> String:
	var total := maxi(0, int(round(seconds)))
	return "%02d:%02d" % [int(floor(float(total) / 60.0)), total % 60]


func _stat_float(stats: Dictionary, key: String) -> float:
	return float(stats.get(key, 0.0))


func _stat_int(stats: Dictionary, key: String) -> int:
	return int(round(_stat_float(stats, key)))


func _reason_label(reason: String) -> String:
	match reason:
		"player_dead":
			return _ui(&"reason_player_dead")
		"time_out":
			return _ui(&"reason_time_out")
		"death_wall":
			return _ui(&"reason_death_wall")
		_:
			return _ui(&"reason_unknown_format") % reason


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)
