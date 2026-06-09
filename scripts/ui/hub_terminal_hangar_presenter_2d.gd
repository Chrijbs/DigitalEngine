class_name HubTerminalHangarPresenter2D
extends "res://scripts/ui/hub_terminal_mode_presenter_2d.gd"


func refresh() -> void:
	host._set_secondary_button_hidden()
	host._items.clear()
	var meta = _meta_content()
	if meta != null:
		host._items.append_array(meta.player_variants)
	elif host.catalog != null:
		host._items.append_array(host.catalog.player_variants)
	host._build_item_rows()


func add_structured_progress() -> void:
	host._add_selected_ship_mastery_meter()


func mode_title() -> String:
	return host._ui(&"hangar_title")


func focus_template(fallback: String) -> String:
	return host._ui(&"hangar_focus_body_template", fallback)


func focus_text() -> String:
	var variant: Resource = host.progression.get_selected_player_variant() if host.progression != null and host.progression.has_method("get_selected_player_variant") else null
	var ship_id = host._resource_id(variant)
	var mastery = host.progression.get_player_variant_mastery(ship_id) if host.progression != null and host.progression.has_method("get_player_variant_mastery") else 0
	return host._render_template(host._focus_body_template, {
		"ship_name": host._selected_ship_name(),
		"ship_mastery": mastery,
		"ship_description": host._description(variant),
	})


func item_row_data(item: Resource) -> Dictionary:
	if item == null:
		return {}
	var id = host._resource_id(item)
	var selected = host.progression != null and String(id) == host.progression.selected_player_variant_id
	var owned = host.progression != null and host.progression.is_player_variant_owned(id)
	if owned:
		return {
			"title": host._display_name(item),
			"body": host._description(item),
			"status": host._ui(&"row_status_selected") if selected else host._ui(&"row_status_owned"),
			"selected": selected,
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
	var selected = host.progression != null and String(id) == host.progression.selected_player_variant_id
	if host.progression != null and host.progression.is_player_variant_owned(id):
		return host._ui(&"selected_ship_format") % [host._ui(&"selected_prefix"), host._display_name(item), host._description(item)] if selected else host._ui(&"owned_ship_format") % [host._display_name(item), host._description(item)]
	if not host._shop_item_unlocked(item):
		return host._locked_item_text(item)
	return host._ui(&"purchasable_item_format") % [host._display_name(item), host._description(item), shop_item_cost(item)]


func item_disabled(item: Resource) -> bool:
	if host.progression == null or item == null:
		return true
	var id = host._resource_id(item)
	if host.progression.is_player_variant_owned(id):
		return false
	return not host._shop_item_unlocked(item) or host.progression.currency < shop_item_cost(item)


func activate_item(index: int) -> void:
	if index < 0 or index >= host._items.size() or host.progression == null:
		return
	var item: Resource = host._items[index]
	var id = host._resource_id(item)
	if host.progression.is_player_variant_owned(id):
		host.progression.select_player_variant(id)
	elif host.progression.purchase_player_variant(id):
		host.progression.select_player_variant(id)
	host._request_refresh()


func selected_item_detail_data(item: Resource) -> Dictionary:
	if item == null:
		return {}
	var id = host._resource_id(item)
	var selected = host.progression != null and String(id) == host.progression.selected_player_variant_id
	var owned = host.progression != null and host.progression.is_player_variant_owned(id)
	var unlocked = host._shop_item_unlocked(item)
	var cost = shop_item_cost(item)
	var can_afford = host.progression != null and host.progression.currency >= cost
	return {
		"title": host._display_name(item),
		"status": host._ui(&"row_status_selected") if selected else host._ui(&"row_status_owned") if owned else host._ui(&"row_status_purchase") if unlocked else host._ui(&"row_status_locked"),
		"body": host._description(item),
		"requirements": host._format_shop_unlock_requirements(item) if not unlocked else "",
		"cost": host._cost_text(cost, []) if unlocked and not owned else "",
		"action_text": host._ui(&"detail_action_locked") if not unlocked else host._ui(&"detail_action_selected_ship") if selected else host._ui(&"detail_action_select_ship") if owned else host._ui(&"detail_action_purchase") if can_afford else host._ui(&"detail_action_insufficient"),
		"action_disabled": (not unlocked) or selected or (not owned and not can_afford),
	}


func shop_item_cost(item: Resource) -> int:
	if host.progression == null or item == null:
		return int(host._resource_property(item, &"price", 0))
	return host.progression.get_player_variant_purchase_cost(host._resource_id(item))
