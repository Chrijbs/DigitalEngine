class_name RunSummary2D
extends CanvasLayer

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

signal restart_requested()
signal preparation_requested()
signal base_requested()

@export var panel_path: NodePath = ^"Root/Center/Panel"
@export var result_strip_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Header/ScoreBoard"
@export var sections_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid"
@export var button_row_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Footer/ButtonRow"
@export var score_label_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Header/ScoreBoard/Margin/ScoreCoinRow/ScoreValue"
@export var coins_label_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Header/ScoreBoard/Margin/ScoreCoinRow/CoinsValue"
@export var settlement_label_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/DistanceColumn/DistancePanel/Margin/VBox/SettlementValue"
@export var outcome_title_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/DetailsColumn/OutcomePanel/Margin/VBox/Title"
@export var outcome_value_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/DetailsColumn/OutcomePanel/Margin/VBox/Value"
@export var resource_title_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/DetailsColumn/ResourcePanel/Margin/VBox/Title"
@export var resource_value_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/DetailsColumn/ResourcePanel/Margin/VBox/Value"
@export var progression_title_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/ProgressColumn/ProgressPanel/Margin/VBox/Title"
@export var progression_value_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/ProgressColumn/ProgressPanel/Margin/VBox/Value"
@export var next_action_label_path: NodePath = ^"Root/Center/Panel/Margin/Layout/MainGrid/ProgressColumn/ActionPanel/Margin/VBox/NextActionLabel"
@export var details_scroll_path: NodePath = ^"Root/Center/Panel/Margin/Layout/DetailsScroll"
@export var details_label_path: NodePath = ^"Root/Center/Panel/Margin/Layout/DetailsScroll/DetailsValue"
@export var details_button_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Footer/ButtonRow/DetailsButton"
@export var restart_button_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Footer/ButtonRow/RestartButton"
@export var preparation_button_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Footer/ButtonRow/PreparationButton"
@export var base_button_path: NodePath = ^"Root/Center/Panel/Margin/Layout/Footer/ButtonRow/BaseButton"
@export var ui_text: Resource = preload("res://data/ui/run_summary_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")

@onready var panel: Control = get_node_or_null(panel_path) as Control
@onready var result_strip: Control = get_node_or_null(result_strip_path) as Control
@onready var sections: Control = get_node_or_null(sections_path) as Control
@onready var button_row: Control = get_node_or_null(button_row_path) as Control
@onready var score_label: Label = get_node(score_label_path) as Label
@onready var coins_label: Label = get_node(coins_label_path) as Label
@onready var settlement_label: Label = get_node(settlement_label_path) as Label
@onready var outcome_title: Label = get_node_or_null(outcome_title_path) as Label
@onready var outcome_value: Label = get_node_or_null(outcome_value_path) as Label
@onready var resource_title: Label = get_node_or_null(resource_title_path) as Label
@onready var resource_value: Label = get_node_or_null(resource_value_path) as Label
@onready var progression_title: Label = get_node_or_null(progression_title_path) as Label
@onready var progression_value: Label = get_node_or_null(progression_value_path) as Label
@onready var next_action_label: Label = get_node_or_null(next_action_label_path) as Label
@onready var details_scroll: Control = get_node_or_null(details_scroll_path) as Control
@onready var details_label: Label = get_node_or_null(details_label_path) as Label
@onready var details_button: Button = get_node_or_null(details_button_path) as Button
@onready var restart_button: Button = get_node_or_null(restart_button_path) as Button
@onready var preparation_button: Button = get_node_or_null(preparation_button_path) as Button
@onready var base_button: Button = get_node_or_null(base_button_path) as Button

var _details_open := false
var _current_summary := {}


func _ready() -> void:
	hide()
	if details_button != null:
		details_button.pressed.connect(_toggle_details)
	if restart_button != null:
		restart_button.pressed.connect(func(): restart_requested.emit())
	if preparation_button != null:
		preparation_button.pressed.connect(func(): preparation_requested.emit())
	if base_button != null:
		base_button.pressed.connect(func(): base_requested.emit())
	for button in [details_button, restart_button, preparation_button, base_button]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func open(summary: Dictionary) -> void:
	_current_summary = summary.duplicate(true)
	_details_open = false
	var score := float(summary.get("score", 0.0))
	var coins := int(summary.get("coins", 0))
	var settlement_coins := int(summary.get("settlement_coins", coins))
	score_label.text = _ui(&"score_format") % 0
	coins_label.text = _ui(&"coins_format") % 0
	if settlement_label != null:
		settlement_label.text = _format_top_settlement(summary)
		_refresh_sections(summary)
		_refresh_details()
		_refresh_action_buttons(summary)
		show()
		_play_open_motion(int(round(score)), settlement_coins)
		call_deferred("_release_ui_focus")


func _format_top_settlement(summary: Dictionary) -> String:
	var distance_meters := float(summary.get("distance_meters", 0.0))
	var route_segment_line := _format_route_segment(summary)
	var reason := String(summary.get("reason", "unknown"))
	var lines: Array[String] = []
	lines.append(_ui(&"distance_format") % int(round(maxf(distance_meters, 0.0))))
	if route_segment_line != "":
		lines.append(route_segment_line)
	lines.append(_reason_label(reason))
	return "\n".join(lines)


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
	var route_segment_line := _format_route_segment(summary)
	if route_segment_line != "":
		base = "%s\n%s" % [base, route_segment_line]
	return _ui(&"settlement_with_meta_format") % [base, meta_line] if meta_line != "" else base


func _refresh_sections(summary: Dictionary) -> void:
	if outcome_title != null:
		outcome_title.text = _ui(&"outcome_section_title")
	if resource_title != null:
		resource_title.text = _ui(&"resource_section_title")
	if progression_title != null:
		progression_title.text = _ui(&"progression_section_title")
	if outcome_value != null:
		outcome_value.text = _format_outcome_section(summary)
	if resource_value != null:
		resource_value.text = _format_resource_section(summary)
	if progression_value != null:
		progression_value.text = _format_progression_section(summary)
	if next_action_label != null:
		next_action_label.text = _ui(&"next_action_prefix") % _next_action_text(summary)


func _format_outcome_section(summary: Dictionary) -> String:
	var route_segment: Dictionary = summary.get("route_segment", {}) if summary.get("route_segment", {}) is Dictionary else {}
	var segment_name := String(route_segment.get("display_name", "-"))
	var base := _ui(&"outcome_section_format") % [
		int(round(maxf(float(summary.get("distance_meters", 0.0)), 0.0))),
		segment_name if segment_name != "" else "-",
		_format_time(float(summary.get("survival_time", 0.0))),
		_reason_label(String(summary.get("reason", "unknown"))),
	]
	var highlight := _performance_highlight(summary)
	if highlight != "":
		base = "%s\n%s" % [base, highlight]
	return base


func _format_resource_section(summary: Dictionary) -> String:
	var base := _ui(&"resource_section_format") % [
		int(summary.get("settlement_coins", summary.get("coins", 0))),
		int(summary.get("wallet", 0)),
	]
	var route_loot_line := _format_route_loot(summary)
	if route_loot_line != "":
		base = "%s\n%s" % [base, route_loot_line]
	return base


func _format_progression_section(summary: Dictionary) -> String:
	var gains: Dictionary = summary.get("meta_gains", {}) if summary.get("meta_gains", {}) is Dictionary else {}
	var pilot: Dictionary = summary.get("pilot", {}) if summary.get("pilot", {}) is Dictionary else {}
	var completed_goals := _completed_meta_goal_text(gains)
	if completed_goals == "":
		completed_goals = _format_next_goal_summary(summary)
	var no_skill_format := _ui(&"progression_section_no_skill_format")
	if no_skill_format != "":
		return no_skill_format % [
			int(pilot.get("level", gains.get("pilot_level", 1))),
			int(gains.get("pilot_xp", 0)),
			_format_core_progress_summary(summary),
			_format_ship_mastery_summary(gains),
			completed_goals,
		]
	return _ui(&"progression_section_format") % [
		int(pilot.get("level", gains.get("pilot_level", 1))),
		int(gains.get("pilot_xp", 0)),
		_format_core_progress_summary(summary),
		_format_ship_mastery_summary(gains),
		"-",
		completed_goals,
	]


func _completed_meta_goal_text(gains: Dictionary) -> String:
	var goals: Array = gains.get("meta_goals_completed", []) if gains.get("meta_goals_completed", []) is Array else []
	var parts: Array[String] = []
	for goal in goals:
		if goal is Dictionary:
			var display_name := String(goal.get("display_name", goal.get("id", "")))
			if display_name != "":
				parts.append(_ui(&"completed_meta_goal_format") % display_name)
	return ", ".join(parts)


func _next_action_text(summary: Dictionary) -> String:
	if bool(summary.get("onboarding_hub_guidance_pending", false)):
		var onboarding_text := _ui(&"next_action_onboarding_hub")
		if onboarding_text != "":
			return onboarding_text
	var route_loot: Dictionary = summary.get("route_loot", {}) if summary.get("route_loot", {}) is Dictionary else {}
	var items: Array = route_loot.get("items", []) if route_loot.get("items", []) is Array else []
	if not items.is_empty():
		return _ui(&"next_action_default")
	var gains: Dictionary = summary.get("meta_gains", {}) if summary.get("meta_gains", {}) is Dictionary else {}
	var goals: Array = gains.get("meta_goals_completed", []) if gains.get("meta_goals_completed", []) is Array else []
	if not goals.is_empty():
		return _ui(&"next_action_with_goals")
	return _ui(&"next_action_default")


func _format_route_segment(summary: Dictionary) -> String:
	var route_segment: Dictionary = summary.get("route_segment", {}) if summary.get("route_segment", {}) is Dictionary else {}
	var display_name := String(route_segment.get("display_name", ""))
	if display_name == "":
		return ""
	var format := _ui(&"route_segment_format")
	if format == "":
		return ""
	return format % display_name


func _format_route_loot(summary: Dictionary) -> String:
	var text := _route_loot_items_text(summary)
	if text == "":
		return ""
	var format := _ui(&"route_loot_format")
	if format == "":
		return ""
	return format % text


func _route_loot_items_text(summary: Dictionary) -> String:
	var route_loot: Dictionary = summary.get("route_loot", {}) if summary.get("route_loot", {}) is Dictionary else {}
	var items: Array = route_loot.get("items", []) if route_loot.get("items", []) is Array else []
	if items.is_empty():
		return ""
	var item_format := _ui(&"route_loot_item_format")
	if item_format == "":
		return ""
	var parts: Array[String] = []
	for item in items:
		if not (item is Dictionary):
			continue
		var amount := int(item.get("amount", 0))
		if amount <= 0:
			continue
		var display_name := String(item.get("display_name", item.get("id", "")))
		if display_name == "":
			continue
		parts.append(item_format % [display_name, amount])
	if parts.is_empty():
		return ""
	return ", ".join(parts)


func _toggle_details() -> void:
	if _details_open:
		_close_details()
	else:
		_open_details()


func _refresh_details() -> void:
	if _details_open:
		_open_details(false)
	else:
		_finish_close_details()


func _open_details(play_motion := true) -> void:
	_details_open = true
	if details_label != null:
		details_label.text = _format_details(_current_summary)
		details_label.visible = true
	if details_scroll != null:
		details_scroll.visible = true
		details_scroll.modulate.a = 1.0
		details_scroll.scale = Vector2.ONE
		if play_motion:
			MenuMotion.content_switch(self, details_scroll, menu_motion_config)
	if details_button != null:
		details_button.text = _ui(&"details_button_open_text")


func _close_details() -> void:
	_details_open = false
	if details_button != null:
		details_button.text = _ui(&"details_button_closed_text")
	if details_scroll != null and details_scroll.visible:
		MenuMotion.panel_out(self, details_scroll, menu_motion_config, Callable(self, "_finish_close_details"))
	else:
		_finish_close_details()


func _finish_close_details() -> void:
	if details_label != null:
		details_label.text = ""
		details_label.visible = false
	if details_scroll != null:
		details_scroll.visible = false
		details_scroll.modulate.a = 1.0
		details_scroll.scale = Vector2.ONE


func _play_open_motion(score: int, coins: int) -> void:
	MenuMotion.panel_in(self, panel, menu_motion_config)
	MenuMotion.content_switch(self, result_strip, menu_motion_config)
	MenuMotion.content_switch(self, sections, menu_motion_config)
	MenuMotion.content_switch(self, button_row, menu_motion_config)
	MenuMotion.count_label(self, score_label, 0, maxi(0, score), _ui(&"score_format"), menu_motion_config)
	MenuMotion.count_label(self, coins_label, 0, maxi(0, coins), _ui(&"coins_format"), menu_motion_config)


func _refresh_action_buttons(summary: Dictionary) -> void:
	var force_base := bool(summary.get("onboarding_hub_guidance_pending", false))
	if base_button != null:
		base_button.visible = true
		base_button.disabled = false
	if preparation_button != null:
		preparation_button.visible = not force_base
		preparation_button.disabled = force_base


func _format_details(summary: Dictionary) -> String:
	var stats: Dictionary = summary.get("run_stats", {}) if summary.get("run_stats", {}) is Dictionary else {}
	var upgrades: Array = summary.get("upgrades", []) if summary.get("upgrades", []) is Array else []
	var gains: Dictionary = summary.get("meta_gains", {}) if summary.get("meta_gains", {}) is Dictionary else {}
	var lines: Array[String] = []
	lines.append(_ui(&"details_score_sources_title"))
	lines.append(_ui(&"details_score_fast_slow_format") % [_stat_int(stats, "score_fast_mode"), _stat_int(stats, "score_slow_mode")])
	lines.append(_ui(&"details_score_normal_passive_format") % [_stat_int(stats, "score_normal_mode"), _stat_int(stats, "score_passive")])
	lines.append(_ui(&"details_score_pickup_graze_format") % [
		_stat_int(stats, "score_coin") + _stat_int(stats, "score_time_shard") + _stat_int(stats, "score_heart") + _stat_int(stats, "score_boost_gate") + _stat_int(stats, "score_cargo"),
		_stat_int(stats, "score_graze"),
	])
	lines.append(_ui(&"details_score_destroy_format") % _stat_int(stats, "score_hazard_destroy"))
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
	lines.append(_ui(&"details_cargo_format") % [
		_stat_int(stats, "cargo_collected"),
		_stat_int(stats, "common_cargo_collected"),
		_stat_int(stats, "rare_cargo_collected"),
	])
	lines.append(_ui(&"details_mission_format") % [
		_stat_int(stats, "missions_completed"),
		_stat_int(stats, "mission_reward_coins"),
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
	var progression_lines := _format_progression_detail_lines(summary, gains)
	if not progression_lines.is_empty():
		lines.append("")
		lines.append(_ui(&"details_progression_title"))
		lines.append_array(progression_lines)
	if not upgrades.is_empty():
		lines.append("")
		lines.append(_ui(&"details_upgrades_title"))
		for upgrade in upgrades:
			lines.append(_ui(&"details_upgrade_item_format") % String(upgrade))
	return "\n".join(lines)


func _performance_highlight(summary: Dictionary) -> String:
	var stats: Dictionary = summary.get("run_stats", {}) if summary.get("run_stats", {}) is Dictionary else {}
	var candidates: Array[Dictionary] = []
	if bool(summary.get("new_best_score", false)):
		candidates.append({"weight": 1000.0, "text": _ui(&"highlight_new_record_text")})
	_add_highlight_candidate(candidates, float(stats.get("missions_completed", 0.0)) * 90.0, _highlight_text(&"highlight_mission_format", _stat_int(stats, "missions_completed")))
	_add_highlight_candidate(candidates, float(stats.get("cargo_collected", 0.0)) * 80.0, _highlight_text(&"highlight_cargo_format", _stat_int(stats, "cargo_collected")))
	_add_highlight_candidate(candidates, float(stats.get("burst_hazards_cleared", 0.0)) * 60.0, _highlight_text(&"highlight_burst_format", _stat_int(stats, "burst_hazards_cleared")))
	_add_highlight_candidate(candidates, float(stats.get("grazes_total", 0.0)) * 50.0, _highlight_text(&"highlight_graze_format", _stat_int(stats, "grazes_total")))
	_add_highlight_candidate(candidates, float(stats.get("time_shards_collected", 0.0)) * 40.0, _highlight_text(&"highlight_time_pickup_format", _stat_int(stats, "time_shards_collected")))
	_add_highlight_candidate(candidates, float(stats.get("seconds_fast", 0.0)) * 4.0, _highlight_text(&"highlight_fast_format", _format_time_short(_stat_float(stats, "seconds_fast"))))
	_add_highlight_candidate(candidates, float(summary.get("survival_time", 0.0)) * 2.0, _highlight_text(&"highlight_survival_format", _format_time(float(summary.get("survival_time", 0.0)))))
	if candidates.is_empty():
		return ""
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("weight", 0.0)) > float(b.get("weight", 0.0))
	)
	var text := String(candidates[0].get("text", ""))
	var format := _ui(&"performance_highlight_format")
	return format % text if format != "" and text != "" else text


func _add_highlight_candidate(candidates: Array[Dictionary], weight: float, text: String) -> void:
	if weight <= 0.0 or text == "":
		return
	candidates.append({"weight": weight, "text": text})


func _highlight_text(property: StringName, value: Variant) -> String:
	var format := _ui(property)
	return format % value if format != "" else ""


func _format_meta_gain(summary: Dictionary) -> String:
	var gains: Dictionary = summary.get("meta_gains", {}) if summary.get("meta_gains", {}) is Dictionary else {}
	if gains.is_empty():
		return ""
	var pilot_xp := int(gains.get("pilot_xp", 0))
	var ship_mastery := int(gains.get("ship_mastery", 0))
	var pilot: Dictionary = summary.get("pilot", {}) if summary.get("pilot", {}) is Dictionary else {}
	var pilot_level := int(pilot.get("level", gains.get("pilot_level", 1)))
	var no_skill_format := _ui(&"meta_gain_no_skill_format")
	if no_skill_format != "":
		return no_skill_format % [
			pilot_level,
			pilot_xp,
			ship_mastery,
		]
	var format := _ui(&"meta_gain_format")
	if format == "":
		return ""
	return format % [
		pilot_level,
		pilot_xp,
		ship_mastery,
		0,
	]


func _format_core_progress_summary(summary: Dictionary) -> String:
	var pilot: Dictionary = summary.get("pilot", {}) if summary.get("pilot", {}) is Dictionary else {}
	var current := int(pilot.get("xp", 0)) - int(pilot.get("current_level_xp", 0))
	var target := maxi(1, int(pilot.get("next_level_xp", 1)) - int(pilot.get("current_level_xp", 0)))
	var format := _ui(&"progression_core_progress_format")
	return format % [current, target] if format != "" else "%d/%d" % [current, target]


func _format_ship_mastery_summary(gains: Dictionary) -> String:
	var state: Dictionary = gains.get("ship_mastery_state", {}) if gains.get("ship_mastery_state", {}) is Dictionary else {}
	var gain := int(state.get("gain", gains.get("ship_mastery", 0)))
	if gain <= 0:
		return "-"
	var format := _ui(&"progression_ship_mastery_format")
	if format == "":
		return "%s +%d" % [String(state.get("display_name", "飞船")), gain]
	return format % [
		String(state.get("display_name", "飞船")),
		gain,
		int(state.get("current", 0)),
		int(state.get("target", 100)),
	]


func _format_skill_tree_mastery_summary(gains: Dictionary) -> String:
	var rows: Array = gains.get("skill_tree_mastery_rows", []) if gains.get("skill_tree_mastery_rows", []) is Array else []
	var format := _ui(&"progression_skill_tree_mastery_format")
	var parts: Array[String] = []
	for row in rows:
		if not (row is Dictionary):
			continue
		var gain := int(row.get("gain", 0))
		if gain <= 0:
			continue
		parts.append(format % [String(row.get("display_name", "技能树")), gain] if format != "" else "%s +%d" % [String(row.get("display_name", "技能树")), gain])
	if parts.is_empty():
		var fallback_gain := int(gains.get("skill_tree_mastery", 0))
		if fallback_gain <= 0:
			return "-"
		return format % ["技能树", fallback_gain] if format != "" else "技能树 +%d" % fallback_gain
	return " / ".join(parts)


func _format_next_goal_summary(summary: Dictionary) -> String:
	var goal := _next_goal(summary)
	if goal.is_empty():
		return "-"
	var format := _ui(&"progression_next_goal_format")
	if format == "":
		return String(goal.get("display_name", ""))
	return format % [
		String(goal.get("display_name", "")),
		int(round(float(goal.get("progress", 0.0)))),
		int(ceil(float(goal.get("target", 1.0)))),
	]


func _format_progression_detail_lines(summary: Dictionary, gains: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var pilot: Dictionary = summary.get("pilot", {}) if summary.get("pilot", {}) is Dictionary else {}
	var current := int(pilot.get("xp", 0)) - int(pilot.get("current_level_xp", 0))
	var target := maxi(1, int(pilot.get("next_level_xp", 1)) - int(pilot.get("current_level_xp", 0)))
	var core_format := _ui(&"details_core_xp_format")
	if core_format != "":
		lines.append(core_format % [int(gains.get("pilot_xp", 0)), current, target])
	var ship_state: Dictionary = gains.get("ship_mastery_state", {}) if gains.get("ship_mastery_state", {}) is Dictionary else {}
	var ship_format := _ui(&"details_ship_mastery_format")
	if ship_format != "" and not ship_state.is_empty() and int(ship_state.get("gain", 0)) > 0:
		lines.append(ship_format % [
			String(ship_state.get("display_name", "飞船")),
			int(ship_state.get("gain", 0)),
			int(ship_state.get("current", 0)),
			int(ship_state.get("target", 100)),
		])
	var rows: Array = gains.get("skill_tree_mastery_rows", []) if gains.get("skill_tree_mastery_rows", []) is Array else []
	var tree_format := _ui(&"details_skill_tree_mastery_format")
	if tree_format != "":
		for row in rows:
			if not (row is Dictionary) or int(row.get("gain", 0)) <= 0:
				continue
			lines.append(tree_format % [
				String(row.get("display_name", "技能树")),
				int(row.get("gain", 0)),
				int(row.get("current", 0)),
				int(row.get("target", 100)),
			])
	var goal := _next_goal(summary)
	var goal_format := _ui(&"details_next_goal_format")
	if goal_format != "" and not goal.is_empty():
		lines.append(goal_format % [
			String(goal.get("display_name", "")),
			int(round(float(goal.get("progress", 0.0)))),
			int(ceil(float(goal.get("target", 1.0)))),
		])
	return lines


func _next_goal(summary: Dictionary) -> Dictionary:
	var direct = summary.get("next_goal", {})
	if direct is Dictionary:
		var direct_goal: Dictionary = direct
		if not direct_goal.is_empty():
			return direct_goal
	var gains: Dictionary = summary.get("meta_gains", {}) if summary.get("meta_gains", {}) is Dictionary else {}
	var from_gains = gains.get("next_goal", {})
	if from_gains is Dictionary:
		return from_gains
	return {}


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


func _release_ui_focus() -> void:
	get_viewport().gui_release_focus()
