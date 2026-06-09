class_name HubTerminalCorePresenter2D
extends "res://scripts/ui/hub_terminal_mode_presenter_2d.gd"


func refresh() -> void:
	host._set_secondary_button_hidden()
	host._items.clear()
	host._mission_states.clear()
	host._goal_states.clear()
	if host.progression != null and host.progression.has_method("get_meta_goal_states"):
		for state in host.progression.get_meta_goal_states():
			if state is Dictionary:
				host._goal_states.append(state)
	host._build_core_summary_rows()


func add_structured_progress() -> void:
	host._add_core_progress_meters()


func shows_resource_inventory() -> bool:
	return true


func shows_next_goal() -> bool:
	return true


func uses_core_summary() -> bool:
	return true


func mode_title() -> String:
	return host._ui(&"core_title")


func focus_template(fallback: String) -> String:
	return host._ui(&"core_focus_body_template", fallback)


func list_title_text(current: String) -> String:
	return host._ui(&"core_list_title", current)


func list_tab_text(current: String) -> String:
	return host._ui(&"core_list_tab_text", current)


func focus_text() -> String:
	var core: Dictionary = host.progression.get_hub_core_state() if host.progression != null and host.progression.has_method("get_hub_core_state") else {}
	var counts = host._meta_goal_counts()
	var upgrade_totals = host._permanent_upgrade_totals()
	return host._render_template(host._focus_body_template, {
		"level": int(core.get("level", 1)),
		"current": int(core.get("current", 0)),
		"target": int(core.get("target", 1)),
		"stage_done": counts[0],
		"stage_total": counts[1],
		"challenge_done": counts[2],
		"challenge_total": counts[3],
		"facility_level_total": upgrade_totals[0],
		"facility_max_total": upgrade_totals[1],
		"resources": host._resource_inventory_text(),
	})


func core_summary_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var core: Dictionary = host.progression.get_hub_core_state() if host.progression != null and host.progression.has_method("get_hub_core_state") else {}
	var counts = host._meta_goal_counts()
	var upgrade_totals = host._permanent_upgrade_totals()
	rows.append({
		"title": host._ui(&"core_pilot_row_title"),
		"body": host._ui(&"core_pilot_row_body_format") % [int(core.get("current", 0)), int(core.get("target", 1))],
		"status": host._ui(&"core_pilot_row_status_format") % int(core.get("level", 1)),
	})
	rows.append({
		"title": host._ui(&"core_goal_row_title"),
		"body": host._ui(&"core_goal_row_body_format") % [counts[0], counts[1], counts[2], counts[3]],
		"status": _core_next_goal_status(core),
	})
	rows.append({
		"title": host._ui(&"core_facility_row_title"),
		"body": host._ui(&"core_facility_row_body_format") % [upgrade_totals[0], upgrade_totals[1]],
		"status": host._ui(&"core_facility_row_status"),
	})
	rows.append({
		"title": host._ui(&"core_resource_row_title"),
		"body": host._resource_inventory_text(),
		"status": host._ui(&"core_resource_row_status"),
	})
	rows.append({
		"title": host._ui(&"core_loadout_row_title"),
		"body": host._ui(&"core_loadout_row_body_format") % [host._selected_ship_name(), host._equipped_tree_ids.size(), host.progression.get_skill_tree_slot_count() if host.progression != null else 0],
		"status": host._ui(&"core_loadout_row_status_format") % [host._selected_ship_mastery(), host._equipped_skill_tree_mastery_total()],
	})
	return rows


func selected_core_detail_data(state: Dictionary) -> Dictionary:
	if state.is_empty():
		return {}
	return {
		"title": String(state.get("title", "")),
		"status": String(state.get("status", "")),
		"body": String(state.get("detail", state.get("body", ""))),
		"requirements": "",
		"cost": "",
		"action_text": host._ui(&"detail_action_view_only"),
		"action_disabled": true,
	}


func _core_next_goal_status(core: Dictionary) -> String:
	var next_goal_value = core.get("next_goal", {})
	var next_goal: Dictionary = next_goal_value if next_goal_value is Dictionary else {}
	if next_goal.is_empty():
		return host._ui(&"core_goal_row_complete_status")
	return host._ui(&"core_goal_row_status_format") % [
		String(next_goal.get("display_name", "")),
		int(round(float(next_goal.get("progress", 0.0)))),
		int(ceil(float(next_goal.get("target", 1.0)))),
	]
