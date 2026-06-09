class_name HubTerminalSkillTerminalPresenter2D
extends "res://scripts/ui/hub_terminal_mode_presenter_2d.gd"


func refresh() -> void:
	host._items.clear()
	var meta = _meta_content()
	if meta != null:
		host._items.append_array(meta.skill_trees)
	elif host.catalog != null:
		host._items.append_array(host.catalog.skill_trees)
	host._refresh_skill_slot_button()
	host._build_item_rows()


func add_structured_progress() -> void:
	host._add_equipped_skill_tree_meters()


func add_structured_costs() -> void:
	if host.progression == null:
		return
	var next_slot = host.progression.get_skill_tree_slot_count() + 1
	if next_slot > host.progression.get_max_skill_tree_slots():
		return
	var slot_cost = host.progression.get_next_skill_tree_slot_cost()
	var slot_row = host._add_cost_row(host._ui(&"skill_slot_cost_title"), host.cost_slots)
	if slot_row != null and slot_row.has_method("set_costs"):
		slot_row.set_costs(slot_cost, [], host.progression.currency >= slot_cost)


func mode_title() -> String:
	return host._ui(&"skill_terminal_title")


func focus_template(fallback: String) -> String:
	return host._ui(&"skill_terminal_focus_body_template", fallback)


func focus_text() -> String:
	return host._render_template(host._focus_body_template, {
		"tree_names": host._equipped_tree_names_text(),
		"tree_count": host._equipped_tree_ids.size(),
		"slot_count": host.progression.get_skill_tree_slot_count() if host.progression != null else 0,
		"tree_mastery": host._equipped_skill_tree_mastery_total(),
	})


func item_row_data(item: Resource) -> Dictionary:
	if item == null:
		return {}
	var id = host._resource_id(item)
	var equipped = host._equipped_tree_ids.has(String(id))
	var unlocked = host.progression != null and host.progression.is_skill_tree_unlocked(id)
	if unlocked:
		return {
			"title": host._display_name(item),
			"body": host._description(item),
			"status": host._ui(&"row_status_equipped") if equipped else host._ui(&"row_status_unlocked"),
			"selected": equipped,
		}
	if not host._shop_item_unlocked(item):
		return host._locked_row_data(item)
	var cost = shop_item_cost(item)
	return {
		"title": host._display_name(item),
		"body": host._description(item),
		"status": host._ui(&"row_status_purchase"),
		"cost": host._cost_text(cost, []),
		"warning": host.progression == null or host.progression.currency < cost,
	}


func item_text(item: Resource) -> String:
	if item == null:
		return ""
	var id = host._resource_id(item)
	var equipped = host._equipped_tree_ids.has(String(id))
	if host.progression != null and host.progression.is_skill_tree_unlocked(id):
		return host._ui(&"equipped_skill_format") % [host._ui(&"selected_prefix") if equipped else "", host._display_name(item), host._description(item)] if equipped else host._ui(&"unlocked_skill_format") % [host._display_name(item), host._description(item)]
	if not host._shop_item_unlocked(item):
		return host._locked_item_text(item)
	return host._ui(&"purchasable_item_format") % [host._display_name(item), host._description(item), shop_item_cost(item)]


func item_disabled(item: Resource) -> bool:
	if host.progression == null or item == null:
		return true
	var id = host._resource_id(item)
	if host.progression.is_skill_tree_unlocked(id):
		return false
	return not host._shop_item_unlocked(item) or host.progression.currency < shop_item_cost(item)


func activate_item(index: int) -> void:
	if index < 0 or index >= host._items.size() or host.progression == null:
		return
	var item: Resource = host._items[index]
	var id = host._resource_id(item)
	if host.progression.is_skill_tree_unlocked(id):
		host._toggle_skill_tree(id)
	elif host.progression.purchase_skill_tree(id):
		host._equip_skill_tree_if_possible(id)
	host._request_refresh()


func selected_item_detail_data(item: Resource) -> Dictionary:
	if item == null:
		return {}
	var id = host._resource_id(item)
	var equipped = host._equipped_tree_ids.has(String(id))
	var unlocked = host.progression != null and host.progression.is_skill_tree_unlocked(id)
	var shop_unlocked = host._shop_item_unlocked(item)
	var cost = shop_item_cost(item)
	var can_afford = host.progression != null and host.progression.currency >= cost
	var action_text = host._ui(&"detail_action_locked")
	var action_disabled = true
	if not shop_unlocked:
		action_text = host._ui(&"detail_action_locked")
	elif unlocked:
		if equipped:
			action_text = host._ui(&"detail_action_unequip")
			action_disabled = false
		elif host.progression != null and host._equipped_tree_ids.size() < host.progression.get_skill_tree_slot_count():
			action_text = host._ui(&"detail_action_equip")
			action_disabled = false
		else:
			action_text = host._ui(&"detail_action_slot_full")
	else:
		action_text = host._ui(&"detail_action_purchase") if can_afford else host._ui(&"detail_action_insufficient")
		action_disabled = not can_afford
	return {
		"title": host._display_name(item),
		"status": host._ui(&"row_status_equipped") if equipped else host._ui(&"row_status_unlocked") if unlocked else host._ui(&"row_status_purchase") if shop_unlocked else host._ui(&"row_status_locked"),
		"body": host._description(item),
		"requirements": host._format_shop_unlock_requirements(item) if not shop_unlocked else "",
		"cost": host._cost_text(cost, []) if shop_unlocked and not unlocked else "",
		"action_text": action_text,
		"action_disabled": action_disabled,
	}


func shop_item_cost(item: Resource) -> int:
	if host.progression == null or item == null:
		return int(host._resource_property(item, &"price", 0))
	return host.progression.get_skill_tree_purchase_cost(host._resource_id(item))
