class_name HubTerminalStructuredSection2D
extends RefCounted

var host


func _init(p_host = null) -> void:
	host = p_host


func refresh_wallet_chips() -> void:
	if not host.show_header_wallet:
		apply_header_wallet_visibility()
		return
	if host.wallet_chips == null:
		if host.currency_label != null:
			host.currency_label.visible = true
		return
	host.wallet_chips.visible = true
	if host.currency_label != null:
		host.currency_label.visible = false
	host._clear_container(host.wallet_chips)
	var coins: int = host.progression.currency if host.progression != null else 0
	var coin_chip: Node = add_resource_chip(host.wallet_chips)
	if coin_chip != null and coin_chip.has_method("set_plain"):
		coin_chip.set_plain(host._ui(&"currency_chip_label"), str(coins), Color(0.98, 0.72, 0.24, 1.0), null, true)
	if host.progression == null or not host.progression.has_method("get_resource_inventory"):
		return
	var inventory: Dictionary = host.progression.get_resource_inventory()
	for material_resource in host._catalog_materials():
		var id: StringName = host._resource_id(material_resource)
		var amount := int(inventory.get(String(id), 0))
		if amount <= 0:
			continue
		var chip: Node = add_resource_chip(host.wallet_chips)
		if chip != null and chip.has_method("set_resource_amount"):
			chip.set_resource_amount(material_resource, amount)
	for id in inventory.keys():
		if host._catalog_has_material_id(String(id)):
			continue
		var amount := int(inventory.get(id, 0))
		if amount <= 0:
			continue
		var chip: Node = add_resource_chip(host.wallet_chips)
		if chip != null and chip.has_method("set_plain"):
			chip.set_plain(String(id), "x%d" % amount)


func apply_header_wallet_visibility() -> void:
	if host.show_header_wallet:
		return
	if host.currency_label != null:
		host.currency_label.visible = false
	if host.wallet_chips != null:
		host._clear_container(host.wallet_chips)
		host.wallet_chips.visible = false


func refresh_widgets() -> void:
	_refresh_resource_inventory_panel()
	_refresh_structured_progress()
	_refresh_structured_costs()


func add_selected_ship_mastery_meter() -> void:
	if host.progression == null:
		return
	var variant: Resource = host.progression.get_selected_player_variant() if host.progression.has_method("get_selected_player_variant") else null
	var ship_id: StringName = host._resource_id(variant)
	var mastery: int = host.progression.get_player_variant_mastery(ship_id) if host.progression.has_method("get_player_variant_mastery") else 0
	var title: String = host._ui(&"ship_mastery_progress_title")
	if host._display_name(variant) != "":
		title = "%s / %s" % [title, host._display_name(variant)]
	add_mastery_meter(title, mastery)


func add_core_progress_meters() -> void:
	var totals: Array = host._permanent_upgrade_totals()
	add_progress_meter(host._ui(&"permanent_upgrade_progress_title"), float(totals[0]), float(maxi(1, totals[1])))
	_add_meta_goal_meters()
	var ship_mastery: int = host._selected_ship_mastery()
	if ship_mastery > 0:
		add_mastery_meter(host._ui(&"ship_mastery_progress_title"), ship_mastery)


func add_mastery_meter(title: String, mastery: int) -> void:
	var state: Dictionary = host.progression.get_mastery_display_state(mastery) if host.progression != null and host.progression.has_method("get_mastery_display_state") else {
		"level": 1,
		"current": mastery,
		"target": maxi(100, mastery),
	}
	var label: String = host._ui(&"mastery_level_title_format") % [title, int(state.get("level", 1))]
	var value_text: String = host._ui(&"mastery_progress_value_format") % [int(state.get("current", 0)), int(state.get("target", 1))]
	add_progress_meter(label, float(state.get("current", 0)), float(maxi(1, int(state.get("target", 1)))), value_text)


func add_resource_chip(parent: Node) -> Node:
	if host.resource_chip_scene == null or parent == null:
		return null
	var chip: Node = host.resource_chip_scene.instantiate()
	if chip == null:
		return null
	parent.add_child(chip)
	return chip


func add_cost_row(title: String, parent: Node = null) -> Node:
	var target: Node = parent if parent != null else host.cost_slots
	if host.cost_row_scene == null or target == null:
		return null
	var row: Node = host.cost_row_scene.instantiate()
	if row == null:
		return null
	row.title_text = title
	target.add_child(row)
	return row


func add_progress_meter(title: String, current: float, target: float, value_text: String = "", completed: bool = false, locked: bool = false) -> Node:
	if host.progress_meter_scene == null or host.progress_slots == null:
		return null
	var meter: Node = host.progress_meter_scene.instantiate()
	if meter == null:
		return null
	host.progress_slots.add_child(meter)
	if meter.has_method("set_progress"):
		meter.set_progress(title, current, target, value_text, completed, locked)
	return meter


func _refresh_resource_inventory_panel() -> void:
	if host.resource_inventory_slot == null:
		return
	host._clear_container(host.resource_inventory_slot)
	if not host._presenter().shows_resource_inventory() or host.progression == null or host.resource_inventory_panel_scene == null:
		host.resource_inventory_slot.visible = false
		return
	var panel: Node = host.resource_inventory_panel_scene.instantiate()
	if panel == null:
		host.resource_inventory_slot.visible = false
		return
	host.resource_inventory_slot.add_child(panel)
	if panel.has_method("set_inventory"):
		panel.set("title_text", host._ui(&"resource_inventory_title"))
		panel.set("empty_text", host._ui(&"resource_inventory_empty_text_structured"))
		panel.set_inventory(host._catalog_materials(), host.progression.get_resource_inventory() if host.progression.has_method("get_resource_inventory") else {})
	host.resource_inventory_slot.visible = true


func _refresh_structured_progress() -> void:
	if host.progress_slots == null:
		return
	host._clear_container(host.progress_slots)
	if host.progression == null:
		host.progress_slots.visible = false
		return
	var pilot: Dictionary = host.progression.get_pilot_level_state() if host.progression.has_method("get_pilot_level_state") else {}
	if not pilot.is_empty():
		add_progress_meter(
			host._ui(&"pilot_progress_title"),
			float(pilot.get("xp", 0)),
			float(maxi(1, int(pilot.get("next_level_xp", 1)))),
			"%d/%d" % [int(pilot.get("xp", 0)), int(pilot.get("next_level_xp", 1))]
		)
	host._presenter().add_structured_progress()
	host.progress_slots.visible = host.progress_slots.get_child_count() > 0


func _refresh_structured_costs() -> void:
	if host.cost_slots == null:
		return
	host._clear_container(host.cost_slots)
	if host.progression == null:
		host.cost_slots.visible = false
		if host.cost_divider != null:
			host.cost_divider.visible = false
		return
	host._presenter().add_structured_costs()
	host.cost_slots.visible = host.cost_slots.get_child_count() > 0
	if host.cost_divider != null:
		host.cost_divider.visible = host.cost_slots.visible


func _add_meta_goal_meters() -> void:
	var shown := 0
	for state in host._goal_states:
		if shown >= 4:
			break
		if not (state is Dictionary):
			continue
		var completed := bool(state.get("completed", false))
		var locked := not bool(state.get("unlocked", true))
		if completed and shown > 0:
			continue
		var title := String(state.get("display_name", ""))
		add_progress_meter(
			title,
			float(state.get("progress", 0.0)),
			float(maxf(1.0, float(state.get("target", 1.0)))),
			"%d/%d" % [int(round(float(state.get("progress", 0.0)))), int(round(float(state.get("target", 1.0))))],
			completed,
			locked
		)
		shown += 1
