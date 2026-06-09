class_name HubTerminalMissionBoardPresenter2D
extends "res://scripts/ui/hub_terminal_mode_presenter_2d.gd"


func refresh() -> void:
	host._set_secondary_button_hidden()
	host._mission_states.clear()
	host._goal_states.clear()
	if host.progression != null and host.progression.has_method("get_active_mission_states"):
		for state in host.progression.get_active_mission_states():
			if state is Dictionary:
				host._mission_states.append(state)
	if host.progression != null and host.progression.has_method("get_meta_goal_states"):
		for state in host.progression.get_meta_goal_states():
			if state is Dictionary:
				host._goal_states.append(state)
	host._build_mission_rows()
	host._build_goal_rows()


func add_structured_progress() -> void:
	host._add_meta_goal_meters()


func has_goal_tab() -> bool:
	return true


func shows_next_goal() -> bool:
	return true


func uses_mission_board_selection() -> bool:
	return true


func mode_title() -> String:
	return host._ui(&"mission_board_title")


func focus_template(fallback: String) -> String:
	return host._ui(&"mission_board_focus_body_template", fallback)


func list_title_text(current: String) -> String:
	return host._ui(&"mission_board_task_tab_text", current)


func list_tab_text(current: String) -> String:
	return host._ui(&"mission_board_task_tab_text", current)


func focus_text() -> String:
	var counts = host._meta_goal_counts()
	return host._render_template(host._focus_body_template, {
		"stage_done": counts[0],
		"stage_total": counts[1],
		"challenge_done": counts[2],
		"challenge_total": counts[3],
	})
