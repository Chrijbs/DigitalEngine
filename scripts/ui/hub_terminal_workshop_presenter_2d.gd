class_name HubTerminalWorkshopPresenter2D
extends "res://scripts/ui/hub_terminal_mode_presenter_2d.gd"


func refresh() -> void:
	host._set_secondary_button_hidden()
	host._items.clear()
	var meta = _meta_content()
	if meta != null:
		host._items.append_array(meta.permanent_upgrades)
	elif host.catalog != null:
		host._items.append_array(host.catalog.permanent_upgrades)
	host._build_item_rows()


func add_structured_progress() -> void:
	var totals = host._permanent_upgrade_totals()
	host._add_progress_meter(host._ui(&"permanent_upgrade_progress_title"), float(totals[0]), float(maxi(1, totals[1])))


func shows_resource_inventory() -> bool:
	return true


func mode_title() -> String:
	return host._ui(&"workshop_title")


func focus_template(fallback: String) -> String:
	return host._ui(&"workshop_focus_body_template", fallback)


func focus_text() -> String:
	var totals = host._permanent_upgrade_totals()
	return host._render_template(host._focus_body_template, {
		"level_total": totals[0],
		"max_total": totals[1],
		"resources": host._resource_inventory_text(),
	})


func item_row_data(item: Resource) -> Dictionary:
	if item == null:
		return {}
	var id = host._resource_id(item)
	var level = host.progression.get_permanent_upgrade_level(id) if host.progression != null else 0
	var max_level = int(host._resource_property(item, &"max_level", 5))
	var status = host._ui(&"row_status_max") if level >= max_level else host._ui(&"facility_progress_format") % [host._display_name(item), level, max_level]
	var value_suffix = String(host._resource_property(item, &"value_suffix", ""))
	var value_text = host._ui(&"permanent_value_compare_format") % [
		host._permanent_value(item, level),
		value_suffix,
		host._permanent_value(item, mini(level + 1, max_level)),
		value_suffix,
	]
	if level >= max_level:
		return {
			"title": host._display_name(item),
			"body": "%s\n%s" % [host._description(item), value_text],
			"status": status,
			"selected": true,
		}
	if not host._shop_item_unlocked(item):
		return host._locked_row_data(item)
	return {
		"title": host._display_name(item),
		"body": "%s\n%s" % [host._description(item), value_text],
		"status": status,
		"cost": host._cost_text(shop_item_cost(item), host._permanent_resource_cost_states(id)),
		"warning": item_disabled(item),
	}


func item_text(item: Resource) -> String:
	if item == null:
		return ""
	var id = host._resource_id(item)
	var level = host.progression.get_permanent_upgrade_level(id) if host.progression != null else 0
	var max_level = int(host._resource_property(item, &"max_level", 5))
	if level >= max_level:
		return host._ui(&"permanent_max_format") % [host._display_name(item), level, max_level, host._description(item)]
	if not host._shop_item_unlocked(item):
		return host._locked_item_text(item)
	var cost_text = host._cost_text(shop_item_cost(item), host._permanent_resource_cost_states(id))
	var format = host._ui(&"permanent_item_resource_format", "%s Lv%d/%d\n%s\nCurrent %.2f%s / Cost %s")
	return format % [
		host._display_name(item),
		level,
		max_level,
		host._description(item),
		host._permanent_value(item, level),
		String(host._resource_property(item, &"value_suffix", "")),
		cost_text,
	]


func item_disabled(item: Resource) -> bool:
	if host.progression == null or item == null:
		return true
	var id = host._resource_id(item)
	return not host.progression.can_purchase_permanent_upgrade(id) if host.progression.has_method("can_purchase_permanent_upgrade") else true


func activate_item(index: int) -> void:
	if index < 0 or index >= host._items.size() or host.progression == null:
		return
	host.progression.purchase_permanent_upgrade(host._resource_id(host._items[index]))
	host._request_refresh()


func selected_item_detail_data(item: Resource) -> Dictionary:
	if item == null:
		return {}
	var id = host._resource_id(item)
	var level = host.progression.get_permanent_upgrade_level(id) if host.progression != null else 0
	var max_level = int(host._resource_property(item, &"max_level", 5))
	var value_suffix = String(host._resource_property(item, &"value_suffix", ""))
	var value_text = host._ui(&"permanent_value_compare_format") % [
		host._permanent_value(item, level),
		value_suffix,
		host._permanent_value(item, mini(level + 1, max_level)),
		value_suffix,
	]
	var unlocked = host._shop_item_unlocked(item)
	var can_upgrade = host.progression != null and host.progression.has_method("can_purchase_permanent_upgrade") and host.progression.can_purchase_permanent_upgrade(id)
	return {
		"title": host._display_name(item),
		"status": host._ui(&"row_status_max") if level >= max_level else host._ui(&"facility_progress_format") % [host._display_name(item), level, max_level],
		"body": "%s\n%s" % [host._description(item), value_text],
		"requirements": host._format_shop_unlock_requirements(item) if not unlocked else "",
		"cost": host._cost_text(shop_item_cost(item), host._permanent_resource_cost_states(id)) if unlocked and level < max_level else "",
		"action_text": host._ui(&"detail_action_locked") if not unlocked else host._ui(&"detail_action_maxed") if level >= max_level else host._ui(&"detail_action_upgrade") if can_upgrade else host._ui(&"detail_action_insufficient"),
		"action_disabled": (not unlocked) or level >= max_level or not can_upgrade,
	}


func shop_item_cost(item: Resource) -> int:
	if host.progression == null or item == null:
		return int(host._resource_property(item, &"price", 0))
	return host.progression.get_permanent_upgrade_purchase_cost(host._resource_id(item))
