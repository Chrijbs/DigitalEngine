class_name HubTerminalDetailSection2D
extends RefCounted

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

var host


func _init(p_host = null) -> void:
	host = p_host


func refresh_selected_detail() -> void:
	if host.selected_detail_title_label == null and host.selected_detail_body_label == null and host.selected_detail_action_button == null:
		return
	var data := {}
	if host._selected_detail_kind == "core":
		data = host._selected_core_detail_data(host._selected_core_summary_state())
	elif host._selected_detail_kind == "mission":
		data = mission_detail_data(host._selected_mission_state())
	elif host._selected_detail_kind == "goal":
		data = goal_detail_data(host._selected_goal_state())
	elif host._selected_detail_kind == "item":
		data = host._selected_item_detail_data(host._selected_item())
	if data.is_empty():
		data = {
			"title": host._ui(&"selected_detail_heading"),
			"status": "",
			"body": host._ui(&"selected_detail_empty_text"),
			"requirements": "",
			"cost": "",
			"action_text": host._ui(&"detail_action_view_only"),
			"action_disabled": true,
		}
	apply_selected_detail_data(data)


func apply_selected_detail_data(data: Dictionary) -> void:
	var signature := "%s|%s|%s|%s|%s|%s" % [
		String(data.get("title", "")),
		String(data.get("status", "")),
		String(data.get("body", "")),
		String(data.get("requirements", "")),
		String(data.get("cost", "")),
		String(data.get("action_text", "")),
	]
	if host.selected_detail_title_label != null:
		host.selected_detail_title_label.text = String(data.get("title", ""))
	if host.selected_detail_status_label != null:
		host.selected_detail_status_label.text = String(data.get("status", ""))
		host.selected_detail_status_label.visible = host.selected_detail_status_label.text != ""
	if host.selected_detail_body_label != null:
		host.selected_detail_body_label.text = String(data.get("body", ""))
	var requirements := String(data.get("requirements", ""))
	if host.selected_detail_requirements_label != null:
		host.selected_detail_requirements_label.text = _detail_field_text(host._ui(&"selected_detail_requirements_title"), requirements)
		host.selected_detail_requirements_label.visible = requirements != ""
	var cost := String(data.get("cost", ""))
	if host.selected_detail_cost_label != null:
		host.selected_detail_cost_label.text = _detail_field_text(host._ui(&"selected_detail_cost_title"), cost)
		host.selected_detail_cost_label.visible = cost != ""
	if host.selected_detail_action_button != null:
		host.selected_detail_action_button.text = String(data.get("action_text", host._ui(&"detail_action_view_only")))
		host.selected_detail_action_button.disabled = bool(data.get("action_disabled", true))
	if signature != host._last_detail_signature:
		host._last_detail_signature = signature
		if host._active and host.selected_detail_panel != null:
			MenuMotion.content_switch(host, host.selected_detail_panel, host.menu_motion_config)


func goal_detail_data(state: Dictionary) -> Dictionary:
	if state.is_empty():
		return {}
	var category := String(state.get("category", "stage"))
	var category_label: String = host._ui(&"challenge_goal_label") if category == "challenge" else host._ui(&"stage_goal_label")
	var completed := bool(state.get("completed", false))
	var locked := not bool(state.get("unlocked", true))
	var status: String = host._ui(&"row_status_complete") if completed else host._ui(&"row_status_locked") if locked else host._ui(&"selected_detail_progress_format") % [float(state.get("progress", 0.0)), float(state.get("target", 1.0))]
	return {
		"title": "[%s] %s" % [category_label, String(state.get("display_name", ""))],
		"status": status,
		"body": String(state.get("description", "")),
		"requirements": format_meta_goal_requirements(state) if locked else "",
		"cost": "",
		"action_text": host._ui(&"detail_action_view_only"),
		"action_disabled": true,
	}


func mission_detail_data(state: Dictionary) -> Dictionary:
	if state.is_empty():
		return {}
	var progress := float(state.get("progress", 0.0))
	var target := maxf(1.0, float(state.get("target", 1.0)))
	return {
		"title": "[%s] %s" % [String(state.get("difficulty_label", "I")), String(state.get("title", ""))],
		"status": host._ui(&"mission_detail_status_format", "进度 %.0f/%.0f") % [progress, target],
		"body": String(state.get("description", "")),
		"requirements": "",
		"cost": host._ui(&"mission_detail_reward_format", "奖励金币 +%d") % int(state.get("reward_coins", 0)),
		"action_text": host._ui(&"detail_action_view_only"),
		"action_disabled": true,
	}


func format_meta_goal_requirements(state: Dictionary) -> String:
	var names: Array = state.get("required_goal_names", []) if state.get("required_goal_names", []) is Array else []
	var parts: Array[String] = []
	for goal_name in names:
		if String(goal_name) != "":
			parts.append(host._ui(&"unlock_goal_format") % String(goal_name))
	return host._ui(&"unlock_requirements_joiner").join(parts) if not parts.is_empty() else host._ui(&"selected_detail_no_requirements_text")


func _detail_field_text(title: String, body: String) -> String:
	if body == "":
		return ""
	if title == "":
		return body
	return "%s\n%s" % [title, body]
