class_name HubTerminalListSection2D
extends RefCounted

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

var host


func _init(p_host = null) -> void:
	host = p_host


func build_item_rows() -> void:
	if host.list == null:
		return
	ensure_selected_item()
	clear_dynamic_rows()
	for i in range(host._items.size()):
		var button: Button = add_row("Item%d" % i)
		if button == null:
			continue
		var item: Resource = host._items[i]
		configure_item_row(button, item)
		button.disabled = false
		button.pressed.connect(Callable(self, "select_item").bind(i))
		MenuMotion.row_enter(host, button, host.menu_motion_config, i)
	refresh_empty_state(host._items.is_empty())


func build_goal_rows() -> void:
	if host.goal_list == null:
		return
	ensure_selected_goal()
	clear_dynamic_rows(host.goal_list, host.goal_empty_label)
	for i in range(host._goal_states.size()):
		var button: Button = add_row("Goal%d" % i, host.goal_list)
		if button == null:
			continue
		configure_goal_row(button, host._goal_states[i])
		button.disabled = false
		button.pressed.connect(Callable(self, "select_goal").bind(i))
		MenuMotion.row_enter(host, button, host.menu_motion_config, i)
	refresh_empty_state(host._goal_states.is_empty(), host.goal_empty_label)


func build_mission_rows() -> void:
	if host.list == null:
		return
	ensure_selected_mission()
	clear_dynamic_rows()
	for i in range(host._mission_states.size()):
		var button: Button = add_row("Mission%d" % i)
		if button == null:
			continue
		configure_mission_row(button, host._mission_states[i])
		button.disabled = false
		button.pressed.connect(Callable(self, "select_mission").bind(i))
		MenuMotion.row_enter(host, button, host.menu_motion_config, i)
	refresh_empty_state(host._mission_states.is_empty())


func ensure_selected_item() -> void:
	if host._items.is_empty():
		host._selected_item_id = &""
		if not host._presenter().uses_mission_board_selection():
			host._selected_detail_kind = ""
		return
	for item in host._items:
		if host._resource_id(item) == host._selected_item_id:
			host._selected_detail_kind = "item"
			return
	host._selected_item_id = host._resource_id(host._items[0])
	host._selected_detail_kind = "item"


func ensure_selected_goal() -> void:
	var should_activate: bool = bool(host._presenter().uses_mission_board_selection()) and (host._active_left_tab == host.LEFT_TAB_GOALS or host._selected_detail_kind == "")
	if host._goal_states.is_empty():
		host._selected_goal_id = &""
		if host._presenter().uses_mission_board_selection() and host._selected_detail_kind == "goal":
			host._selected_detail_kind = ""
		return
	for state in host._goal_states:
		if StringName(String(state.get("id", ""))) == host._selected_goal_id:
			if should_activate:
				host._selected_detail_kind = "goal"
			return
	host._selected_goal_id = StringName(String(host._goal_states[0].get("id", "")))
	if should_activate:
		host._selected_detail_kind = "goal"


func ensure_selected_mission() -> void:
	var should_activate: bool = bool(host._presenter().uses_mission_board_selection()) and (host._active_left_tab == host.LEFT_TAB_LIST or host._selected_detail_kind == "")
	if host._mission_states.is_empty():
		host._selected_mission_id = &""
		if host._presenter().uses_mission_board_selection() and host._selected_detail_kind == "mission":
			host._selected_detail_kind = ""
		return
	for state in host._mission_states:
		if StringName(String(state.get("id", ""))) == host._selected_mission_id:
			if should_activate:
				host._selected_detail_kind = "mission"
			return
	host._selected_mission_id = StringName(String(host._mission_states[0].get("id", "")))
	if should_activate:
		host._selected_detail_kind = "mission"


func select_item(index: int) -> void:
	if index < 0 or index >= host._items.size():
		return
	host._selected_item_id = host._resource_id(host._items[index])
	host._selected_detail_kind = "item"
	refresh_row_selection_styles()
	host._refresh_selected_detail()


func select_core_summary(index: int) -> void:
	if index < 0 or index >= host._core_summary_states.size():
		return
	host._selected_core_summary_index = index
	host._selected_detail_kind = "core"
	var button: Button = null
	if host.list != null:
		button = host.list.get_node_or_null("Core%d" % index) as Button
	if button != null:
		button.button_pressed = false
		if button.has_method("set_momentary_mode"):
			button.set_momentary_mode()
	host._refresh_selected_detail()


func select_goal(index: int) -> void:
	if index < 0 or index >= host._goal_states.size():
		return
	host._selected_goal_id = StringName(String(host._goal_states[index].get("id", "")))
	host._selected_detail_kind = "goal"
	refresh_row_selection_styles()
	host._refresh_selected_detail()


func select_mission(index: int) -> void:
	if index < 0 or index >= host._mission_states.size():
		return
	host._selected_mission_id = StringName(String(host._mission_states[index].get("id", "")))
	host._selected_detail_kind = "mission"
	refresh_row_selection_styles()
	host._refresh_selected_detail()


func add_row(row_name: String, parent: VBoxContainer = null) -> Button:
	if host.row_button_scene == null:
		push_error("HubTerminalScreen2D: missing row button scene.")
		return null
	var button: Button = host.row_button_scene.instantiate() as Button
	if button == null:
		push_error("HubTerminalScreen2D: row button scene root must be Button.")
		return null
	button.name = row_name
	button.text = ""
	var target: VBoxContainer = parent if parent != null else host.list
	if target == null:
		button.queue_free()
		return null
	target.add_child(button)
	return button


func configure_item_row(button: Button, item: Resource) -> void:
	if button == null:
		return
	if not button.has_method("set_row"):
		button.text = item_text(item)
		return
	var data: Dictionary = item_row_data(item)
	var active_selected: bool = host._selected_detail_kind == "item" and host._resource_id(item) == host._selected_item_id
	button.set_row(
		String(data.get("title", "")),
		String(data.get("body", "")),
		String(data.get("status", "")),
		String(data.get("cost", "")),
		bool(data.get("selected", false)),
		bool(data.get("locked", false)),
		bool(data.get("warning", false)),
		active_selected
	)


func configure_goal_row(button: Button, state: Dictionary) -> void:
	if button == null:
		return
	if not button.has_method("set_row"):
		button.text = meta_goal_text(state)
		return
	var category: String = String(state.get("category", "stage"))
	var category_label: String = host._ui(&"challenge_goal_label") if category == "challenge" else host._ui(&"stage_goal_label")
	var title: String = "[%s] %s" % [category_label, String(state.get("display_name", ""))]
	var body: String = String(state.get("description", ""))
	var completed: bool = bool(state.get("completed", false))
	var locked: bool = not bool(state.get("unlocked", true))
	var status: String = host._ui(&"row_status_complete") if completed else host._ui(&"row_status_locked") if locked else host._ui(&"row_status_active")
	if not completed and not locked:
		status = host._ui(&"meta_goal_progress_status_format") % [float(state.get("progress", 0.0)), float(state.get("target", 1.0))]
	var active_selected: bool = host._selected_detail_kind == "goal" and StringName(String(state.get("id", ""))) == host._selected_goal_id
	button.set_row(title, body, status, "", completed, locked, false, active_selected)


func configure_mission_row(button: Button, state: Dictionary) -> void:
	if button == null:
		return
	if not button.has_method("set_row"):
		button.text = mission_text(state)
		return
	var title: String = "[%s] %s" % [String(state.get("difficulty_label", "I")), String(state.get("title", ""))]
	var body: String = String(state.get("description", ""))
	var progress: float = float(state.get("progress", 0.0))
	var target: float = maxf(1.0, float(state.get("target", 1.0)))
	var status: String = host._ui(&"mission_progress_status_format", "%.0f/%.0f  +%d") % [
		progress,
		target,
		int(state.get("reward_coins", 0)),
	]
	var active_selected: bool = host._selected_detail_kind == "mission" and StringName(String(state.get("id", ""))) == host._selected_mission_id
	button.set_row(title, body, status, "", false, false, false, active_selected)


func refresh_row_selection_styles() -> void:
	match host._selected_detail_kind:
		"item":
			if host.list == null:
				return
			for i in range(host._items.size()):
				var button: Button = host.list.get_node_or_null("Item%d" % i) as Button
				if button != null:
					configure_item_row(button, host._items[i])
		"mission":
			if host.list == null:
				return
			for i in range(host._mission_states.size()):
				var button: Button = host.list.get_node_or_null("Mission%d" % i) as Button
				if button != null:
					configure_mission_row(button, host._mission_states[i])
		"goal":
			if host.goal_list == null:
				return
			for i in range(host._goal_states.size()):
				var button: Button = host.goal_list.get_node_or_null("Goal%d" % i) as Button
				if button != null:
					configure_goal_row(button, host._goal_states[i])


func item_row_data(item: Resource) -> Dictionary:
	return host._presenter().item_row_data(item)


func locked_row_data(item: Resource) -> Dictionary:
	return {
		"title": host._display_name(item),
		"body": "%s\n%s" % [host._description(item), host._format_shop_unlock_requirements(item)],
		"status": host._ui(&"row_status_locked"),
		"locked": true,
	}


func clear_dynamic_rows(container: VBoxContainer = null, keep_empty_label: Label = null) -> void:
	var target: VBoxContainer = container if container != null else host.list
	var empty: Label = keep_empty_label if keep_empty_label != null else host.empty_label
	if target == null:
		return
	for child in target.get_children():
		if child == empty:
			continue
		target.remove_child(child)
		child.queue_free()


func refresh_empty_state(empty: bool, target_label: Label = null) -> void:
	var label: Label = target_label if target_label != null else host.empty_label
	if label == null:
		return
	label.text = host._ui(&"empty_text")
	label.visible = empty


func item_text(item: Resource) -> String:
	return host._presenter().item_text(item)


func item_disabled(item: Resource) -> bool:
	return host._presenter().item_disabled(item)


func activate_item(index: int) -> void:
	host._presenter().activate_item(index)


func activate_selected_detail() -> void:
	if host._selected_detail_kind != "item":
		return
	var index: int = selected_item_index()
	if index < 0:
		return
	if host.selected_detail_action_button != null and host.selected_detail_action_button.disabled:
		MenuMotion.invalid_pulse(host, host.selected_detail_panel if host.selected_detail_panel != null else host.selected_detail_action_button, host.menu_motion_config)
		return
	MenuMotion.button_press(host, host.selected_detail_action_button, host.menu_motion_config)
	activate_item(index)


func selected_item_index() -> int:
	for i in range(host._items.size()):
		if host._resource_id(host._items[i]) == host._selected_item_id:
			return i
	return -1


func selected_item() -> Resource:
	var index: int = selected_item_index()
	if index >= 0:
		return host._items[index]
	return null


func selected_goal_state() -> Dictionary:
	for state in host._goal_states:
		if state is Dictionary and StringName(String(state.get("id", ""))) == host._selected_goal_id:
			return state
	return {}


func selected_mission_state() -> Dictionary:
	for state in host._mission_states:
		if state is Dictionary and StringName(String(state.get("id", ""))) == host._selected_mission_id:
			return state
	return {}


func meta_goal_text(state: Dictionary) -> String:
	var category: String = String(state.get("category", "stage"))
	var category_label: String = host._ui(&"challenge_goal_label") if category == "challenge" else host._ui(&"stage_goal_label")
	var title: String = String(state.get("display_name", ""))
	var description: String = String(state.get("description", ""))
	if not bool(state.get("unlocked", true)):
		return host._ui(&"meta_goal_locked_format") % [category_label, title, description]
	if bool(state.get("completed", false)):
		return host._ui(&"meta_goal_completed_format") % [category_label, title, description]
	return host._ui(&"meta_goal_item_format") % [
		category_label,
		title,
		description,
		float(state.get("progress", 0.0)),
		float(state.get("target", 1.0)),
	]


func mission_text(state: Dictionary) -> String:
	return "%s\n%s\n%s" % [
		String(state.get("title", "")),
		String(state.get("description", "")),
		host._ui(&"mission_progress_status_format", "%.0f/%.0f  +%d") % [
			float(state.get("progress", 0.0)),
			float(state.get("target", 1.0)),
			int(state.get("reward_coins", 0)),
		],
	]
