class_name PreparationScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export var ui_text: Resource = preload("res://data/ui/preparation_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")
@export var route_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_route_button_2d.tscn")
@export_file("*.tscn") var main_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"
@export_file("*.tscn") var hub_scene_path := "res://scenes/meta/base_hub_2d.tscn"
@export var main_panel_path: NodePath = ^"SafeArea/Panel"
@export var action_panel_path: NodePath = ^"SafeArea/Panel/Root/VBox/Body/ActionPanel"

const TEXT_BINDINGS := [
	["SafeArea/Panel/Root/VBox/Header/Title", "screen_title"],
	["SafeArea/Panel/Root/VBox/Header/BackButton", "back_button_text"],
	["SafeArea/Panel/Root/VBox/Body/RoutePanel/Margin/VBox/Title", "route_panel_title"],
	["SafeArea/Panel/Root/VBox/Body/RoutePanel/Margin/VBox/Hint", "route_panel_hint"],
	["SafeArea/Panel/Root/VBox/Body/RoutePanel/Margin/VBox/RouteScroll/RouteList/EmptyLabel", "empty_text"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/Title", "loadout_panel_title"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StateCard/Margin/VBox/StateTitle", "route_card_title"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/HubButton", "hub_button_text"],
	["SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StartButton", "start_button_text"],
]

@onready var progression: Node = $ProgressionRepository
@onready var main_panel: Control = get_node_or_null(main_panel_path) as Control
@onready var action_panel: Control = get_node_or_null(action_panel_path) as Control
@onready var coin_label: Label = $SafeArea/Panel/Root/VBox/Header/CoinLabel
@onready var selected_route_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/SelectedRouteLabel
@onready var route_details_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StateCard/Margin/VBox/RouteDetailsLabel
@onready var hub_button: Button = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/HubButton
@onready var start_button: Button = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/StartButton
@onready var back_button: Button = $SafeArea/Panel/Root/VBox/Header/BackButton
@onready var route_list: VBoxContainer = $SafeArea/Panel/Root/VBox/Body/RoutePanel/Margin/VBox/RouteScroll/RouteList

var _route_buttons: Array[Button] = []
var _preview_route_map_id: StringName = &""


func _ready() -> void:
	_apply_static_texts()
	progression.configure(catalog)
	back_button.pressed.connect(_go_back)
	start_button.pressed.connect(_start_run)
	hub_button.pressed.connect(_open_hub)
	_build_route_buttons()
	_wire_static_motion()
	_refresh()
	call_deferred("_play_entry_motion")
	call_deferred("_release_ui_focus")


func _refresh() -> void:
	coin_label.text = _ui(&"currency_format") % progression.currency
	_refresh_routes()
	_refresh_summary()


func _refresh_routes() -> void:
	var route_maps := _route_maps()
	for i in range(_route_buttons.size()):
		var button := _route_buttons[i]
		var route_map: Resource = route_maps[i] if i < route_maps.size() else null
		button.visible = route_map != null
		if route_map == null:
			continue
		var id: StringName = _id(route_map)
		var unlocked := _route_unlocked(route_map)
		var selected: bool = unlocked and String(id) == progression.selected_route_map_id
		button.disabled = false
		button.text = _ui(&"selection_item_format") % [
			_route_button_prefix(selected, unlocked),
			_route_display_name(route_map, unlocked),
			_format_route_button_body(route_map),
		]


func _refresh_summary() -> void:
	var route_map: Resource = _preview_route_map()
	if route_map == null and progression.has_method("get_selected_route_map"):
		route_map = progression.get_selected_route_map()
	var unlocked := _route_unlocked(route_map)
	var selected_format := _ui(&"selected_route_format")
	var route_name := _route_display_name(route_map, unlocked) if route_map != null else _ui(&"no_route_text")
	selected_route_label.text = selected_format % route_name if selected_format != "" else route_name
	route_details_label.text = _format_route_details(route_map)
	start_button.disabled = route_map == null or not unlocked or String(_id(route_map)) != progression.selected_route_map_id


func _open_hub() -> void:
	get_tree().change_scene_to_file(hub_scene_path)


func _go_back() -> void:
	get_tree().change_scene_to_file(title_scene_path)


func _select_route(index: int) -> void:
	var route_maps := _route_maps()
	if index < 0 or index >= route_maps.size():
		return
	var route_map: Resource = route_maps[index]
	_preview_route_map_id = _id(route_map)
	if _route_unlocked(route_map):
		progression.select_route_map(_id(route_map))
	_refresh()


func _start_run() -> void:
	get_tree().change_scene_to_file(main_scene_path)


func _build_route_buttons() -> void:
	_clear_children(route_list)
	_route_buttons.clear()
	var route_maps := _route_maps()
	for i in range(route_maps.size()):
		var button := _add_button(route_list, route_button_scene, "Route%d" % i)
		if button == null:
			continue
		button.pressed.connect(_select_route.bind(i))
		_route_buttons.append(button)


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


func _format_route_button_body(route_map: Resource) -> String:
	if route_map == null:
		return ""
	var parts: Array[String] = []
	var unlock_status := _format_route_unlock_status(route_map)
	if unlock_status != "":
		parts.append(unlock_status)
	var difficulty := String(_resource_property(route_map, &"difficulty_label", ""))
	if difficulty != "":
		parts.append(difficulty)
	var reward_summary := String(_resource_property(route_map, &"reward_summary", ""))
	if reward_summary != "":
		parts.append(reward_summary)
	var description := String(_resource_property(route_map, &"description", ""))
	if description != "":
		parts.append(description)
	return "\n".join(parts)


func _format_route_details(route_map: Resource) -> String:
	if route_map == null:
		return _ui(&"no_route_text")
	var lines: Array[String] = []
	var detail_format := _ui(&"route_detail_format")
	var segment_lines := _format_route_segment_lines(route_map)
	var tags := _format_route_tags(route_map)
	var unlock_details := _format_route_unlock_details(route_map)
	if detail_format != "":
		var details := detail_format % [
			String(_resource_property(route_map, &"description", "")),
			String(_resource_property(route_map, &"difficulty_label", "")),
			String(_resource_property(route_map, &"reward_summary", "")),
			tags,
			segment_lines,
		]
		return "%s\n\n%s" % [details, unlock_details] if unlock_details != "" else details
	lines.append(String(_resource_property(route_map, &"description", "")))
	lines.append(String(_resource_property(route_map, &"difficulty_label", "")))
	lines.append(String(_resource_property(route_map, &"reward_summary", "")))
	if tags != "":
		lines.append(tags)
	if segment_lines != "":
		lines.append(segment_lines)
	if unlock_details != "":
		lines.append(unlock_details)
	return "\n".join(lines)


func _preview_route_map() -> Resource:
	if _preview_route_map_id == &"" or catalog == null or not catalog.has_method("find_route_map"):
		return null
	return catalog.find_route_map(_preview_route_map_id)


func _route_button_prefix(selected: bool, unlocked: bool) -> String:
	if selected:
		return _ui(&"selected_prefix")
	if not unlocked:
		return _ui(&"locked_prefix")
	return ""


func _route_display_name(route_map: Resource, unlocked: bool) -> String:
	if route_map == null:
		return _ui(&"no_route_text")
	var name := String(_resource_property(route_map, &"display_name", ""))
	if unlocked:
		return name
	var suffix := _ui(&"locked_route_suffix")
	return "%s%s" % [name, suffix] if suffix != "" else name


func _route_unlocked(route_map: Resource) -> bool:
	if route_map == null:
		return false
	if progression != null and progression.has_method("get_route_map_unlock_state"):
		var state: Dictionary = progression.get_route_map_unlock_state(route_map)
		return bool(state.get("unlocked", true))
	return true


func _route_unlock_state(route_map: Resource) -> Dictionary:
	if progression != null and progression.has_method("get_route_map_unlock_state"):
		return progression.get_route_map_unlock_state(route_map)
	return {"unlocked": true, "requirements": []}


func _format_route_unlock_status(route_map: Resource) -> String:
	return _ui(&"route_unlocked_text") if _route_unlocked(route_map) else _ui(&"route_locked_text")


func _format_route_unlock_details(route_map: Resource) -> String:
	var state := _route_unlock_state(route_map)
	if bool(state.get("unlocked", true)):
		return _ui(&"route_unlocked_text")
	var requirements: Array = state.get("requirements", []) if state.get("requirements", []) is Array else []
	if requirements.is_empty():
		return _ui(&"route_locked_text")
	var lines: Array[String] = []
	var title := _ui(&"route_unlock_requirements_title")
	if title != "":
		lines.append(title)
	for requirement in requirements:
		if requirement is Dictionary:
			lines.append(_format_route_unlock_requirement(requirement))
	var separator := _ui(&"route_unlock_requirement_separator")
	return (separator if separator != "" else "\n").join(lines)


func _format_route_unlock_requirement(requirement: Dictionary) -> String:
	var name := _format_requirement_display(requirement)
	if name == "":
		name = _requirement_fallback_name(String(requirement.get("kind", "")))
	var satisfied := bool(requirement.get("satisfied", false))
	var format := _ui(&"route_unlock_requirement_done_format") if satisfied else _ui(&"route_unlock_requirement_pending_format")
	return format % name if format != "" else name


func _format_requirement_display(requirement: Dictionary) -> String:
	var name := String(requirement.get("display_name", ""))
	if name == "":
		return ""
	var kind := String(requirement.get("kind", ""))
	if kind == "resource":
		return "%s %d/%d" % [
			name,
			int(requirement.get("current", requirement.get("owned", 0))),
			int(requirement.get("required", 0)),
		]
	return name


func _requirement_fallback_name(kind: String) -> String:
	match kind:
		"pilot_level":
			return "Pilot Level"
		"player_variant_mastery":
			return "Ship Mastery"
		"skill_tree_mastery":
			return "Mastery"
		"meta_goal":
			return "Goal"
		"resource":
			return "Resource"
		_:
			return "Requirement"


func _format_route_segment_lines(route_map: Resource) -> String:
	var segments = _resource_property(route_map, &"segments", [])
	if not (segments is Array):
		return ""
	var line_format := _ui(&"route_segment_line_format")
	var lines: Array[String] = []
	for segment in segments:
		if segment == null:
			continue
		var display_name := String(_resource_property(segment, &"display_name", ""))
		var reward_summary := _segment_reward_summary(segment)
		if line_format != "":
			lines.append(line_format % [display_name, reward_summary])
		else:
			lines.append("%s  %s" % [display_name, reward_summary])
	return "\n".join(lines)


func _segment_reward_summary(segment: Resource) -> String:
	var loot_table := _resource_property(segment, &"loot_table", null) as Resource
	if loot_table == null:
		return ""
	var entries = _resource_property(loot_table, &"entries", [])
	if not (entries is Array):
		return ""
	var names: Array[String] = []
	for entry in entries:
		var item := _resource_property(entry, &"item", null) as Resource
		var display_name := String(_resource_property(item, &"display_name", ""))
		if display_name != "" and not names.has(display_name):
			names.append(display_name)
	return ", ".join(names)


func _format_route_tags(route_map: Resource) -> String:
	var tags = _resource_property(route_map, &"feature_tags", [])
	if not (tags is Array):
		return ""
	var values: Array[String] = []
	for tag in tags:
		values.append(String(tag))
	var joiner := _ui(&"route_tag_joiner")
	return (joiner if joiner != "" else " / ").join(values)


func _route_maps() -> Array:
	if catalog == null:
		return []
	var value = catalog.get(&"route_maps")
	return value if value is Array else []


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _id(resource: Resource) -> StringName:
	var value = resource.get(&"id") if resource != null else &""
	if value is StringName:
		return value
	return StringName(str(value))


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
	for button in [back_button, hub_button, start_button]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func _play_entry_motion() -> void:
	MenuMotion.panel_in(self, main_panel, menu_motion_config)
	MenuMotion.content_switch(self, action_panel, menu_motion_config)
	for i in range(_route_buttons.size()):
		MenuMotion.row_enter(self, _route_buttons[i], menu_motion_config, i)
