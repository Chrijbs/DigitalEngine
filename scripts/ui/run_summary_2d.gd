class_name RunSummary2D
extends CanvasLayer

signal restart_requested()
signal preparation_requested()
signal title_requested()

@export var score_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ScoreValue"
@export var coins_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/CoinsValue"
@export var settlement_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/SettlementValue"
@export var details_label_path: NodePath = ^"Root/Center/Panel/Margin/VBox/DetailsValue"
@export var details_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/DetailsButton"
@export var restart_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/RestartButton"
@export var preparation_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/PreparationButton"
@export var title_button_path: NodePath = ^"Root/Center/Panel/Margin/VBox/ButtonRow/TitleButton"
@export var ui_text: Resource = preload("res://data/ui/run_summary_ui_text_default.tres")

@onready var score_label: Label = get_node(score_label_path) as Label
@onready var coins_label: Label = get_node(coins_label_path) as Label
@onready var settlement_label: Label = get_node(settlement_label_path) as Label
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
	score_label.text = "分数 %06d" % int(round(score))
	coins_label.text = "金币 +%05d" % settlement_coins
	if settlement_label != null:
		settlement_label.text = _format_settlement(summary)
	_refresh_details()
	show()
	restart_button.grab_focus()


func _format_settlement(summary: Dictionary) -> String:
	var score := int(round(float(summary.get("score", 0.0))))
	var best_score := int(summary.get("best_score", score))
	var record_label := "新纪录" if bool(summary.get("new_best_score", false)) else "历史最高"
	var survival_time := float(summary.get("survival_time", 0.0))
	var time_left := float(summary.get("time_left", 0.0))
	var upgrade_level := int(summary.get("upgrade_level", 0))
	var upgrade_count := int(summary.get("upgrade_count", 0))
	var best_combo := int(summary.get("best_combo", 0))
	var wallet := int(summary.get("wallet", 0))
	var reason := String(summary.get("reason", "unknown"))
	var meta_line := _format_meta_gain(summary)
	var base := "%s %06d\n存活 %s\n剩余时间 %02d\n升级 %02d / 技能 %02d\n最高连击 %02d\n钱包 %05d\n结束原因 %s" % [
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
	return "%s\n%s" % [base, meta_line] if meta_line != "" else base


func _toggle_details() -> void:
	_details_open = not _details_open
	_refresh_details()


func _refresh_details() -> void:
	if details_label != null:
		details_label.visible = _details_open
		details_label.text = _format_details(_current_summary) if _details_open else ""
	if details_button != null:
		details_button.text = "收起" if _details_open else "详细信息"


func _format_details(summary: Dictionary) -> String:
	var stats: Dictionary = summary.get("run_stats", {}) if summary.get("run_stats", {}) is Dictionary else {}
	var upgrades: Array = summary.get("upgrades", []) if summary.get("upgrades", []) is Array else []
	var lines: Array[String] = []
	lines.append("分数来源")
	lines.append("加速状态    %06d    减速状态    %06d" % [_stat_int(stats, "score_fast_mode"), _stat_int(stats, "score_slow_mode")])
	lines.append("普通状态    %06d    生存基础    %06d" % [_stat_int(stats, "score_normal_mode"), _stat_int(stats, "score_passive")])
	lines.append("拾取物      %06d    擦边        %06d" % [
		_stat_int(stats, "score_coin") + _stat_int(stats, "score_time_shard") + _stat_int(stats, "score_heart") + _stat_int(stats, "score_boost_gate"),
		_stat_int(stats, "score_graze"),
	])
	lines.append("击毁敌人    %06d    近距穿越    %06d" % [_stat_int(stats, "score_hazard_destroy"), _stat_int(stats, "score_near_miss")])
	lines.append("扣分       -%06d" % [_stat_int(stats, "score_hit_penalty") + _stat_int(stats, "score_rewind_penalty")])
	lines.append("")
	lines.append("本局行为")
	lines.append("时间碎片    %02d  +%04.1f秒    加速门      %02d  +%04.1f秒" % [
		_stat_int(stats, "time_shards_collected"),
		_stat_float(stats, "time_gained_shards"),
		_stat_int(stats, "boost_gates_collected"),
		_stat_float(stats, "time_gained_boost_gates"),
	])
	lines.append("金币        %02d  价值 %04d    心          %02d" % [
		_stat_int(stats, "coins_collected"),
		_stat_int(stats, "coin_value_collected"),
		_stat_int(stats, "hearts_collected"),
	])
	lines.append("擦边        %02d  慢%02d/快%02d/普%02d  能量 +%04.0f" % [
		_stat_int(stats, "grazes_total"),
		_stat_int(stats, "grazes_slow"),
		_stat_int(stats, "grazes_fast"),
		_stat_int(stats, "grazes_normal"),
		_stat_float(stats, "graze_energy_gained"),
	])
	lines.append("爆发        %02d  清敌 %02d    时间定格 %02d  能量 %04.0f" % [
		_stat_int(stats, "burst_uses"),
		_stat_int(stats, "burst_hazards_cleared"),
		_stat_int(stats, "snap_uses"),
		_stat_float(stats, "snap_energy_spent"),
	])
	lines.append("受击        %02d             回溯 %02d" % [
		_stat_int(stats, "hits_taken"),
		_stat_int(stats, "fever_rewinds"),
	])
	lines.append("")
	lines.append("时间使用")
	lines.append("加速    %s    时间 -%04.1f秒" % [_format_time_short(_stat_float(stats, "seconds_fast")), _stat_float(stats, "time_drain_fast")])
	lines.append("减速    %s    时间 -%04.1f秒" % [_format_time_short(_stat_float(stats, "seconds_slow")), _stat_float(stats, "time_drain_slow")])
	lines.append("普通    %s    时间 -%04.1f秒" % [_format_time_short(_stat_float(stats, "seconds_normal")), _stat_float(stats, "time_drain_normal")])
	if not upgrades.is_empty():
		lines.append("")
		lines.append("获得技能")
		for upgrade in upgrades:
			lines.append("- %s" % String(upgrade))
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
	var format := String(ui_text.get(&"meta_gain_format")) if ui_text != null else ""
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
			return "机体损毁"
		"time_out":
			return "时间耗尽"
		"death_wall":
			return "死亡墙接触"
		_:
			return reason
