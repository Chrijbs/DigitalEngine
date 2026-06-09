class_name PreparationScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export var ui_text: Resource = preload("res://data/ui/preparation_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")
@export var ship_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_ship_button_2d.tscn")
@export var skill_tree_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_skill_tree_button_2d.tscn")
@export var shop_row_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_shop_row_button_2d.tscn")
@export_file("*.tscn") var main_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"
@export_file("*.tscn") var hub_scene_path := "res://scenes/meta/base_hub_2d.tscn"
@export var main_panel_path: NodePath = ^"SafeArea/Panel"
@export var action_panel_path: NodePath = ^"SafeArea/Panel/Root/VBox/Body/ActionPanel"
@export var shop_panel_path: NodePath = ^"ShopOverlay/Center/Panel"

const TEXT_BINDINGS := [
	["SafeArea/Panel/Root/VBox/Header/Title", "screen_title"],
	["SafeArea/Panel/Root/VBox/Header/BackButton", "back_button_text"],
	["SafeArea/Panel/Root/VBox/Body/ShipPanel/Margin/VBox/Title", "ship_panel_title"],
	["SafeArea/Panel/Root/VBox/Body/ShipPanel/Margin/VBox/Hint", "ship_panel_hint"],
	["SafeArea/Panel/Root/VBox/Body/ShipPanel/Margin/VBox/ShipScroll/ShipList/EmptyLabel", "empty_text"],
	["SafeArea/Panel/Root/VBox/Body/TreePanel/Margin/VBox/Title", "tree_panel_title"],
	["SafeArea/Panel/Root/VBox/Body/TreePanel/Margin/VBox/Hint", "tree_panel_hint"],
	["SafeArea/Panel/Root/VBox/Body/TreePanel/Margin/VBox/TreeScroll/TreeList/EmptyLabel", "empty_text"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/Title", "loadout_panel_title"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StateCard/Margin/VBox/StateTitle", "base_card_title"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/HubButton", "hub_button_text"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/ShopButton", "shop_button_text"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StartButton", "start_button_text"],
	["ShopOverlay/Center/Panel/Margin/VBox/TabRow/ShipTab", "shop_tab_ship_text"],
	["ShopOverlay/Center/Panel/Margin/VBox/TabRow/TreeTab", "shop_tab_tree_text"],
	["ShopOverlay/Center/Panel/Margin/VBox/TabRow/PermanentTab", "shop_tab_permanent_text"],
	["ShopOverlay/Center/Panel/Margin/VBox/ShopScroll/ShopList/EmptyLabel", "empty_text"],
	["ShopOverlay/Center/Panel/Margin/VBox/ButtonRow/CloseButton", "close_button_text"],
]

@onready var progression: Node = $ProgressionRepository
@onready var main_panel: Control = get_node_or_null(main_panel_path) as Control
@onready var action_panel: Control = get_node_or_null(action_panel_path) as Control
@onready var shop_panel: Control = get_node_or_null(shop_panel_path) as Control
@onready var coin_label: Label = $SafeArea/Panel/Root/VBox/Header/CoinLabel
@onready var selected_ship_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/SelectedShipLabel
@onready var selected_trees_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/SelectedTreesLabel
@onready var meta_hub_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StateCard/Margin/VBox/MetaHubLabel
@onready var hub_button: Button = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/HubButton
@onready var shop_button: Button = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/ShopButton
@onready var start_button: Button = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StartButton
@onready var back_button: Button = $SafeArea/Panel/Root/VBox/Header/BackButton
@onready var ship_list: VBoxContainer = $SafeArea/Panel/Root/VBox/Body/ShipPanel/Margin/VBox/ShipScroll/ShipList
@onready var tree_list: VBoxContainer = $SafeArea/Panel/Root/VBox/Body/TreePanel/Margin/VBox/TreeScroll/TreeList
@onready var shop_overlay: Control = $ShopOverlay
@onready var shop_title: Label = $ShopOverlay/Center/Panel/Margin/VBox/Title
@onready var shop_ship_tab: Button = $ShopOverlay/Center/Panel/Margin/VBox/TabRow/ShipTab
@onready var shop_tree_tab: Button = $ShopOverlay/Center/Panel/Margin/VBox/TabRow/TreeTab
@onready var shop_permanent_tab: Button = $ShopOverlay/Center/Panel/Margin/VBox/TabRow/PermanentTab
@onready var shop_close_button: Button = $ShopOverlay/Center/Panel/Margin/VBox/ButtonRow/CloseButton
@onready var shop_slot_button: Button = $ShopOverlay/Center/Panel/Margin/VBox/SlotButton
@onready var shop_list: VBoxContainer = $ShopOverlay/Center/Panel/Margin/VBox/ShopScroll/ShopList

var _equipped_tree_ids := PackedStringArray()
var _shop_tab := "ships"
var _shop_items: Array[Resource] = []
var _ship_buttons: Array[Button] = []
var _tree_buttons: Array[Button] = []
var _shop_rows: Array[Button] = []


func _ready() -> void:
	_apply_static_texts()
	progression.configure(catalog)
	_equipped_tree_ids = progression.get_equipped_skill_tree_ids()
	back_button.pressed.connect(_go_back)
	start_button.pressed.connect(_start_run)
	hub_button.pressed.connect(_open_hub)
	shop_button.hide()
	shop_close_button.pressed.connect(_close_shop)
	shop_ship_tab.pressed.connect(func(): _set_shop_tab("ships"))
	shop_tree_tab.pressed.connect(func(): _set_shop_tab("trees"))
	shop_permanent_tab.pressed.connect(func(): _set_shop_tab("permanent"))
	shop_slot_button.pressed.connect(_buy_slot)
	_build_ship_buttons()
	_build_tree_buttons()
	shop_overlay.hide()
	_wire_static_motion()
	_refresh()
	call_deferred("_play_entry_motion")
	call_deferred("_release_ui_focus")


func _refresh() -> void:
	coin_label.text = _ui(&"currency_format") % progression.currency
	_refresh_ships()
	_refresh_trees()
	_refresh_summary()
	if shop_overlay.visible:
		_refresh_shop()


func _refresh_ships() -> void:
	for i in range(_ship_buttons.size()):
		var button := _ship_buttons[i]
		var variant: Resource = catalog.player_variants[i] if i < catalog.player_variants.size() else null
		button.visible = variant != null
		if variant == null:
			continue
		var id: StringName = _id(variant)
		var owned: bool = progression.is_player_variant_owned(id)
		var selected: bool = String(id) == progression.selected_player_variant_id
		button.disabled = not owned
		button.text = _ui(&"selection_item_format") % [
			_ui(&"selected_prefix") if selected else "",
			String(variant.display_name),
			_format_ship_body(variant),
		]


func _refresh_trees() -> void:
	for i in range(_tree_buttons.size()):
		var button := _tree_buttons[i]
		var tree: Resource = catalog.skill_trees[i] if i < catalog.skill_trees.size() else null
		button.visible = tree != null
		if tree == null:
			continue
		var id: StringName = _id(tree)
		var unlocked: bool = progression.is_skill_tree_unlocked(id)
		var equipped: bool = _equipped_tree_ids.has(String(id))
		button.disabled = not unlocked
		button.text = _ui(&"selection_item_format") % [
			_ui(&"selected_prefix") if equipped else "",
			String(tree.display_name),
			String(tree.description),
		]


func _refresh_summary() -> void:
	var variant: Resource = progression.get_selected_player_variant()
	selected_ship_label.text = _ui(&"selected_ship_format") % (String(variant.display_name) if variant != null else _ui(&"no_ship_text"))
	selected_trees_label.text = _ui(&"selected_trees_format") % [_equipped_tree_ids.size(), progression.get_skill_tree_slot_count()]
	meta_hub_label.text = _format_meta_hub_summary()
	start_button.disabled = _equipped_tree_ids.is_empty()


func _open_shop() -> void:
	shop_overlay.show()
	_set_shop_tab(_shop_tab)
	MenuMotion.panel_in(self, shop_panel if shop_panel != null else shop_overlay, menu_motion_config)


func _open_hub() -> void:
	progression.set_equipped_skill_trees(_equipped_tree_ids)
	get_tree().change_scene_to_file(hub_scene_path)


func _set_shop_tab(tab: String) -> void:
	_shop_tab = tab
	_refresh_shop()
	MenuMotion.content_switch(self, shop_list, menu_motion_config)


func _go_back() -> void:
	get_tree().change_scene_to_file(title_scene_path)


func _close_shop() -> void:
	MenuMotion.panel_out(self, shop_panel if shop_panel != null else shop_overlay, menu_motion_config, func() -> void:
		shop_overlay.hide()
	)


func _refresh_shop() -> void:
	_shop_items.clear()
	shop_slot_button.visible = _shop_tab == "trees"
	match _shop_tab:
		"ships":
			shop_title.text = _ui(&"shop_title_ships")
			_shop_items.append_array(catalog.player_variants)
		"trees":
			shop_title.text = _ui(&"shop_title_trees")
			_shop_items.append_array(catalog.skill_trees)
			var next_slot: int = progression.get_skill_tree_slot_count() + 1
			if next_slot <= progression.get_max_skill_tree_slots():
				var cost: int = progression.get_next_skill_tree_slot_cost()
				shop_slot_button.text = _ui(&"skill_slot_unlock_format") % [next_slot, cost]
				shop_slot_button.disabled = progression.currency < cost
			else:
				shop_slot_button.text = _ui(&"skill_slot_full_text")
				shop_slot_button.disabled = true
		_:
			shop_title.text = _ui(&"shop_title_permanent")
			_shop_items.append_array(catalog.permanent_upgrades)
	_build_shop_rows()
	for i in range(_shop_rows.size()):
		var row := _shop_rows[i]
		var item: Resource = _shop_items[i]
		row.text = _shop_text(item)
		row.disabled = _shop_item_disabled(item)


func _shop_text(item: Resource) -> String:
	var id: StringName = _id(item)
	match _shop_tab:
		"ships":
			if progression.is_player_variant_owned(id):
				return _ui(&"owned_item_format") % [String(item.display_name), _ui(&"owned_text")]
			if not _shop_item_unlocked(item):
				return _locked_shop_text(item)
			return _ui(&"shop_item_format") % [String(item.display_name), String(item.description), _ui(&"price_format") % _shop_item_cost(item)]
		"trees":
			if progression.is_skill_tree_unlocked(id):
				return _ui(&"owned_item_format") % [String(item.display_name), _ui(&"unlocked_text")]
			if not _shop_item_unlocked(item):
				return _locked_shop_text(item)
			return _ui(&"shop_item_format") % [String(item.display_name), String(item.description), _ui(&"price_format") % _shop_item_cost(item)]
		_:
			var level: int = progression.get_permanent_upgrade_level(id)
			var max_level := int(item.max_level)
			if level >= max_level:
				return _ui(&"permanent_max_format") % [String(item.display_name), level, max_level, _ui(&"max_level_text")]
			if not _shop_item_unlocked(item):
				return _locked_shop_text(item)
			return _ui(&"permanent_item_format") % [String(item.display_name), level, max_level, String(item.description), _ui(&"price_format") % _shop_item_cost(item)]


func _shop_item_disabled(item: Resource) -> bool:
	var id: StringName = _id(item)
	match _shop_tab:
		"ships":
			return progression.is_player_variant_owned(id) or not _shop_item_unlocked(item) or progression.currency < _shop_item_cost(item)
		"trees":
			return progression.is_skill_tree_unlocked(id) or not _shop_item_unlocked(item) or progression.currency < _shop_item_cost(item)
		_:
			var level: int = progression.get_permanent_upgrade_level(id)
			return level >= int(item.max_level) or not _shop_item_unlocked(item) or progression.currency < _shop_item_cost(item)


func _locked_shop_text(item: Resource) -> String:
	var format := _ui(&"locked_shop_item_format")
	if format == "":
		return String(item.get(&"display_name")) if item != null else ""
	return format % [
		String(item.get(&"display_name")),
		String(item.get(&"description")),
		_format_shop_unlock_requirements(item),
	]


func _shop_item_unlocked(item: Resource) -> bool:
	if progression == null or not progression.has_method("get_shop_unlock_state"):
		return true
	var state: Dictionary = progression.get_shop_unlock_state(item)
	return bool(state.get("unlocked", true))


func _format_shop_unlock_requirements(item: Resource) -> String:
	if progression == null or not progression.has_method("get_shop_unlock_state"):
		return ""
	var state: Dictionary = progression.get_shop_unlock_state(item)
	var requirements: Array = state.get("requirements", []) if state.get("requirements", []) is Array else []
	var parts: Array[String] = []
	for requirement in requirements:
		if not (requirement is Dictionary) or bool(requirement.get("satisfied", false)):
			continue
		match String(requirement.get("kind", "")):
			"pilot_level":
				var pilot_format := _ui(&"unlock_pilot_level_format")
				if pilot_format != "":
					parts.append(pilot_format % int(requirement.get("required", 0)))
			"player_variant_mastery", "skill_tree_mastery":
				var mastery_format := _ui(&"unlock_mastery_format")
				if mastery_format != "":
					parts.append(mastery_format % [String(requirement.get("display_name", "")), int(requirement.get("required", 0))])
			"meta_goal":
				var goal_format := _ui(&"unlock_goal_format")
				if goal_format != "":
					parts.append(goal_format % String(requirement.get("display_name", "")))
	var joiner := _ui(&"unlock_requirements_joiner")
	return joiner.join(parts) if not parts.is_empty() else _ui(&"no_unlock_requirement_text")


func _select_ship(index: int) -> void:
	if index < 0 or index >= catalog.player_variants.size():
		return
	progression.select_player_variant(_id(catalog.player_variants[index]))
	_refresh()


func _toggle_tree(index: int) -> void:
	if index < 0 or index >= catalog.skill_trees.size():
		return
	var id := String(_id(catalog.skill_trees[index]))
	if _equipped_tree_ids.has(id):
		_equipped_tree_ids.remove_at(_equipped_tree_ids.find(id))
	elif _equipped_tree_ids.size() < progression.get_skill_tree_slot_count():
		_equipped_tree_ids.append(id)
	else:
		MenuMotion.invalid_pulse(self, selected_trees_label, menu_motion_config)
		return
	progression.set_equipped_skill_trees(_equipped_tree_ids)
	_equipped_tree_ids = progression.get_equipped_skill_tree_ids()
	_refresh()
	MenuMotion.success_pulse(self, selected_trees_label, menu_motion_config)


func _buy_shop_item(index: int) -> void:
	if index < 0 or index >= _shop_items.size():
		return
	var item: Resource = _shop_items[index]
	var id: StringName = _id(item)
	match _shop_tab:
		"ships":
			progression.purchase_player_variant(id)
		"trees":
			progression.purchase_skill_tree(id)
		_:
			progression.purchase_permanent_upgrade(id)
	if index < _shop_rows.size():
		MenuMotion.success_pulse(self, _shop_rows[index], menu_motion_config)
	_request_refresh()


func _buy_slot() -> void:
	if shop_slot_button.disabled:
		MenuMotion.invalid_pulse(self, shop_slot_button, menu_motion_config)
		return
	MenuMotion.success_pulse(self, shop_slot_button, menu_motion_config)
	progression.purchase_skill_tree_slot()
	_request_refresh()


func _start_run() -> void:
	progression.set_equipped_skill_trees(_equipped_tree_ids)
	get_tree().change_scene_to_file(main_scene_path)


func _build_ship_buttons() -> void:
	_clear_children(ship_list)
	_ship_buttons.clear()
	for i in range(catalog.player_variants.size()):
		var button := _add_button(ship_list, ship_button_scene, "Ship%d" % i)
		if button == null:
			continue
		button.pressed.connect(_select_ship.bind(i))
		_ship_buttons.append(button)


func _build_tree_buttons() -> void:
	_clear_children(tree_list)
	_tree_buttons.clear()
	for i in range(catalog.skill_trees.size()):
		var button := _add_button(tree_list, skill_tree_button_scene, "Tree%d" % i)
		if button == null:
			continue
		button.pressed.connect(_toggle_tree.bind(i))
		_tree_buttons.append(button)


func _build_shop_rows() -> void:
	_clear_children(shop_list)
	_shop_rows.clear()
	for i in range(_shop_items.size()):
		var button := _add_button(shop_list, shop_row_button_scene, "Shop%d" % i)
		if button == null:
			continue
		button.pressed.connect(_buy_shop_item.bind(i))
		_shop_rows.append(button)
		MenuMotion.row_enter(self, button, menu_motion_config, i)


func _add_button(parent: Node, scene: PackedScene, button_name: String) -> Button:
	if scene == null:
		push_error("PreparationScreen2D: missing list button scene '%s'." % button_name)
		return null
	var button := scene.instantiate() as Button
	if button == null:
		push_error("PreparationScreen2D: list scene '%s' must have a Button root." % button_name)
		return null
	button.name = button_name
	parent.add_child(button)
	MenuMotion.wire_button(self, button, menu_motion_config)
	return button


func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _request_refresh() -> void:
	_refresh.call_deferred()


func _format_meta_hub_summary() -> String:
	if progression == null or not progression.has_method("get_meta_hub_state"):
		return ""
	var state: Dictionary = progression.get_meta_hub_state()
	var pilot: Dictionary = state.get("pilot", {}) if state.get("pilot", {}) is Dictionary else {}
	var facilities: Array = state.get("facilities", []) if state.get("facilities", []) is Array else []
	var pilot_format := _ui(&"pilot_level_format")
	var mastery_format := _ui(&"mastery_summary_format")
	var facility_state_format := _ui(&"facility_state_format")
	var facility_summary_format := _ui(&"facility_summary_format")
	if progression.has_method("is_onboarding_hub_guidance_pending") and progression.is_onboarding_hub_guidance_pending():
		var onboarding_note := _ui(&"onboarding_base_note")
		if onboarding_note != "":
			return onboarding_note
	var pilot_text := pilot_format % [
		int(pilot.get("level", 1)),
		int(pilot.get("xp", 0)),
		int(pilot.get("next_level_xp", 0)),
	] if pilot_format != "" else ""
	var mastery_text := mastery_format % [
		int(state.get("selected_ship_mastery", 0)),
		int(state.get("equipped_skill_tree_mastery", 0)),
	] if mastery_format != "" else ""
	var facility_lines: Array[String] = []
	for facility in facilities:
		if not (facility is Dictionary):
			continue
		if facility_state_format == "":
			continue
		facility_lines.append(facility_state_format % [
			String(facility.get("display_name", "")),
			int(facility.get("level", 0)),
			int(facility.get("max_level", 0)),
		])
	var facility_text := ""
	var base_note := _ui(&"base_management_note")
	if base_note != "":
		facility_text = base_note
	elif not facility_lines.is_empty() and facility_summary_format != "":
		facility_text = facility_summary_format % ", ".join(facility_lines)
	var lines: Array[String] = []
	for line in [pilot_text, mastery_text, facility_text]:
		if line != "":
			lines.append(line)
	return "\n".join(lines)


func _format_ship_body(variant: Resource) -> String:
	if variant == null:
		return ""
	var stats_format := _ui(&"ship_stats_format")
	if stats_format == "":
		return String(variant.description)
	var stats := stats_format % [
		float(variant.get(&"move_speed_multiplier")),
		float(variant.get(&"acceleration_multiplier")),
		float(variant.get(&"collision_scale")),
		int(variant.get(&"lives_bonus")),
		float(variant.get(&"coin_magnet_multiplier")),
		int(round(float(variant.get(&"start_time_bonus")))),
	]
	var body_format := _ui(&"ship_description_with_stats_format")
	return body_format % [String(variant.description), stats] if body_format != "" else stats


func _id(resource: Resource) -> StringName:
	var value = resource.get(&"id") if resource != null else &""
	if value is StringName:
		return value
	return StringName(str(value))


func _price(resource: Resource) -> int:
	return int(resource.get(&"price") if resource != null and resource.get(&"price") != null else 0)


func _permanent_cost(resource: Resource, level: int) -> int:
	if resource != null and resource.has_method("cost_for_next_level"):
		return resource.cost_for_next_level(level)
	return _price(resource)


func _shop_item_cost(item: Resource) -> int:
	var id := _id(item)
	if _shop_tab == "ships":
		if progression != null and progression.has_method("get_player_variant_purchase_cost"):
			return progression.get_player_variant_purchase_cost(id)
		return _price(item)
	if _shop_tab == "trees":
		if progression != null and progression.has_method("get_skill_tree_purchase_cost"):
			return progression.get_skill_tree_purchase_cost(id)
		return _price(item)
	if progression != null and progression.has_method("get_permanent_upgrade_purchase_cost"):
		return progression.get_permanent_upgrade_purchase_cost(id)
	var level: int = progression.get_permanent_upgrade_level(id) if progression != null and progression.has_method("get_permanent_upgrade_level") else 0
	return _permanent_cost(item, level)


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)


func _release_ui_focus() -> void:
	get_viewport().gui_release_focus()


func _apply_static_texts() -> void:
	for binding in TEXT_BINDINGS:
		var node := get_node_or_null(NodePath(String(binding[0])))
		if node == null:
			continue
		var text := _ui(StringName(String(binding[1])))
		if text != "" and "text" in node:
			node.text = text


func _wire_static_motion() -> void:
	for button in [back_button, hub_button, shop_button, start_button, shop_ship_tab, shop_tree_tab, shop_permanent_tab, shop_close_button, shop_slot_button]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func _play_entry_motion() -> void:
	MenuMotion.panel_in(self, main_panel, menu_motion_config)
	MenuMotion.content_switch(self, action_panel, menu_motion_config)
	for i in range(_ship_buttons.size()):
		MenuMotion.row_enter(self, _ship_buttons[i], menu_motion_config, i)
	for i in range(_tree_buttons.size()):
		MenuMotion.row_enter(self, _tree_buttons[i], menu_motion_config, i)
