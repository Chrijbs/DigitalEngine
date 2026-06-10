class_name HubTerminalScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")
const HubTerminalHangarPresenter := preload("res://scripts/ui/hub_terminal_hangar_presenter_2d.gd")
const HubTerminalCorePresenter := preload("res://scripts/ui/hub_terminal_core_presenter_2d.gd")
const HubTerminalWorkshopPresenter := preload("res://scripts/ui/hub_terminal_workshop_presenter_2d.gd")
const HubTerminalMissionBoardPresenter := preload("res://scripts/ui/hub_terminal_mission_board_presenter_2d.gd")
const HubTerminalFacilitySection := preload("res://scripts/ui/hub_terminal_facility_section_2d.gd")
const HubTerminalDetailSection := preload("res://scripts/ui/hub_terminal_detail_section_2d.gd")
const HubTerminalStructuredSection := preload("res://scripts/ui/hub_terminal_structured_section_2d.gd")
const HubTerminalListSection := preload("res://scripts/ui/hub_terminal_list_section_2d.gd")

signal closed()
signal left_tab_changed(tab_id: String)

const MODE_HANGAR := "hangar"
const MODE_CORE := "core"
const MODE_WORKSHOP := "workshop"
const MODE_MISSION_BOARD := "mission_board"
const LEFT_TAB_LIST := "list"
const LEFT_TAB_GOALS := "goals"
const LEFT_TAB_FACILITY := "facility"
const MODE_PRESENTER_SCRIPTS := {
	MODE_HANGAR: HubTerminalHangarPresenter,
	MODE_CORE: HubTerminalCorePresenter,
	MODE_WORKSHOP: HubTerminalWorkshopPresenter,
	MODE_MISSION_BOARD: HubTerminalMissionBoardPresenter,
}

@export_enum("hangar", "core", "workshop", "mission_board") var mode := MODE_HANGAR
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
var _facility_section
var _detail_section
var _structured_section
var _list_section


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


func _facility():
	if _facility_section == null:
		_facility_section = HubTerminalFacilitySection.new(self)
	return _facility_section


func _detail():
	if _detail_section == null:
		_detail_section = HubTerminalDetailSection.new(self)
	return _detail_section


func _structured():
	if _structured_section == null:
		_structured_section = HubTerminalStructuredSection.new(self)
	return _structured_section


func _list():
	if _list_section == null:
		_list_section = HubTerminalListSection.new(self)
	return _list_section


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
	_shared_section_state_signature()


func _refresh_context() -> void:
	if pilot_context_label != null:
		var pilot: Dictionary = progression.get_pilot_level_state() if progression != null and progression.has_method("get_pilot_level_state") else {}
		pilot_context_label.text = _render_template(_pilot_context_template, {
			"level": int(pilot.get("level", 1)),
			"xp": int(pilot.get("xp", 0)),
			"next_xp": int(pilot.get("next_level_xp", 0)),
		})
	if loadout_context_label != null:
		loadout_context_label.text = _render_template(_loadout_context_template, {
			"ship_name": _selected_ship_name(),
		})


func _shared_section_state_signature() -> String:
	return "%d:%d:%s:%s:%s:%s" % [
		_items.size(),
		_mission_states.size(),
		String(_selected_item_id),
		String(_selected_mission_id),
		String(_selected_goal_id),
		_last_detail_signature,
	]


func _refresh_focus() -> void:
	if focus_body_label != null:
		focus_body_label.text = _mode_focus_text()
	if next_goal_label != null:
		next_goal_label.text = _next_goal_text()


func _refresh_wallet_chips() -> void:
	_structured().refresh_wallet_chips()


func _apply_header_wallet_visibility() -> void:
	_structured().apply_header_wallet_visibility()


func _refresh_structured_widgets() -> void:
	_structured().refresh_widgets()


func _refresh_resource_inventory_panel() -> void:
	_structured()._refresh_resource_inventory_panel()


func _refresh_structured_progress() -> void:
	_structured()._refresh_structured_progress()


func _refresh_structured_costs() -> void:
	_structured()._refresh_structured_costs()


func _add_selected_ship_mastery_meter() -> void:
	_structured().add_selected_ship_mastery_meter()


func _add_core_progress_meters() -> void:
	_structured().add_core_progress_meters()


func _add_meta_goal_meters() -> void:
	_structured()._add_meta_goal_meters()


func _add_mastery_meter(title: String, mastery: int) -> void:
	_structured().add_mastery_meter(title, mastery)


func _add_resource_chip(parent: Node) -> Node:
	return _structured().add_resource_chip(parent)


func _add_cost_row(title: String, parent: Node = null) -> Node:
	return _structured().add_cost_row(title, parent)


func _add_progress_meter(title: String, current: float, target: float, value_text := "", completed := false, locked := false) -> Node:
	return _structured().add_progress_meter(title, current, target, value_text, completed, locked)


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _facility_has_next_cost(state: Dictionary) -> bool:
	return _facility().has_next_cost(state)


func _refresh_facility() -> void:
	_facility().refresh()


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
	_set_secondary_button_hidden()


func _set_secondary_button_hidden() -> void:
	if secondary_button != null:
		secondary_button.hide()


func _build_item_rows() -> void:
	_list().build_item_rows()


func _build_goal_rows() -> void:
	_list().build_goal_rows()


func _build_mission_rows() -> void:
	_list().build_mission_rows()


func _ensure_selected_item() -> void:
	_list().ensure_selected_item()


func _ensure_selected_goal() -> void:
	_list().ensure_selected_goal()


func _ensure_selected_mission() -> void:
	_list().ensure_selected_mission()


func _select_item(index: int) -> void:
	_list().select_item(index)


func _select_core_summary(index: int) -> void:
	_list().select_core_summary(index)


func _select_goal(index: int) -> void:
	_list().select_goal(index)


func _select_mission(index: int) -> void:
	_list().select_mission(index)


func _add_row(row_name: String, parent: VBoxContainer = null) -> Button:
	return _list().add_row(row_name, parent)


func _configure_item_row(button: Button, item: Resource) -> void:
	_list().configure_item_row(button, item)


func _configure_goal_row(button: Button, state: Dictionary) -> void:
	_list().configure_goal_row(button, state)


func _configure_mission_row(button: Button, state: Dictionary) -> void:
	_list().configure_mission_row(button, state)


func _refresh_row_selection_styles() -> void:
	_list().refresh_row_selection_styles()


func _item_row_data(item: Resource) -> Dictionary:
	return _list().item_row_data(item)


func _locked_row_data(item: Resource) -> Dictionary:
	return _list().locked_row_data(item)


func _clear_dynamic_rows(container: VBoxContainer = null, keep_empty_label: Label = null) -> void:
	_list().clear_dynamic_rows(container, keep_empty_label)


func _refresh_empty_state(empty: bool, target_label: Label = null) -> void:
	_list().refresh_empty_state(empty, target_label)


func _item_text(item: Resource) -> String:
	return _list().item_text(item)


func _item_disabled(item: Resource) -> bool:
	return _list().item_disabled(item)


func _activate_item(index: int) -> void:
	_list().activate_item(index)


func _activate_selected_detail() -> void:
	_list().activate_selected_detail()


func _selected_item_index() -> int:
	return _list().selected_item_index()


func _selected_item() -> Resource:
	return _list().selected_item()


func _selected_goal_state() -> Dictionary:
	return _list().selected_goal_state()


func _selected_mission_state() -> Dictionary:
	return _list().selected_mission_state()


func _buy_facility() -> void:
	_facility().buy()


func _facility_state(id: StringName) -> Dictionary:
	return _facility().facility_state(id)


func _facility_disabled(state: Dictionary) -> bool:
	return _facility().disabled(state)


func _apply_facility_page_state(state: Dictionary) -> void:
	_facility()._apply_page_state(state)


func _refresh_facility_cost_rows(state: Dictionary) -> void:
	_facility()._refresh_cost_rows(state)


func _facility_level_text(state: Dictionary) -> String:
	return _facility()._level_text(state)


func _facility_effect_text(state: Dictionary) -> String:
	return _facility()._effect_text(state)


func _facility_effect_value_at(value: Variant, level: int) -> Variant:
	return _facility()._effect_value_at(value, level)


func _facility_effect_name(key: String) -> String:
	return _facility()._effect_name(key)


func _format_facility_effect_value(key: String, value: Variant) -> String:
	return _facility()._format_effect_value(key, value)


func _meta_goal_text(state: Dictionary) -> String:
	return _list().meta_goal_text(state)


func _mission_text(state: Dictionary) -> String:
	return _list().mission_text(state)


func _refresh_selected_detail() -> void:
	_detail().refresh_selected_detail()


func _selected_core_summary_state() -> Dictionary:
	if _selected_core_summary_index < 0 or _selected_core_summary_index >= _core_summary_states.size():
		return {}
	return _core_summary_states[_selected_core_summary_index]


func _selected_core_detail_data(state: Dictionary) -> Dictionary:
	return _presenter().selected_core_detail_data(state)


func _apply_selected_detail_data(data: Dictionary) -> void:
	_detail().apply_selected_detail_data(data)


func _selected_item_detail_data(item: Resource) -> Dictionary:
	return _presenter().selected_item_detail_data(item)


func _selected_goal_detail_data(state: Dictionary) -> Dictionary:
	return _detail().goal_detail_data(state)


func _selected_mission_detail_data(state: Dictionary) -> Dictionary:
	return _detail().mission_detail_data(state)


func _detail_field_text(title: String, body: String) -> String:
	return _detail()._detail_field_text(title, body)


func _format_meta_goal_requirements(state: Dictionary) -> String:
	return _detail().format_meta_goal_requirements(state)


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
