class_name HubTerminalFacilitySection2D
extends RefCounted

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

var host


func _init(p_host = null) -> void:
	host = p_host


func has_next_cost(state: Dictionary) -> bool:
	if state.is_empty():
		return false
	if not bool(state.get("unlocked", false)):
		return false
	return int(state.get("level", 0)) < int(state.get("max_level", 0))


func refresh() -> void:
	var state := facility_state(host.facility_id)
	if state.is_empty():
		if host.facility_tab_button != null:
			host.facility_tab_button.visible = false
		if host.facility_upgrade_page != null:
			host.facility_upgrade_page.visible = false
		if host.facility_button != null:
			host.facility_button.visible = false
		if host._active_left_tab == "facility":
			host._set_left_tab("list")
		return
	if host.facility_tab_button != null:
		host.facility_tab_button.visible = true
	_apply_page_state(state)


func buy() -> void:
	if host.progression == null or host.facility_id == &"":
		return
	if host.facility_button != null and host.facility_button.disabled:
		MenuMotion.invalid_pulse(host, host.facility_button, host.menu_motion_config)
		return
	MenuMotion.success_pulse(host, host.facility_button, host.menu_motion_config)
	host.progression.purchase_facility_level(host.facility_id)
	host._request_refresh()


func facility_state(id: StringName) -> Dictionary:
	if host.progression == null or id == &"" or not host.progression.has_method("get_facility_states"):
		return {}
	for state in host.progression.get_facility_states():
		if state is Dictionary and StringName(String(state.get("id", ""))) == id:
			return state
	return {}


func disabled(state: Dictionary) -> bool:
	if state.is_empty():
		return true
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	if level >= max_level:
		return true
	if host.progression == null:
		return true
	if host.progression.has_method("can_purchase_facility_level"):
		return not host.progression.can_purchase_facility_level(StringName(String(state.get("id", ""))))
	return not bool(state.get("unlocked", false)) or int(state.get("next_cost", 0)) > int(host.progression.currency)


func _apply_page_state(state: Dictionary) -> void:
	var title := String(state.get("display_name", ""))
	if host.facility_title_label != null:
		host.facility_title_label.text = host._ui(&"facility_upgrade_title", "设施升级")
	if host.facility_level_label != null:
		host.facility_level_label.text = _level_text(state)
	if host.facility_description_label != null:
		host.facility_description_label.text = "%s\n%s" % [host._ui(&"facility_description_title", title), String(state.get("description", ""))]
	if host.facility_effect_label != null:
		host.facility_effect_label.text = "%s\n%s" % [host._ui(&"facility_effect_title"), _effect_text(state)]
	_refresh_cost_rows(state)
	if host.facility_button != null:
		host.facility_button.visible = true
		host.facility_button.disabled = disabled(state)
		if not bool(state.get("unlocked", false)):
			host.facility_button.text = host._ui(&"detail_action_locked")
		elif int(state.get("level", 0)) >= int(state.get("max_level", 0)):
			host.facility_button.text = host._ui(&"facility_max_level_text", host._ui(&"detail_action_maxed"))
		else:
			host.facility_button.text = host._ui(&"facility_button_text", host.facility_button.text)


func _refresh_cost_rows(state: Dictionary) -> void:
	if host.facility_cost_slots == null:
		return
	host._clear_container(host.facility_cost_slots)
	var show_costs := has_next_cost(state)
	if show_costs:
		var row = host._add_cost_row(host._ui(&"facility_cost_title"), host.facility_cost_slots)
		if row != null and row.has_method("set_costs"):
			var coin_cost := int(state.get("next_cost", 0))
			var resource_costs: Array = state.get("next_resource_costs", []) if state.get("next_resource_costs", []) is Array else []
			row.set_costs(coin_cost, resource_costs, host.progression != null and host.progression.currency >= coin_cost)
	host.facility_cost_slots.visible = show_costs
	if host.facility_cost_title_label != null:
		host.facility_cost_title_label.visible = show_costs


func _level_text(state: Dictionary) -> String:
	var title := String(state.get("display_name", ""))
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	if not bool(state.get("unlocked", false)):
		return host._ui(&"facility_locked_label_format", "%s / 核心 Lv%d 解锁") % [title, int(state.get("unlock_pilot_level", 1))]
	return host._ui(&"facility_level_format", "%s Lv%d/%d") % [title, level, max_level]


func _effect_text(state: Dictionary) -> String:
	var effects: Dictionary = state.get("effects", {}) if state.get("effects", {}) is Dictionary else {}
	if effects.is_empty():
		return host._ui(&"facility_no_effect_text")
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", level))
	var next_level := mini(level + 1, max_level)
	var lines: Array[String] = []
	for key in effects.keys():
		var current_value = _effect_value_at(effects[key], level)
		var next_value = _effect_value_at(effects[key], next_level)
		lines.append(host._ui(&"facility_effect_line_format", "%s  %s -> %s") % [
			_effect_name(String(key)),
			_format_effect_value(String(key), current_value),
			_format_effect_value(String(key), next_value),
		])
	return "\n".join(lines)


func _effect_value_at(value: Variant, level: int) -> Variant:
	if value is Array:
		if value.is_empty():
			return 0
		return value[clampi(level, 0, value.size() - 1)]
	return value


func _effect_name(key: String) -> String:
	var names = host.ui_text.get(&"facility_effect_names") if host.ui_text != null else {}
	if names is Dictionary and names.has(key):
		return String(names[key])
	return key


func _format_effect_value(key: String, value: Variant) -> String:
	var types = host.ui_text.get(&"facility_effect_value_types") if host.ui_text != null else {}
	var value_type := String(types.get(key, "")) if types is Dictionary else ""
	match value_type:
		"percent":
			return host._ui(&"facility_effect_percent_format", "%.0f%%") % (float(value) * 100.0)
		"multiplier":
			return host._ui(&"facility_effect_multiplier_format", "%.2fx") % float(value)
		"integer":
			return host._ui(&"facility_effect_integer_format", "%d") % int(round(float(value)))
	return host._ui(&"facility_effect_plain_format", "%s") % str(value)
