class_name HubTerminalScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")
const HubTerminalHangarPresenter := preload("res://scripts/ui/hub_terminal_hangar_presenter_2d.gd")
const HubTerminalCorePresenter := preload("res://scripts/ui/hub_terminal_core_presenter_2d.gd")
const HubTerminalSkillTerminalPresenter := preload("res://scripts/ui/hub_terminal_skill_terminal_presenter_2d.gd")
const HubTerminalWorkshopPresenter := preload("res://scripts/ui/hub_terminal_workshop_presenter_2d.gd")
const HubTerminalMissionBoardPresenter := preload("res://scripts/ui/hub_terminal_mission_board_presenter_2d.gd")

signal closed()
signal left_tab_changed(tab_id: String)

const MODE_HANGAR := "hangar"
const MODE_CORE := "core"
const MODE_SKILL_TERMINAL := "skill_terminal"
const MODE_WORKSHOP := "workshop"
const MODE_MISSION_BOARD := "mission_board"
const LEFT_TAB_LIST := "list"
const LEFT_TAB_GOALS := "goals"
const LEFT_TAB_FACILITY := "facility"
const MODE_PRESENTER_SCRIPTS := {
	MODE_HANGAR: HubTerminalHangarPresenter,
	MODE_CORE: HubTerminalCorePresenter,
	MODE_SKILL_TERMINAL: HubTerminalSkillTerminalPresenter,
	MODE_WORKSHOP: HubTerminalWorkshopPresenter,
	MODE_MISSION_BOARD: HubTerminalMissionBoardPresenter,
}

@export_enum("hangar", "core", "skill_terminal", "workshop", "mission_board") var mode := MODE_HANGAR
@export var facility_id: StringName = &""
@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export var ui_text: Resource = preload("res://data/ui/hub_terminal_ui_text_default.tres")
@export var row_button_scene: PackedScene = preload("res://scenes/ui/widgets/hub_terminal_item_row_2d.tscn")
@export var resource_chip_scene: PackedScene = preload("res://scenes/ui/widgets/resource_chip_2d.tscn")
@export var cost_row_scene: PackedScene = preload("res://scenes/ui/widgets/cost_row_2d.tscn")
@export var progress_meter_scene: PackedScene = preload("res://scenes/ui/widgets/progress_meter_2d.tscn")
@export var resource_inventory_panel_scene: PackedScene = preload("res://scenes/ui/widgets/resource_inventory_panel_2d.tscn")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")
@export var show_header_wallet := false

@export var currency_label_path: NodePath = ^"Panel/Margin/VBox/Header/CurrencyLabel"
@export var wallet_chips_path: NodePath = ^"Panel/Margin/VBox/Header/WalletChips"
@export var list_tab_button_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/TabBar/ListTabButton"
@export var goal_tab_button_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/TabBar/GoalTabButton"
@export var facility_tab_button_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/TabBar/FacilityTabButton"
@export var list_page_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/ListPage"
@export var goal_page_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/GoalPage"
@export var facility_upgrade_page_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage"
@export var list_title_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/ListPage/Title"
@export var goal_title_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/GoalPage/Title"
@export var facility_title_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityTitle"
@export var facility_level_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityLevel"
@export var facility_description_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityDescription"
@export var facility_effect_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityEffect"
@export var facility_cost_title_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityCostTitle"
@export var facility_cost_slots_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityCostSlots"
@export var facility_button_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityActionButton"
@export var secondary_button_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/ActionRow/SecondaryButton"
@export var list_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/ListPage/Scroll/List"
@export var empty_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/ListPage/Scroll/List/EmptyLabel"
@export var goal_list_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/GoalPage/Scroll/GoalList"
@export var goal_empty_label_path: NodePath = ^"Panel/SplitOverlay/ListPanel/Margin/VBox/GoalPage/Scroll/GoalList/GoalEmptyLabel"
@export var close_button_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/Footer/CloseButton"
@export var pilot_context_label_path: NodePath = ^"Panel/Margin/VBox/ContextRow/PilotLabel"
@export var loadout_context_label_path: NodePath = ^"Panel/Margin/VBox/ContextRow/LoadoutLabel"
@export var selected_detail_heading_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel/Margin/VBox/DetailHeading"
@export var selected_detail_title_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel/Margin/VBox/DetailTitle"
@export var selected_detail_status_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel/Margin/VBox/DetailStatus"
@export var selected_detail_body_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel/Margin/VBox/DetailBody"
@export var selected_detail_requirements_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel/Margin/VBox/DetailRequirements"
@export var selected_detail_cost_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel/Margin/VBox/DetailCost"
@export var selected_detail_action_button_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel/Margin/VBox/DetailActionButton"
@export var selected_detail_panel_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/DetailPanel"
@export var focus_title_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/InfoPanel/Margin/VBox/FocusTitle"
@export var focus_body_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/InfoPanel/Margin/VBox/FocusBody"
@export var resource_inventory_slot_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/InfoPanel/Margin/VBox/InventorySlot"
@export var progress_slots_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/InfoPanel/Margin/VBox/ProgressSlots"
@export var cost_slots_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/InfoPanel/Margin/VBox/CostSlots"
@export var cost_divider_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/InfoPanel/Margin/VBox/Divider"
@export var next_goal_label_path: NodePath = ^"Panel/SplitOverlay/RightScroll/RightStack/InfoPanel/Margin/VBox/NextGoal"

var progression: ProgressionRepository2D
@onready var list_tab_button: Button = get_node_or_null(list_tab_button_path) as Button
@onready var goal_tab_button: Button = get_node_or_null(goal_tab_button_path) as Button
@onready var facility_tab_button: Button = get_node_or_null(facility_tab_button_path) as Button
@onready var list_page: Control = get_node_or_null(list_page_path) as Control
@onready var goal_page: Control = get_node_or_null(goal_page_path) as Control
@onready var facility_upgrade_page: Control = get_node_or_null(facility_upgrade_page_path) as Control
@onready var list_title_label: Label = get_node_or_null(list_title_label_path) as Label
@onready var goal_title_label: Label = get_node_or_null(goal_title_label_path) as Label
@onready var facility_title_label: Label = get_node_or_null(facility_title_label_path) as Label
@onready var facility_level_label: Label = get_node_or_null(facility_level_label_path) as Label
@onready var facility_description_label: Label = get_node_or_null(facility_description_label_path) as Label
@onready var facility_effect_label: Label = get_node_or_null(facility_effect_label_path) as Label
@onready var facility_cost_title_label: Label = get_node_or_null(facility_cost_title_label_path) as Label
@onready var facility_cost_slots: VBoxContainer = get_node_or_null(facility_cost_slots_path) as VBoxContainer
@onready var currency_label: Label = get_node_or_null(currency_label_path) as Label
@onready var wallet_chips: HBoxContainer = get_node_or_null(wallet_chips_path) as HBoxContainer
@onready var facility_button: Button = get_node_or_null(facility_button_path) as Button
@onready var secondary_button: Button = get_node_or_null(secondary_button_path) as Button
@onready var list: VBoxContainer = get_node_or_null(list_path) as VBoxContainer
@onready var empty_label: Label = get_node_or_null(empty_label_path) as Label
@onready var goal_list: VBoxContainer = get_node_or_null(goal_list_path) as VBoxContainer
@onready var goal_empty_label: Label = get_node_or_null(goal_empty_label_path) as Label
@onready var close_button: Button = get_node_or_null(close_button_path) as Button
@onready var pilot_context_label: Label = get_node_or_null(pilot_context_label_path) as Label
@onready var loadout_context_label: Label = get_node_or_null(loadout_context_label_path) as Label
@onready var selected_detail_heading_label: Label = get_node_or_null(selected_detail_heading_label_path) as Label
@onready var selected_detail_title_label: Label = get_node_or_null(selected_detail_title_label_path) as Label
@onready var selected_detail_status_label: Label = get_node_or_null(selected_detail_status_label_path) as Label
@onready var selected_detail_body_label: Label = get_node_or_null(selected_detail_body_label_path) as Label
@onready var selected_detail_requirements_label: Label = get_node_or_null(selected_detail_requirements_label_path) as Label
@onready var selected_detail_cost_label: Label = get_node_or_null(selected_detail_cost_label_path) as Label
@onready var selected_detail_action_button: Button = get_node_or_null(selected_detail_action_button_path) as Button
@onready var selected_detail_panel: Control = get_node_or_null(selected_detail_panel_path) as Control
@onready var focus_title_label: Label = get_node_or_null(focus_title_label_path) as Label
@onready var focus_body_label: Label = get_node_or_null(focus_body_label_path) as Label
@onready var resource_inventory_slot: VBoxContainer = get_node_or_null(resource_inventory_slot_path) as VBoxContainer
@onready var progress_slots: VBoxContainer = get_node_or_null(progress_slots_path) as VBoxContainer
@onready var cost_slots: VBoxContainer = get_node_or_null(cost_slots_path) as VBoxContainer
@onready var cost_divider: Control = get_node_or_null(cost_divider_path) as Control
@onready var next_goal_label: Label = get_node_or_null(next_goal_label_path) as Label

var _items: Array[Resource] = []
var _core_summary_states: Array[Dictionary] = []
var _mission_states: Array[Dictionary] = []
var _goal_states: Array[Dictionary] = []
var _equipped_tree_ids := PackedStringArray()
var _selected_core_summary_index := -1
var _selected_item_id: StringName = &""
var _selected_mission_id: StringName = &""
var _selected_goal_id: StringName = &""
var _selected_detail_kind := ""
var _connected_progression: ProgressionRepository2D
var _bound := false
var _active := false
var _active_left_tab := LEFT_TAB_LIST
var _refresh_requested := false
var _deferred_refresh_scheduled := false
var _pilot_context_template := ""
var _loadout_context_template := ""
var _focus_body_template := ""
var _next_goal_template := ""
var _last_detail_signature := ""
var _mode_presenter
var _mode_presenter_mode := ""


func _ready() -> void:
	_capture_scene_templates()
	_apply_static_texts()
	_apply_header_wallet_visibility()
	if list_tab_button != null:
		list_tab_button.toggle_mode = true
		list_tab_button.pressed.connect(_set_left_tab.bind(LEFT_TAB_LIST))
	if goal_tab_button != null:
		goal_tab_button.toggle_mode = true
		goal_tab_button.pressed.connect(_set_left_tab.bind(LEFT_TAB_GOALS))
	if facility_tab_button != null:
		facility_tab_button.toggle_mode = true
		facility_tab_button.pressed.connect(_set_left_tab.bind(LEFT_TAB_FACILITY))
	if close_button != null:
		close_button.pressed.connect(func(): closed.emit())
	if facility_button != null:
		facility_button.pressed.connect(_buy_facility)
	if secondary_button != null:
		secondary_button.pressed.connect(_buy_skill_slot)
	if selected_detail_action_button != null:
		selected_detail_action_button.pressed.connect(_activate_selected_detail)
	_refresh_left_tab_visibility()


func _presenter():
	if _mode_presenter != null and _mode_presenter_mode == mode:
		return _mode_presenter
	var script: Script = MODE_PRESENTER_SCRIPTS.get(mode, HubTerminalHangarPresenter)
	_mode_presenter = script.new(self)
	_mode_presenter_mode = mode
	return _mode_presenter


func _unhandled_input(event: InputEvent) -> void:
	if not _active or not visible:
		return
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_LEFT_SHOULDER:
			_step_left_tab(-1)
			_mark_input_handled()
		elif event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			_step_left_tab(1)
			_mark_input_handled()


func bind(p_progression: ProgressionRepository2D, p_catalog: Resource) -> void:
	progression = p_progression
	catalog = p_catalog
	_bound = progression != null
	_connect_progression_signal()
	_request_refresh()


func set_terminal_active(active: bool) -> void:
	_active = active
	visible = active
	mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
	if active:
		_refresh_requested = true
		_flush_refresh()
		left_tab_changed.emit(_active_left_tab)
	else:
		_set_left_tab(LEFT_TAB_LIST)


func _set_left_tab(tab_id: String) -> void:
	if not _left_tab_available(tab_id):
		tab_id = LEFT_TAB_LIST
	if _active_left_tab == tab_id:
		_refresh_left_tab_visibility()
		return
	_active_left_tab = tab_id
	_refresh_left_tab_visibility()
	_animate_active_left_page()
	left_tab_changed.emit(_active_left_tab)


func _step_left_tab(direction: int) -> void:
	var tabs := _available_left_tabs()
	if tabs.size() <= 1:
		return
	var index := tabs.find(_active_left_tab)
	if index < 0:
		index = 0
	var next_index := wrapi(index + direction, 0, tabs.size())
	_set_left_tab(tabs[next_index])


func _available_left_tabs() -> PackedStringArray:
	var result := PackedStringArray([LEFT_TAB_LIST])
	if _left_tab_available(LEFT_TAB_GOALS):
		result.append(LEFT_TAB_GOALS)
	if _left_tab_available(LEFT_TAB_FACILITY):
		result.append(LEFT_TAB_FACILITY)
	return result


func _left_tab_available(tab_id: String) -> bool:
	match tab_id:
		LEFT_TAB_LIST:
			return true
		LEFT_TAB_GOALS:
			return _presenter().has_goal_tab() and goal_tab_button != null
		LEFT_TAB_FACILITY:
			return facility_tab_button == null or facility_tab_button.visible
	return false


func _refresh_left_tab_visibility() -> void:
	if not _left_tab_available(_active_left_tab):
		_active_left_tab = LEFT_TAB_LIST
	if list_page != null:
		list_page.visible = _active_left_tab == LEFT_TAB_LIST
	if goal_page != null:
		goal_page.visible = _active_left_tab == LEFT_TAB_GOALS
	if facility_upgrade_page != null:
		facility_upgrade_page.visible = _active_left_tab == LEFT_TAB_FACILITY
	if list_tab_button != null:
		list_tab_button.button_pressed = _active_left_tab == LEFT_TAB_LIST
	if goal_tab_button != null:
		goal_tab_button.visible = _presenter().has_goal_tab()
		goal_tab_button.button_pressed = _active_left_tab == LEFT_TAB_GOALS
	if facility_tab_button != null:
		facility_tab_button.button_pressed = _active_left_tab == LEFT_TAB_FACILITY


func _animate_active_left_page() -> void:
	if not _active:
		return
	var page := _active_left_page()
	if page != null:
		MenuMotion.content_switch(self, page, menu_motion_config)


func _active_left_page() -> Control:
	match _active_left_tab:
		LEFT_TAB_GOALS:
			return goal_page
		LEFT_TAB_FACILITY:
			return facility_upgrade_page
	return list_page


func _mark_input_handled() -> void:
	var viewport := get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()


func _connect_progression_signal() -> void:
	if _connected_progression == progression:
		return
	if _connected_progression != null and _connected_progression.changed.is_connected(_request_refresh):
		_connected_progression.changed.disconnect(_request_refresh)
	_connected_progression = progression
	if _connected_progression != null and not progression.changed.is_connected(_request_refresh):
		progression.changed.connect(_request_refresh)


func _refresh() -> void:
	_deferred_refresh_scheduled = false
	if not is_inside_tree() or not _bound:
		return
	if not _active:
		_refresh_requested = true
		return
	_refresh_requested = false
	_equipped_tree_ids = progression.get_equipped_skill_tree_ids() if progression != null else PackedStringArray()
	if currency_label != null:
		currency_label.text = _wallet_text()
	_refresh_wallet_chips()
	_refresh_context()
	_refresh_facility()
	_presenter().refresh()
	_refresh_selected_detail()
	_refresh_focus()
	_refresh_structured_widgets()
	_refresh_left_tab_visibility()


func _refresh_context() -> void:
	if pilot_context_label != null:
		var pilot: Dictionary = progression.get_pilot_level_state() if progression != null and progression.has_method("get_pilot_level_state") else {}
		pilot_context_label.text = _render_template(_pilot_context_template, {
			"level": int(pilot.get("level", 1)),
			"xp": int(pilot.get("xp", 0)),
			"next_xp": int(pilot.get("next_level_xp", 0)),
		})
	if loadout_context_label != null:
		var slots := progression.get_skill_tree_slot_count() if progression != null else 0
		loadout_context_label.text = _render_template(_loadout_context_template, {
			"ship_name": _selected_ship_name(),
			"tree_count": _equipped_tree_ids.size(),
			"slot_count": slots,
		})


func _refresh_focus() -> void:
	if focus_body_label != null:
		focus_body_label.text = _mode_focus_text()
	if next_goal_label != null:
		next_goal_label.text = _next_goal_text()


func _refresh_wallet_chips() -> void:
	if not show_header_wallet:
		_apply_header_wallet_visibility()
		return
	if wallet_chips == null:
		if currency_label != null:
			currency_label.visible = true
		return
	wallet_chips.visible = true
	if currency_label != null:
		currency_label.visible = false
	_clear_container(wallet_chips)
	var coins := progression.currency if progression != null else 0
	var coin_chip = _add_resource_chip(wallet_chips)
	if coin_chip != null and coin_chip.has_method("set_plain"):
		coin_chip.set_plain(_ui(&"currency_chip_label"), str(coins), Color(0.98, 0.72, 0.24, 1.0), null, true)
	if progression == null or not progression.has_method("get_resource_inventory"):
		return
	var inventory: Dictionary = progression.get_resource_inventory()
	for material_resource in _catalog_materials():
		var id := _resource_id(material_resource)
		var amount := int(inventory.get(String(id), 0))
		if amount <= 0:
			continue
		var chip = _add_resource_chip(wallet_chips)
		if chip != null and chip.has_method("set_resource_amount"):
			chip.set_resource_amount(material_resource, amount)
	for id in inventory.keys():
		if _catalog_has_material_id(String(id)):
			continue
		var amount := int(inventory.get(id, 0))
		if amount <= 0:
			continue
		var chip = _add_resource_chip(wallet_chips)
		if chip != null and chip.has_method("set_plain"):
			chip.set_plain(String(id), "x%d" % amount)


func _apply_header_wallet_visibility() -> void:
	if show_header_wallet:
		return
	if currency_label != null:
		currency_label.visible = false
	if wallet_chips != null:
		_clear_container(wallet_chips)
		wallet_chips.visible = false


func _refresh_structured_widgets() -> void:
	_refresh_resource_inventory_panel()
	_refresh_structured_progress()
	_refresh_structured_costs()


func _refresh_resource_inventory_panel() -> void:
	if resource_inventory_slot == null:
		return
	_clear_container(resource_inventory_slot)
	if not _presenter().shows_resource_inventory() or progression == null or resource_inventory_panel_scene == null:
		resource_inventory_slot.visible = false
		return
	var panel := resource_inventory_panel_scene.instantiate()
	if panel == null:
		resource_inventory_slot.visible = false
		return
	resource_inventory_slot.add_child(panel)
	if panel.has_method("set_inventory"):
		panel.set("title_text", _ui(&"resource_inventory_title"))
		panel.set("empty_text", _ui(&"resource_inventory_empty_text_structured"))
		panel.set_inventory(_catalog_materials(), progression.get_resource_inventory() if progression.has_method("get_resource_inventory") else {})
	resource_inventory_slot.visible = true


func _refresh_structured_progress() -> void:
	if progress_slots == null:
		return
	_clear_container(progress_slots)
	if progression == null:
		progress_slots.visible = false
		return
	var pilot: Dictionary = progression.get_pilot_level_state() if progression.has_method("get_pilot_level_state") else {}
	if not pilot.is_empty():
		_add_progress_meter(
			_ui(&"pilot_progress_title"),
			float(pilot.get("xp", 0)),
			float(maxi(1, int(pilot.get("next_level_xp", 1)))),
			"%d/%d" % [int(pilot.get("xp", 0)), int(pilot.get("next_level_xp", 1))]
		)
	_presenter().add_structured_progress()
	progress_slots.visible = progress_slots.get_child_count() > 0


func _refresh_structured_costs() -> void:
	if cost_slots == null:
		return
	_clear_container(cost_slots)
	if progression == null:
		cost_slots.visible = false
		if cost_divider != null:
			cost_divider.visible = false
		return
	_presenter().add_structured_costs()
	cost_slots.visible = cost_slots.get_child_count() > 0
	if cost_divider != null:
		cost_divider.visible = cost_slots.visible


func _add_selected_ship_mastery_meter() -> void:
	if progression == null:
		return
	var variant: Resource = progression.get_selected_player_variant() if progression.has_method("get_selected_player_variant") else null
	var ship_id := _resource_id(variant)
	var mastery := progression.get_player_variant_mastery(ship_id) if progression.has_method("get_player_variant_mastery") else 0
	var title := _ui(&"ship_mastery_progress_title")
	if _display_name(variant) != "":
		title = "%s / %s" % [title, _display_name(variant)]
	_add_mastery_meter(title, mastery)


func _add_core_progress_meters() -> void:
	var totals := _permanent_upgrade_totals()
	_add_progress_meter(_ui(&"permanent_upgrade_progress_title"), float(totals[0]), float(maxi(1, totals[1])))
	_add_meta_goal_meters()
	var ship_mastery := _selected_ship_mastery()
	if ship_mastery > 0:
		_add_mastery_meter(_ui(&"ship_mastery_progress_title"), ship_mastery)
	var skill_mastery := _equipped_skill_tree_mastery_total()
	if skill_mastery > 0:
		_add_mastery_meter(_ui(&"skill_tree_mastery_progress_title"), skill_mastery)


func _add_equipped_skill_tree_meters() -> void:
	if progression == null:
		return
	for id in _equipped_tree_ids:
		var tree: Resource = catalog.find_skill_tree(StringName(id)) if catalog != null and catalog.has_method("find_skill_tree") else null
		var mastery := progression.get_skill_tree_mastery(StringName(id)) if progression.has_method("get_skill_tree_mastery") else 0
		var title := _display_name(tree)
		if title == "":
			title = _ui(&"skill_tree_mastery_progress_title")
		_add_mastery_meter(title, mastery)


func _add_meta_goal_meters() -> void:
	var shown := 0
	for state in _goal_states:
		if shown >= 4:
			break
		if not (state is Dictionary):
			continue
		var completed := bool(state.get("completed", false))
		var locked := not bool(state.get("unlocked", true))
		if completed and shown > 0:
			continue
		var title := String(state.get("display_name", ""))
		_add_progress_meter(
			title,
			float(state.get("progress", 0.0)),
			float(maxf(1.0, float(state.get("target", 1.0)))),
			"%d/%d" % [int(round(float(state.get("progress", 0.0)))), int(round(float(state.get("target", 1.0))))],
			completed,
			locked
		)
		shown += 1


func _add_mastery_meter(title: String, mastery: int) -> void:
	var state := progression.get_mastery_display_state(mastery) if progression != null and progression.has_method("get_mastery_display_state") else {
		"level": 1,
		"current": mastery,
		"target": maxi(100, mastery),
	}
	var label := _ui(&"mastery_level_title_format") % [title, int(state.get("level", 1))]
	var value_text := _ui(&"mastery_progress_value_format") % [int(state.get("current", 0)), int(state.get("target", 1))]
	_add_progress_meter(label, float(state.get("current", 0)), float(maxi(1, int(state.get("target", 1)))), value_text)


func _add_resource_chip(parent: Node) -> Node:
	if resource_chip_scene == null or parent == null:
		return null
	var chip := resource_chip_scene.instantiate()
	if chip == null:
		return null
	parent.add_child(chip)
	return chip


func _add_cost_row(title: String, parent: Node = null) -> Node:
	var target := parent if parent != null else cost_slots
	if cost_row_scene == null or target == null:
		return null
	var row := cost_row_scene.instantiate()
	if row == null:
		return null
	row.title_text = title
	target.add_child(row)
	return row


func _add_progress_meter(title: String, current: float, target: float, value_text := "", completed := false, locked := false) -> Node:
	if progress_meter_scene == null or progress_slots == null:
		return null
	var meter := progress_meter_scene.instantiate()
	if meter == null:
		return null
	progress_slots.add_child(meter)
	if meter.has_method("set_progress"):
		meter.set_progress(title, current, target, value_text, completed, locked)
	return meter


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _facility_has_next_cost(state: Dictionary) -> bool:
	if state.is_empty():
		return false
	if not bool(state.get("unlocked", false)):
		return false
	return int(state.get("level", 0)) < int(state.get("max_level", 0))


func _refresh_facility() -> void:
	var state := _facility_state(facility_id)
	if state.is_empty():
		if facility_tab_button != null:
			facility_tab_button.visible = false
		if facility_upgrade_page != null:
			facility_upgrade_page.visible = false
		if facility_button != null:
			facility_button.visible = false
		if _active_left_tab == LEFT_TAB_FACILITY:
			_active_left_tab = LEFT_TAB_LIST
		return
	if facility_tab_button != null:
		facility_tab_button.visible = true
	_apply_facility_page_state(state)


func _build_core_summary_rows() -> void:
	if list == null:
		return
	_clear_dynamic_rows()
	_core_summary_states = _core_summary_rows()
	_ensure_selected_core_summary()
	for i in range(_core_summary_states.size()):
		var row := _core_summary_states[i]
		var button := _add_row("Core%d" % i)
		if button == null:
			continue
		if button.has_method("set_row"):
			button.set_row(
				String(row.get("title", "")),
				String(row.get("body", "")),
				String(row.get("status", "")),
				String(row.get("cost", "")),
				false,
				false,
				false,
				false
			)
		else:
			button.text = String(row.get("title", ""))
		button.disabled = false
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_select_core_summary.bind(i))
		if button.has_method("set_momentary_mode"):
			button.set_momentary_mode()
		else:
			button.toggle_mode = false
			button.button_pressed = false
		MenuMotion.row_enter(self, button, menu_motion_config, i)
	_refresh_empty_state(_core_summary_states.is_empty())


func _ensure_selected_core_summary() -> void:
	if _core_summary_states.is_empty():
		_selected_core_summary_index = -1
		if _presenter().uses_core_summary() and _selected_detail_kind == "core":
			_selected_detail_kind = ""
		return
	if _selected_core_summary_index < 0 or _selected_core_summary_index >= _core_summary_states.size() or _selected_detail_kind != "core":
		_selected_core_summary_index = 0
		_selected_detail_kind = "core"


func _core_summary_rows() -> Array[Dictionary]:
	return _presenter().core_summary_rows()


func _refresh_skill_slot_button() -> void:
	if secondary_button == null:
		return
	secondary_button.visible = true
	if progression == null:
		secondary_button.disabled = true
		secondary_button.text = _ui(&"skill_slot_full_text")
		return
	var next_slot := progression.get_skill_tree_slot_count() + 1
	if next_slot > progression.get_max_skill_tree_slots():
		secondary_button.disabled = true
		secondary_button.text = _ui(&"skill_slot_full_text")
		return
	var cost := progression.get_next_skill_tree_slot_cost()
	secondary_button.text = _ui(&"skill_slot_unlock_format") % [next_slot, cost]
	secondary_button.disabled = progression.currency < cost


func _set_secondary_button_hidden() -> void:
	if secondary_button != null:
		secondary_button.hide()


func _build_item_rows() -> void:
	if list == null:
		return
	_ensure_selected_item()
	_clear_dynamic_rows()
	for i in range(_items.size()):
		var button := _add_row("Item%d" % i)
		if button == null:
			continue
		var item: Resource = _items[i]
		_configure_item_row(button, item)
		button.disabled = false
		button.pressed.connect(_select_item.bind(i))
		MenuMotion.row_enter(self, button, menu_motion_config, i)
	_refresh_empty_state(_items.is_empty())


func _build_goal_rows() -> void:
	if goal_list == null:
		return
	_ensure_selected_goal()
	_clear_dynamic_rows(goal_list, goal_empty_label)
	for i in range(_goal_states.size()):
		var button := _add_row("Goal%d" % i, goal_list)
		if button == null:
			continue
		_configure_goal_row(button, _goal_states[i])
		button.disabled = false
		button.pressed.connect(_select_goal.bind(i))
		MenuMotion.row_enter(self, button, menu_motion_config, i)
	_refresh_empty_state(_goal_states.is_empty(), goal_empty_label)


func _build_mission_rows() -> void:
	if list == null:
		return
	_ensure_selected_mission()
	_clear_dynamic_rows()
	for i in range(_mission_states.size()):
		var button := _add_row("Mission%d" % i)
		if button == null:
			continue
		_configure_mission_row(button, _mission_states[i])
		button.disabled = false
		button.pressed.connect(_select_mission.bind(i))
		MenuMotion.row_enter(self, button, menu_motion_config, i)
	_refresh_empty_state(_mission_states.is_empty())


func _ensure_selected_item() -> void:
	if _items.is_empty():
		_selected_item_id = &""
		if not _presenter().uses_mission_board_selection():
			_selected_detail_kind = ""
		return
	for item in _items:
		if _resource_id(item) == _selected_item_id:
			_selected_detail_kind = "item"
			return
	_selected_item_id = _resource_id(_items[0])
	_selected_detail_kind = "item"


func _ensure_selected_goal() -> void:
	var should_activate: bool = bool(_presenter().uses_mission_board_selection()) and (_active_left_tab == LEFT_TAB_GOALS or _selected_detail_kind == "")
	if _goal_states.is_empty():
		_selected_goal_id = &""
		if _presenter().uses_mission_board_selection() and _selected_detail_kind == "goal":
			_selected_detail_kind = ""
		return
	for state in _goal_states:
		if StringName(String(state.get("id", ""))) == _selected_goal_id:
			if should_activate:
				_selected_detail_kind = "goal"
			return
	_selected_goal_id = StringName(String(_goal_states[0].get("id", "")))
	if should_activate:
		_selected_detail_kind = "goal"


func _ensure_selected_mission() -> void:
	var should_activate: bool = bool(_presenter().uses_mission_board_selection()) and (_active_left_tab == LEFT_TAB_LIST or _selected_detail_kind == "")
	if _mission_states.is_empty():
		_selected_mission_id = &""
		if _presenter().uses_mission_board_selection() and _selected_detail_kind == "mission":
			_selected_detail_kind = ""
		return
	for state in _mission_states:
		if StringName(String(state.get("id", ""))) == _selected_mission_id:
			if should_activate:
				_selected_detail_kind = "mission"
			return
	_selected_mission_id = StringName(String(_mission_states[0].get("id", "")))
	if should_activate:
		_selected_detail_kind = "mission"


func _select_item(index: int) -> void:
	if index < 0 or index >= _items.size():
		return
	_selected_item_id = _resource_id(_items[index])
	_selected_detail_kind = "item"
	_refresh_row_selection_styles()
	_refresh_selected_detail()


func _select_core_summary(index: int) -> void:
	if index < 0 or index >= _core_summary_states.size():
		return
	_selected_core_summary_index = index
	_selected_detail_kind = "core"
	var button: Button = null
	if list != null:
		button = list.get_node_or_null("Core%d" % index) as Button
	if button != null:
		button.button_pressed = false
		if button.has_method("set_momentary_mode"):
			button.set_momentary_mode()
	_refresh_selected_detail()


func _select_goal(index: int) -> void:
	if index < 0 or index >= _goal_states.size():
		return
	_selected_goal_id = StringName(String(_goal_states[index].get("id", "")))
	_selected_detail_kind = "goal"
	_refresh_row_selection_styles()
	_refresh_selected_detail()


func _select_mission(index: int) -> void:
	if index < 0 or index >= _mission_states.size():
		return
	_selected_mission_id = StringName(String(_mission_states[index].get("id", "")))
	_selected_detail_kind = "mission"
	_refresh_row_selection_styles()
	_refresh_selected_detail()


func _add_row(row_name: String, parent: VBoxContainer = null) -> Button:
	if row_button_scene == null:
		push_error("HubTerminalScreen2D: missing row button scene.")
		return null
	var button := row_button_scene.instantiate() as Button
	if button == null:
		push_error("HubTerminalScreen2D: row button scene root must be Button.")
		return null
	button.name = row_name
	button.text = ""
	var target := parent if parent != null else list
	if target == null:
		button.queue_free()
		return null
	target.add_child(button)
	return button


func _configure_item_row(button: Button, item: Resource) -> void:
	if button == null:
		return
	if not button.has_method("set_row"):
		button.text = _item_text(item)
		return
	var data := _item_row_data(item)
	var active_selected := _selected_detail_kind == "item" and _resource_id(item) == _selected_item_id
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


func _configure_goal_row(button: Button, state: Dictionary) -> void:
	if button == null:
		return
	if not button.has_method("set_row"):
		button.text = _meta_goal_text(state)
		return
	var category := String(state.get("category", "stage"))
	var category_label := _ui(&"challenge_goal_label") if category == "challenge" else _ui(&"stage_goal_label")
	var title := "[%s] %s" % [category_label, String(state.get("display_name", ""))]
	var body := String(state.get("description", ""))
	var completed := bool(state.get("completed", false))
	var locked := not bool(state.get("unlocked", true))
	var status := _ui(&"row_status_complete") if completed else _ui(&"row_status_locked") if locked else _ui(&"row_status_active")
	if not completed and not locked:
		status = _ui(&"meta_goal_progress_status_format") % [float(state.get("progress", 0.0)), float(state.get("target", 1.0))]
	var active_selected := _selected_detail_kind == "goal" and StringName(String(state.get("id", ""))) == _selected_goal_id
	button.set_row(title, body, status, "", completed, locked, false, active_selected)


func _configure_mission_row(button: Button, state: Dictionary) -> void:
	if button == null:
		return
	if not button.has_method("set_row"):
		button.text = _mission_text(state)
		return
	var title := "[%s] %s" % [String(state.get("difficulty_label", "I")), String(state.get("title", ""))]
	var body := String(state.get("description", ""))
	var progress := float(state.get("progress", 0.0))
	var target := maxf(1.0, float(state.get("target", 1.0)))
	var status := _ui(&"mission_progress_status_format", "%.0f/%.0f  +%d") % [
		progress,
		target,
		int(state.get("reward_coins", 0)),
	]
	var active_selected := _selected_detail_kind == "mission" and StringName(String(state.get("id", ""))) == _selected_mission_id
	button.set_row(title, body, status, "", false, false, false, active_selected)


func _refresh_row_selection_styles() -> void:
	match _selected_detail_kind:
		"item":
			if list == null:
				return
			for i in range(_items.size()):
				var button := list.get_node_or_null("Item%d" % i) as Button
				if button != null:
					_configure_item_row(button, _items[i])
		"mission":
			if list == null:
				return
			for i in range(_mission_states.size()):
				var button := list.get_node_or_null("Mission%d" % i) as Button
				if button != null:
					_configure_mission_row(button, _mission_states[i])
		"goal":
			if goal_list == null:
				return
			for i in range(_goal_states.size()):
				var button := goal_list.get_node_or_null("Goal%d" % i) as Button
				if button != null:
					_configure_goal_row(button, _goal_states[i])


func _item_row_data(item: Resource) -> Dictionary:
	return _presenter().item_row_data(item)


func _locked_row_data(item: Resource) -> Dictionary:
	return {
		"title": _display_name(item),
		"body": "%s\n%s" % [_description(item), _format_shop_unlock_requirements(item)],
		"status": _ui(&"row_status_locked"),
		"locked": true,
	}


func _clear_dynamic_rows(container: VBoxContainer = null, keep_empty_label: Label = null) -> void:
	var target := container if container != null else list
	var empty := keep_empty_label if keep_empty_label != null else empty_label
	if target == null:
		return
	for child in target.get_children():
		if child == empty:
			continue
		target.remove_child(child)
		child.queue_free()


func _refresh_empty_state(empty: bool, target_label: Label = null) -> void:
	var label := target_label if target_label != null else empty_label
	if label == null:
		return
	label.text = _ui(&"empty_text")
	label.visible = empty


func _item_text(item: Resource) -> String:
	return _presenter().item_text(item)


func _item_disabled(item: Resource) -> bool:
	return _presenter().item_disabled(item)


func _activate_item(index: int) -> void:
	_presenter().activate_item(index)


func _activate_selected_detail() -> void:
	if _selected_detail_kind != "item":
		return
	var index := _selected_item_index()
	if index < 0:
		return
	if selected_detail_action_button != null and selected_detail_action_button.disabled:
		MenuMotion.invalid_pulse(self, selected_detail_panel if selected_detail_panel != null else selected_detail_action_button, menu_motion_config)
		return
	MenuMotion.button_press(self, selected_detail_action_button, menu_motion_config)
	_activate_item(index)


func _selected_item_index() -> int:
	for i in range(_items.size()):
		if _resource_id(_items[i]) == _selected_item_id:
			return i
	return -1


func _selected_item() -> Resource:
	var index := _selected_item_index()
	if index >= 0:
		return _items[index]
	return null


func _selected_goal_state() -> Dictionary:
	for state in _goal_states:
		if state is Dictionary and StringName(String(state.get("id", ""))) == _selected_goal_id:
			return state
	return {}


func _selected_mission_state() -> Dictionary:
	for state in _mission_states:
		if state is Dictionary and StringName(String(state.get("id", ""))) == _selected_mission_id:
			return state
	return {}


func _toggle_skill_tree(id: StringName) -> void:
	var text_id := String(id)
	if _equipped_tree_ids.has(text_id):
		_equipped_tree_ids.remove_at(_equipped_tree_ids.find(text_id))
	elif _equipped_tree_ids.size() < progression.get_skill_tree_slot_count():
		_equipped_tree_ids.append(text_id)
	progression.set_equipped_skill_trees(_equipped_tree_ids)


func _equip_skill_tree_if_possible(id: StringName) -> void:
	var text_id := String(id)
	if _equipped_tree_ids.has(text_id):
		return
	if _equipped_tree_ids.size() >= progression.get_skill_tree_slot_count():
		return
	_equipped_tree_ids.append(text_id)
	progression.set_equipped_skill_trees(_equipped_tree_ids)


func _buy_skill_slot() -> void:
	if progression == null:
		return
	if secondary_button != null and secondary_button.disabled:
		MenuMotion.invalid_pulse(self, secondary_button, menu_motion_config)
		return
	MenuMotion.success_pulse(self, secondary_button, menu_motion_config)
	progression.purchase_skill_tree_slot()
	_request_refresh()


func _buy_facility() -> void:
	if progression == null or facility_id == &"":
		return
	if facility_button != null and facility_button.disabled:
		MenuMotion.invalid_pulse(self, facility_button, menu_motion_config)
		return
	MenuMotion.success_pulse(self, facility_button, menu_motion_config)
	progression.purchase_facility_level(facility_id)
	_request_refresh()


func _facility_state(id: StringName) -> Dictionary:
	if progression == null or id == &"" or not progression.has_method("get_facility_states"):
		return {}
	for state in progression.get_facility_states():
		if state is Dictionary and StringName(String(state.get("id", ""))) == id:
			return state
	return {}


func _facility_disabled(state: Dictionary) -> bool:
	if progression == null:
		return true
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	if not bool(state.get("unlocked", false)) or level >= max_level:
		return true
	if progression.has_method("can_purchase_facility_level"):
		return not progression.can_purchase_facility_level(StringName(String(state.get("id", ""))))
	return progression.currency < int(state.get("next_cost", 0))


func _apply_facility_page_state(state: Dictionary) -> void:
	var title := String(state.get("display_name", ""))
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	if facility_title_label != null:
		facility_title_label.text = _ui(&"facility_upgrade_title", "设施升级")
	if facility_level_label != null:
		facility_level_label.text = _facility_level_text(state)
	if facility_description_label != null:
		facility_description_label.text = "%s\n%s" % [_ui(&"facility_description_title", title), String(state.get("description", ""))]
	if facility_effect_label != null:
		facility_effect_label.text = "%s\n%s" % [_ui(&"facility_effect_title"), _facility_effect_text(state)]
	_refresh_facility_cost_rows(state)
	if facility_button != null:
		facility_button.visible = true
		facility_button.disabled = _facility_disabled(state)
		if not bool(state.get("unlocked", false)):
			facility_button.text = _ui(&"detail_action_locked")
		elif level >= max_level:
			facility_button.text = _ui(&"facility_max_level_text", _ui(&"detail_action_maxed"))
		else:
			facility_button.text = _ui(&"facility_button_text", facility_button.text)


func _refresh_facility_cost_rows(state: Dictionary) -> void:
	if facility_cost_slots == null:
		return
	_clear_container(facility_cost_slots)
	var show_costs := _facility_has_next_cost(state)
	if show_costs:
		var row = _add_cost_row(_ui(&"facility_cost_title"), facility_cost_slots)
		if row != null and row.has_method("set_costs"):
			var coin_cost := int(state.get("next_cost", 0))
			var resource_costs: Array = state.get("next_resource_costs", []) if state.get("next_resource_costs", []) is Array else []
			row.set_costs(coin_cost, resource_costs, progression != null and progression.currency >= coin_cost)
	facility_cost_slots.visible = show_costs
	if facility_cost_title_label != null:
		facility_cost_title_label.visible = show_costs


func _facility_level_text(state: Dictionary) -> String:
	var title := String(state.get("display_name", ""))
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	if not bool(state.get("unlocked", false)):
		return _ui(&"facility_locked_label_format", "%s / 核心 Lv%d 解锁") % [title, int(state.get("unlock_pilot_level", 1))]
	return _ui(&"facility_level_format", "%s Lv%d/%d") % [title, level, max_level]


func _facility_effect_text(state: Dictionary) -> String:
	var effects = state.get("effects", {})
	if not (effects is Dictionary) or effects.is_empty():
		return _ui(&"facility_no_effect_text")
	var lines := PackedStringArray()
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	var next_level := mini(level + 1, max_level)
	var keys: Array = effects.keys()
	keys.sort()
	for key in keys:
		var current_value = _facility_effect_value_at(effects[key], level)
		var next_value = _facility_effect_value_at(effects[key], next_level)
		lines.append(_ui(&"facility_effect_line_format", "%s  %s -> %s") % [
			_facility_effect_name(String(key)),
			_format_facility_effect_value(String(key), current_value),
			_format_facility_effect_value(String(key), next_value),
		])
	return "\n".join(lines)


func _facility_effect_value_at(value: Variant, level: int) -> Variant:
	if value is Array:
		if value.is_empty():
			return 0
		return value[clampi(level, 0, value.size() - 1)]
	return value


func _facility_effect_name(key: String) -> String:
	var names = ui_text.get(&"facility_effect_names") if ui_text != null else {}
	if names is Dictionary and names.has(key):
		return String(names[key])
	return key


func _format_facility_effect_value(key: String, value: Variant) -> String:
	var types = ui_text.get(&"facility_effect_value_types") if ui_text != null else {}
	var value_type := String(types.get(key, "plain")) if types is Dictionary else "plain"
	match value_type:
		"percent":
			return _ui(&"facility_effect_percent_format", "%.0f%%") % (float(value) * 100.0)
		"multiplier":
			return _ui(&"facility_effect_multiplier_format", "%.2fx") % float(value)
		"integer":
			return _ui(&"facility_effect_integer_format", "%d") % int(round(float(value)))
	return _ui(&"facility_effect_plain_format", "%s") % str(value)


func _meta_goal_text(state: Dictionary) -> String:
	var category := String(state.get("category", "stage"))
	var category_label := _ui(&"challenge_goal_label") if category == "challenge" else _ui(&"stage_goal_label")
	var title := String(state.get("display_name", ""))
	var description := String(state.get("description", ""))
	if not bool(state.get("unlocked", true)):
		return _ui(&"meta_goal_locked_format") % [category_label, title, description]
	if bool(state.get("completed", false)):
		return _ui(&"meta_goal_completed_format") % [category_label, title, description]
	return _ui(&"meta_goal_item_format") % [
		category_label,
		title,
		description,
		float(state.get("progress", 0.0)),
		float(state.get("target", 1.0)),
	]


func _mission_text(state: Dictionary) -> String:
	return "%s\n%s\n%s" % [
		String(state.get("title", "")),
		String(state.get("description", "")),
		_ui(&"mission_progress_status_format", "%.0f/%.0f  +%d") % [
			float(state.get("progress", 0.0)),
			float(state.get("target", 1.0)),
			int(state.get("reward_coins", 0)),
		],
	]


func _refresh_selected_detail() -> void:
	if selected_detail_title_label == null and selected_detail_body_label == null and selected_detail_action_button == null:
		return
	var data := {}
	if _selected_detail_kind == "core":
		data = _selected_core_detail_data(_selected_core_summary_state())
	elif _selected_detail_kind == "mission":
		data = _selected_mission_detail_data(_selected_mission_state())
	elif _selected_detail_kind == "goal":
		data = _selected_goal_detail_data(_selected_goal_state())
	elif _selected_detail_kind == "item":
		data = _selected_item_detail_data(_selected_item())
	if data.is_empty():
		data = {
			"title": _ui(&"selected_detail_heading"),
			"status": "",
			"body": _ui(&"selected_detail_empty_text"),
			"requirements": "",
			"cost": "",
			"action_text": _ui(&"detail_action_view_only"),
			"action_disabled": true,
		}
	_apply_selected_detail_data(data)


func _selected_core_summary_state() -> Dictionary:
	if _selected_core_summary_index < 0 or _selected_core_summary_index >= _core_summary_states.size():
		return {}
	return _core_summary_states[_selected_core_summary_index]


func _selected_core_detail_data(state: Dictionary) -> Dictionary:
	return _presenter().selected_core_detail_data(state)


func _apply_selected_detail_data(data: Dictionary) -> void:
	var signature := "%s|%s|%s|%s|%s|%s" % [
		String(data.get("title", "")),
		String(data.get("status", "")),
		String(data.get("body", "")),
		String(data.get("requirements", "")),
		String(data.get("cost", "")),
		String(data.get("action_text", "")),
	]
	if selected_detail_title_label != null:
		selected_detail_title_label.text = String(data.get("title", ""))
	if selected_detail_status_label != null:
		selected_detail_status_label.text = String(data.get("status", ""))
		selected_detail_status_label.visible = selected_detail_status_label.text != ""
	if selected_detail_body_label != null:
		selected_detail_body_label.text = String(data.get("body", ""))
	var requirements := String(data.get("requirements", ""))
	if selected_detail_requirements_label != null:
		selected_detail_requirements_label.text = _detail_field_text(_ui(&"selected_detail_requirements_title"), requirements)
		selected_detail_requirements_label.visible = requirements != ""
	var cost := String(data.get("cost", ""))
	if selected_detail_cost_label != null:
		selected_detail_cost_label.text = _detail_field_text(_ui(&"selected_detail_cost_title"), cost)
		selected_detail_cost_label.visible = cost != ""
	if selected_detail_action_button != null:
		selected_detail_action_button.text = String(data.get("action_text", _ui(&"detail_action_view_only")))
		selected_detail_action_button.disabled = bool(data.get("action_disabled", true))
	if signature != _last_detail_signature:
		_last_detail_signature = signature
		if _active and selected_detail_panel != null:
			MenuMotion.content_switch(self, selected_detail_panel, menu_motion_config)


func _selected_item_detail_data(item: Resource) -> Dictionary:
	return _presenter().selected_item_detail_data(item)


func _selected_goal_detail_data(state: Dictionary) -> Dictionary:
	if state.is_empty():
		return {}
	var category := String(state.get("category", "stage"))
	var category_label := _ui(&"challenge_goal_label") if category == "challenge" else _ui(&"stage_goal_label")
	var completed := bool(state.get("completed", false))
	var locked := not bool(state.get("unlocked", true))
	var status := _ui(&"row_status_complete") if completed else _ui(&"row_status_locked") if locked else _ui(&"selected_detail_progress_format") % [float(state.get("progress", 0.0)), float(state.get("target", 1.0))]
	return {
		"title": "[%s] %s" % [category_label, String(state.get("display_name", ""))],
		"status": status,
		"body": String(state.get("description", "")),
		"requirements": _format_meta_goal_requirements(state) if locked else "",
		"cost": "",
		"action_text": _ui(&"detail_action_view_only"),
		"action_disabled": true,
	}


func _selected_mission_detail_data(state: Dictionary) -> Dictionary:
	if state.is_empty():
		return {}
	var progress := float(state.get("progress", 0.0))
	var target := maxf(1.0, float(state.get("target", 1.0)))
	return {
		"title": "[%s] %s" % [String(state.get("difficulty_label", "I")), String(state.get("title", ""))],
		"status": _ui(&"mission_detail_status_format", "进度 %.0f/%.0f") % [progress, target],
		"body": String(state.get("description", "")),
		"requirements": "",
		"cost": _ui(&"mission_detail_reward_format", "奖励金币 +%d") % int(state.get("reward_coins", 0)),
		"action_text": _ui(&"detail_action_view_only"),
		"action_disabled": true,
	}


func _detail_field_text(title: String, body: String) -> String:
	if body == "":
		return ""
	if title == "":
		return body
	return "%s\n%s" % [title, body]


func _format_meta_goal_requirements(state: Dictionary) -> String:
	var names: Array = state.get("required_goal_names", []) if state.get("required_goal_names", []) is Array else []
	var parts: Array[String] = []
	for goal_name in names:
		if String(goal_name) != "":
			parts.append(_ui(&"unlock_goal_format") % String(goal_name))
	return _ui(&"unlock_requirements_joiner").join(parts) if not parts.is_empty() else _ui(&"selected_detail_no_requirements_text")


func _mode_focus_text() -> String:
	return _presenter().focus_text()


func _selected_ship_name() -> String:
	if progression == null or not progression.has_method("get_selected_player_variant"):
		return ""
	var variant: Resource = progression.get_selected_player_variant()
	return _display_name(variant)


func _selected_ship_mastery() -> int:
	if progression == null or not progression.has_method("get_selected_player_variant") or not progression.has_method("get_player_variant_mastery"):
		return 0
	var variant: Resource = progression.get_selected_player_variant()
	return progression.get_player_variant_mastery(_resource_id(variant))


func _equipped_tree_names_text() -> String:
	var names: Array[String] = []
	for id in _equipped_tree_ids:
		var tree: Resource = catalog.find_skill_tree(StringName(id)) if catalog != null and catalog.has_method("find_skill_tree") else null
		var title := _display_name(tree)
		if title != "":
			names.append(title)
	return "\n".join(names)


func _equipped_skill_tree_mastery_total() -> int:
	if progression == null or not progression.has_method("get_skill_tree_mastery"):
		return 0
	var total := 0
	for id in _equipped_tree_ids:
		total += progression.get_skill_tree_mastery(StringName(id))
	return total


func _permanent_upgrade_totals() -> Array[int]:
	var level_total := 0
	var max_total := 0
	if catalog == null:
		return [level_total, max_total]
	for upgrade in catalog.permanent_upgrades:
		if upgrade == null:
			continue
		var id := _resource_id(upgrade)
		level_total += progression.get_permanent_upgrade_level(id) if progression != null and progression.has_method("get_permanent_upgrade_level") else 0
		max_total += int(_resource_property(upgrade, &"max_level", 0))
	return [level_total, max_total]


func _meta_goal_counts() -> Array[int]:
	var stage_done := 0
	var stage_total := 0
	var challenge_done := 0
	var challenge_total := 0
	var states := _goal_states
	if states.is_empty() and progression != null and progression.has_method("get_meta_goal_states"):
		for state in progression.get_meta_goal_states():
			if state is Dictionary:
				states.append(state)
	for state in states:
		var challenge := String(state.get("category", "stage")) == "challenge"
		if challenge:
			challenge_total += 1
			challenge_done += 1 if bool(state.get("completed", false)) else 0
		else:
			stage_total += 1
			stage_done += 1 if bool(state.get("completed", false)) else 0
	return [stage_done, stage_total, challenge_done, challenge_total]


func _next_goal_text() -> String:
	if not _presenter().shows_next_goal():
		next_goal_label.visible = false
		return ""
	if progression != null and progression.has_method("get_next_goal_hint"):
		var hinted: Dictionary = progression.get_next_goal_hint()
		if not hinted.is_empty():
			return _format_next_goal_text(hinted)
	var state := _next_goal_state()
	if state.is_empty():
		next_goal_label.visible = false
		return ""
	return _format_next_goal_text(state)


func _format_next_goal_text(state: Dictionary) -> String:
	next_goal_label.visible = true
	var category := String(state.get("category", "stage"))
	var category_label := _ui(&"challenge_goal_label") if category == "challenge" else _ui(&"stage_goal_label")
	return _render_template(_next_goal_template, {
		"category": category_label,
		"title": String(state.get("display_name", "")),
		"description": String(state.get("description", "")),
		"progress": int(round(float(state.get("progress", 0.0)))),
		"target": int(round(float(state.get("target", 1.0)))),
	})


func _next_goal_state() -> Dictionary:
	var states: Array = []
	if progression != null and progression.has_method("get_meta_goal_states"):
		states.append_array(progression.get_meta_goal_states())
	for state in states:
		if state is Dictionary and bool(state.get("unlocked", true)) and not bool(state.get("completed", false)):
			return state
	for state in states:
		if state is Dictionary and not bool(state.get("completed", false)):
			return state
	return {}


func _locked_item_text(item: Resource) -> String:
	return _ui(&"locked_item_format") % [_display_name(item), _description(item), _format_shop_unlock_requirements(item)]


func _shop_item_unlocked(item: Resource) -> bool:
	if progression == null or not progression.has_method("get_shop_unlock_state"):
		return true
	var state: Dictionary = progression.get_shop_unlock_state(item)
	return bool(state.get("unlocked", true))


func _format_shop_unlock_requirements(item: Resource) -> String:
	if progression == null or not progression.has_method("get_shop_unlock_state"):
		return _ui(&"no_unlock_requirement_text")
	var state: Dictionary = progression.get_shop_unlock_state(item)
	var requirements: Array = state.get("requirements", []) if state.get("requirements", []) is Array else []
	var parts: Array[String] = []
	for requirement in requirements:
		if not (requirement is Dictionary) or bool(requirement.get("satisfied", false)):
			continue
		match String(requirement.get("kind", "")):
			"pilot_level":
				parts.append(_ui(&"unlock_pilot_level_format") % int(requirement.get("required", 0)))
			"player_variant_mastery", "skill_tree_mastery":
				parts.append(_ui(&"unlock_mastery_format") % [String(requirement.get("display_name", "")), int(requirement.get("required", 0))])
			"meta_goal":
				parts.append(_ui(&"unlock_goal_format") % String(requirement.get("display_name", "")))
	var joiner := _ui(&"unlock_requirements_joiner")
	return joiner.join(parts) if not parts.is_empty() else _ui(&"no_unlock_requirement_text")


func _shop_item_cost(item: Resource) -> int:
	return _presenter().shop_item_cost(item)


func _wallet_text() -> String:
	var coins := progression.currency if progression != null else 0
	var base := _ui(&"currency_format") % coins
	var resources := _resource_inventory_text()
	if resources == "":
		return base
	var format := _ui(&"resource_inventory_format", "RES %s")
	if format == "":
		return "%s\n%s" % [base, resources]
	return "%s\n%s" % [base, format % resources]


func _resource_inventory_text() -> String:
	if progression == null or not progression.has_method("get_resource_inventory"):
		return _ui(&"resource_inventory_empty_text", "none")
	var inventory: Dictionary = progression.get_resource_inventory()
	var parts: Array[String] = []
	for material_resource in _catalog_materials():
		var id := _resource_id(material_resource)
		var amount := int(inventory.get(String(id), 0))
		if amount > 0:
			parts.append(_ui(&"resource_inventory_item_format", "%s x%d") % [_display_name(material_resource), amount])
	for id in inventory.keys():
		if _inventory_id_already_listed(String(id), parts):
			continue
		var amount := int(inventory.get(id, 0))
		if amount > 0:
			parts.append(_ui(&"resource_inventory_item_format", "%s x%d") % [String(id), amount])
	if parts.is_empty():
		return _ui(&"resource_inventory_empty_text", "none")
	return _ui(&"resource_inventory_joiner", " / ").join(parts)


func _inventory_id_already_listed(id: String, _parts: Array[String]) -> bool:
	for material_resource in _catalog_materials():
		if String(_resource_id(material_resource)) == id:
			return true
	return false


func _catalog_has_material_id(id: String) -> bool:
	for material_resource in _catalog_materials():
		if String(_resource_id(material_resource)) == id:
			return true
	return false


func _cost_text(coin_cost: int, resource_cost_states: Array) -> String:
	var parts: Array[String] = []
	parts.append(_ui(&"coin_cost_format", "COIN %d") % coin_cost)
	var resource_text := _resource_cost_states_text(resource_cost_states)
	if resource_text != "":
		parts.append(resource_text)
	return _ui(&"resource_cost_joiner", " / ").join(parts)


func _permanent_resource_cost_states(id: StringName) -> Array:
	if progression != null and progression.has_method("get_permanent_upgrade_resource_cost_states"):
		return progression.get_permanent_upgrade_resource_cost_states(id)
	return []


func _resource_cost_states_text(states: Array) -> String:
	var parts: Array[String] = []
	for state in states:
		if not (state is Dictionary):
			continue
		parts.append(_ui(&"resource_cost_item_format", "%s %d/%d") % [
			String(state.get("display_name", state.get("id", ""))),
			int(state.get("owned", 0)),
			int(state.get("required", 0)),
		])
	return _ui(&"resource_cost_joiner", " / ").join(parts)


func _permanent_value(item: Resource, level: int) -> float:
	if item != null and item.has_method("value_at_level"):
		return float(item.value_at_level(level))
	return float(_resource_property(item, &"value_per_level", 0.0)) * float(level)


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _catalog_materials() -> Array:
	if catalog == null:
		return []
	var value = catalog.get(&"materials")
	return value if value is Array else []


func _display_name(resource: Resource) -> String:
	return String(_resource_property(resource, &"display_name", ""))


func _description(resource: Resource) -> String:
	return String(_resource_property(resource, &"description", ""))


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _request_refresh() -> void:
	_refresh_requested = true
	if not _active:
		return
	if _deferred_refresh_scheduled:
		return
	_deferred_refresh_scheduled = true
	_refresh.call_deferred()


func _flush_refresh() -> void:
	if not _refresh_requested:
		return
	_refresh()


func _capture_scene_templates() -> void:
	_pilot_context_template = _ui(&"pilot_context_format", pilot_context_label.text if pilot_context_label != null else "")
	_loadout_context_template = _ui(&"loadout_context_format", loadout_context_label.text if loadout_context_label != null else "")
	_focus_body_template = _mode_focus_template()
	_next_goal_template = _ui(&"next_goal_template", next_goal_label.text if next_goal_label != null else "")


func _render_template(template: String, values: Dictionary) -> String:
	var result := template
	for key in values.keys():
		result = result.replace("{%s}" % str(key), str(values[key]))
	return result


func _ui(property: StringName, fallback := "") -> String:
	if ui_text == null:
		return fallback
	var value = ui_text.get(property)
	if value == null or String(value) == "":
		return fallback
	return String(value)


func _apply_static_texts() -> void:
	var title := _mode_title()
	var title_label := get_node_or_null("Panel/Margin/VBox/Header/Title") as Label
	if title_label != null and title != "":
		title_label.text = title
	if focus_title_label != null:
		focus_title_label.text = _ui(&"current_status_heading", title)
	if selected_detail_heading_label != null:
		selected_detail_heading_label.text = _ui(&"selected_detail_heading", selected_detail_heading_label.text)
	if list_title_label != null:
		list_title_label.text = _presenter().list_title_text(list_title_label.text)
	if goal_title_label != null:
		goal_title_label.text = _ui(&"mission_board_goal_tab_text", goal_title_label.text)
	if list_tab_button != null:
		list_tab_button.text = _presenter().list_tab_text(list_tab_button.text)
	if goal_tab_button != null:
		goal_tab_button.text = _ui(&"mission_board_goal_tab_text", goal_tab_button.text)
	if facility_tab_button != null:
		facility_tab_button.text = _ui(&"facility_upgrade_tab_text", facility_tab_button.text)
	if facility_title_label != null:
		facility_title_label.text = _ui(&"facility_upgrade_title", facility_title_label.text)
	if facility_cost_title_label != null:
		facility_cost_title_label.text = _ui(&"facility_cost_title", facility_cost_title_label.text)
	if close_button != null:
		close_button.text = _ui(&"close_button_text", close_button.text)
	if facility_button != null:
		facility_button.text = _ui(&"facility_button_text", facility_button.text)
	if secondary_button != null:
		secondary_button.text = _ui(&"secondary_button_text", secondary_button.text)


func _mode_title() -> String:
	return _presenter().mode_title()


func _mode_focus_template() -> String:
	return _presenter().focus_template(focus_body_label.text if focus_body_label != null else "")
