class_name HubTerminalScreen2D
extends Control

signal closed()

const MODE_HANGAR := "hangar"
const MODE_SKILL_TERMINAL := "skill_terminal"
const MODE_WORKSHOP := "workshop"
const MODE_MISSION_BOARD := "mission_board"

@export_enum("hangar", "skill_terminal", "workshop", "mission_board") var mode := MODE_HANGAR
@export var facility_id: StringName = &""
@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export var ui_text: Resource = preload("res://data/ui/hub_terminal_ui_text_default.tres")
@export var row_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_shop_row_button_2d.tscn")

@export var progression_path: NodePath = ^"ProgressionRepository"
@export var currency_label_path: NodePath = ^"Panel/Margin/VBox/Header/CurrencyLabel"
@export var facility_button_path: NodePath = ^"Panel/Margin/VBox/ActionRow/FacilityButton"
@export var secondary_button_path: NodePath = ^"Panel/Margin/VBox/ActionRow/SecondaryButton"
@export var list_path: NodePath = ^"Panel/Margin/VBox/Body/ListPanel/Margin/VBox/Scroll/List"
@export var empty_label_path: NodePath = ^"Panel/Margin/VBox/Body/ListPanel/Margin/VBox/Scroll/List/EmptyLabel"
@export var close_button_path: NodePath = ^"Panel/Margin/VBox/Footer/CloseButton"
@export var pilot_context_label_path: NodePath = ^"Panel/Margin/VBox/ContextRow/PilotLabel"
@export var loadout_context_label_path: NodePath = ^"Panel/Margin/VBox/ContextRow/LoadoutLabel"
@export var focus_title_label_path: NodePath = ^"Panel/Margin/VBox/Body/InfoPanel/Margin/VBox/FocusTitle"
@export var focus_body_label_path: NodePath = ^"Panel/Margin/VBox/Body/InfoPanel/Margin/VBox/FocusBody"
@export var next_goal_label_path: NodePath = ^"Panel/Margin/VBox/Body/InfoPanel/Margin/VBox/NextGoal"

@onready var progression: ProgressionRepository2D = get_node_or_null(progression_path) as ProgressionRepository2D
@onready var currency_label: Label = get_node_or_null(currency_label_path) as Label
@onready var facility_button: Button = get_node_or_null(facility_button_path) as Button
@onready var secondary_button: Button = get_node_or_null(secondary_button_path) as Button
@onready var list: VBoxContainer = get_node_or_null(list_path) as VBoxContainer
@onready var empty_label: Label = get_node_or_null(empty_label_path) as Label
@onready var close_button: Button = get_node_or_null(close_button_path) as Button
@onready var pilot_context_label: Label = get_node_or_null(pilot_context_label_path) as Label
@onready var loadout_context_label: Label = get_node_or_null(loadout_context_label_path) as Label
@onready var focus_title_label: Label = get_node_or_null(focus_title_label_path) as Label
@onready var focus_body_label: Label = get_node_or_null(focus_body_label_path) as Label
@onready var next_goal_label: Label = get_node_or_null(next_goal_label_path) as Label

var _items: Array[Resource] = []
var _goal_states: Array[Dictionary] = []
var _equipped_tree_ids := PackedStringArray()
var _configured_progression: ProgressionRepository2D
var _pilot_context_template := ""
var _loadout_context_template := ""
var _focus_body_template := ""
var _next_goal_template := ""


func _ready() -> void:
	_capture_scene_templates()
	_apply_static_texts()
	if close_button != null:
		close_button.pressed.connect(func(): closed.emit())
	if facility_button != null:
		facility_button.pressed.connect(_buy_facility)
	if secondary_button != null:
		secondary_button.pressed.connect(_buy_skill_slot)
	_configure_progression()
	_refresh()


func bind(p_progression: ProgressionRepository2D, p_catalog: Resource) -> void:
	progression = p_progression
	catalog = p_catalog
	_configure_progression()
	_refresh()


func _configure_progression() -> void:
	if progression == null:
		return
	if _configured_progression == progression:
		return
	progression.configure(catalog)
	_configured_progression = progression
	if not progression.changed.is_connected(_request_refresh):
		progression.changed.connect(_request_refresh)


func _refresh() -> void:
	if not is_inside_tree():
		return
	_configure_progression()
	_equipped_tree_ids = progression.get_equipped_skill_tree_ids() if progression != null else PackedStringArray()
	if currency_label != null:
		currency_label.text = _ui(&"currency_format") % (progression.currency if progression != null else 0)
	_refresh_context()
	_refresh_facility()
	match mode:
		MODE_HANGAR:
			_refresh_hangar()
		MODE_SKILL_TERMINAL:
			_refresh_skill_terminal()
		MODE_WORKSHOP:
			_refresh_workshop()
		MODE_MISSION_BOARD:
			_refresh_mission_board()
	_refresh_focus()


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


func _refresh_facility() -> void:
	if facility_button == null:
		return
	var state := _facility_state(facility_id)
	facility_button.visible = not state.is_empty()
	if state.is_empty():
		return
	facility_button.text = _facility_text(state)
	facility_button.disabled = _facility_disabled(state)


func _refresh_hangar() -> void:
	_set_secondary_button_hidden()
	_items.clear()
	if catalog != null:
		_items.append_array(catalog.player_variants)
	_build_item_rows()


func _refresh_skill_terminal() -> void:
	_items.clear()
	if catalog != null:
		_items.append_array(catalog.skill_trees)
	_refresh_skill_slot_button()
	_build_item_rows()


func _refresh_workshop() -> void:
	_set_secondary_button_hidden()
	_items.clear()
	if catalog != null:
		_items.append_array(catalog.permanent_upgrades)
	_build_item_rows()


func _refresh_mission_board() -> void:
	_set_secondary_button_hidden()
	_goal_states.clear()
	if progression != null and progression.has_method("get_meta_goal_states"):
		for state in progression.get_meta_goal_states():
			if state is Dictionary:
				_goal_states.append(state)
	_build_goal_rows()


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
	_clear_dynamic_rows()
	for i in range(_items.size()):
		var button := _add_row("Item%d" % i)
		if button == null:
			continue
		var item: Resource = _items[i]
		button.text = _item_text(item)
		button.disabled = _item_disabled(item)
		button.pressed.connect(_activate_item.bind(i))
	_refresh_empty_state(_items.is_empty())


func _build_goal_rows() -> void:
	if list == null:
		return
	_clear_dynamic_rows()
	for i in range(_goal_states.size()):
		var button := _add_row("Goal%d" % i)
		if button == null:
			continue
		button.text = _meta_goal_text(_goal_states[i])
		button.disabled = true
	_refresh_empty_state(_goal_states.is_empty())


func _add_row(row_name: String) -> Button:
	if row_button_scene == null:
		push_error("HubTerminalScreen2D: missing row button scene.")
		return null
	var button := row_button_scene.instantiate() as Button
	if button == null:
		push_error("HubTerminalScreen2D: row button scene root must be Button.")
		return null
	button.name = row_name
	list.add_child(button)
	return button


func _clear_dynamic_rows() -> void:
	for child in list.get_children():
		if child == empty_label:
			continue
		list.remove_child(child)
		child.queue_free()


func _refresh_empty_state(empty: bool) -> void:
	if empty_label == null:
		return
	empty_label.text = _ui(&"empty_text")
	empty_label.visible = empty


func _item_text(item: Resource) -> String:
	if item == null:
		return ""
	var id := _resource_id(item)
	match mode:
		MODE_HANGAR:
			var selected := progression != null and String(id) == progression.selected_player_variant_id
			if progression != null and progression.is_player_variant_owned(id):
				return _ui(&"selected_ship_format") % [_ui(&"selected_prefix") if selected else "", _display_name(item), _description(item)] if selected else _ui(&"owned_ship_format") % [_display_name(item), _description(item)]
			if not _shop_item_unlocked(item):
				return _locked_item_text(item)
			return _ui(&"purchasable_item_format") % [_display_name(item), _description(item), _shop_item_cost(item)]
		MODE_SKILL_TERMINAL:
			var equipped := _equipped_tree_ids.has(String(id))
			if progression != null and progression.is_skill_tree_unlocked(id):
				return _ui(&"equipped_skill_format") % [_ui(&"selected_prefix") if equipped else "", _display_name(item), _description(item)] if equipped else _ui(&"unlocked_skill_format") % [_display_name(item), _description(item)]
			if not _shop_item_unlocked(item):
				return _locked_item_text(item)
			return _ui(&"purchasable_item_format") % [_display_name(item), _description(item), _shop_item_cost(item)]
		MODE_WORKSHOP:
			var level := progression.get_permanent_upgrade_level(id) if progression != null else 0
			var max_level := int(_resource_property(item, &"max_level", 5))
			if level >= max_level:
				return _ui(&"permanent_max_format") % [_display_name(item), level, max_level, _description(item)]
			if not _shop_item_unlocked(item):
				return _locked_item_text(item)
			return _ui(&"permanent_item_format") % [
				_display_name(item),
				level,
				max_level,
				_description(item),
				_permanent_value(item, level),
				String(_resource_property(item, &"value_suffix", "")),
				_shop_item_cost(item),
			]
	return _display_name(item)


func _item_disabled(item: Resource) -> bool:
	if progression == null or item == null:
		return true
	var id := _resource_id(item)
	match mode:
		MODE_HANGAR:
			if progression.is_player_variant_owned(id):
				return false
			return not _shop_item_unlocked(item) or progression.currency < _shop_item_cost(item)
		MODE_SKILL_TERMINAL:
			if progression.is_skill_tree_unlocked(id):
				return false
			return not _shop_item_unlocked(item) or progression.currency < _shop_item_cost(item)
		MODE_WORKSHOP:
			var level := progression.get_permanent_upgrade_level(id)
			var max_level := int(_resource_property(item, &"max_level", 5))
			return level >= max_level or not _shop_item_unlocked(item) or progression.currency < _shop_item_cost(item)
	return true


func _activate_item(index: int) -> void:
	if index < 0 or index >= _items.size() or progression == null:
		return
	var item: Resource = _items[index]
	var id := _resource_id(item)
	match mode:
		MODE_HANGAR:
			if progression.is_player_variant_owned(id):
				progression.select_player_variant(id)
			elif progression.purchase_player_variant(id):
				progression.select_player_variant(id)
		MODE_SKILL_TERMINAL:
			if progression.is_skill_tree_unlocked(id):
				_toggle_skill_tree(id)
			elif progression.purchase_skill_tree(id):
				_equip_skill_tree_if_possible(id)
		MODE_WORKSHOP:
			progression.purchase_permanent_upgrade(id)
	_request_refresh()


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
	progression.purchase_skill_tree_slot()
	_request_refresh()


func _buy_facility() -> void:
	if progression == null or facility_id == &"":
		return
	progression.purchase_facility_level(facility_id)
	_request_refresh()


func _facility_state(id: StringName) -> Dictionary:
	if progression == null or id == &"" or not progression.has_method("get_facility_states"):
		return {}
	for state in progression.get_facility_states():
		if state is Dictionary and StringName(String(state.get("id", ""))) == id:
			return state
	return {}


func _facility_text(state: Dictionary) -> String:
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	var title := String(state.get("display_name", ""))
	var description := String(state.get("description", ""))
	if not bool(state.get("unlocked", false)):
		return _ui(&"facility_locked_format") % [title, level, max_level, description, int(state.get("unlock_pilot_level", 1))]
	if level >= max_level:
		return _ui(&"facility_max_format") % [title, level, max_level, description]
	return _ui(&"facility_item_format") % [title, level, max_level, description, int(state.get("next_cost", 0))]


func _facility_disabled(state: Dictionary) -> bool:
	if progression == null:
		return true
	var level := int(state.get("level", 0))
	var max_level := int(state.get("max_level", 0))
	return not bool(state.get("unlocked", false)) or level >= max_level or progression.currency < int(state.get("next_cost", 0))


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


func _mode_focus_text() -> String:
	match mode:
		MODE_HANGAR:
			var variant: Resource = progression.get_selected_player_variant() if progression != null and progression.has_method("get_selected_player_variant") else null
			var ship_id := _resource_id(variant)
			var mastery := progression.get_player_variant_mastery(ship_id) if progression != null and progression.has_method("get_player_variant_mastery") else 0
			return _render_template(_focus_body_template, {
				"ship_name": _selected_ship_name(),
				"ship_mastery": mastery,
				"ship_description": _description(variant),
			})
		MODE_SKILL_TERMINAL:
			return _render_template(_focus_body_template, {
				"tree_names": _equipped_tree_names_text(),
				"tree_count": _equipped_tree_ids.size(),
				"slot_count": progression.get_skill_tree_slot_count() if progression != null else 0,
				"tree_mastery": _equipped_skill_tree_mastery_total(),
			})
		MODE_WORKSHOP:
			var totals := _permanent_upgrade_totals()
			return _render_template(_focus_body_template, {
				"level_total": totals[0],
				"max_total": totals[1],
			})
		MODE_MISSION_BOARD:
			var counts := _meta_goal_counts()
			return _render_template(_focus_body_template, {
				"stage_done": counts[0],
				"stage_total": counts[1],
				"challenge_done": counts[2],
				"challenge_total": counts[3],
			})
	return ""


func _selected_ship_name() -> String:
	if progression == null or not progression.has_method("get_selected_player_variant"):
		return ""
	var variant: Resource = progression.get_selected_player_variant()
	return _display_name(variant)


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
	var state := _next_goal_state()
	if state.is_empty():
		next_goal_label.visible = false
		return ""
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
	if progression == null or item == null:
		return int(_resource_property(item, &"price", 0))
	var id := _resource_id(item)
	match mode:
		MODE_HANGAR:
			return progression.get_player_variant_purchase_cost(id)
		MODE_SKILL_TERMINAL:
			return progression.get_skill_tree_purchase_cost(id)
		MODE_WORKSHOP:
			return progression.get_permanent_upgrade_purchase_cost(id)
	return 0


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
	_refresh.call_deferred()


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
	if focus_title_label != null and title != "":
		focus_title_label.text = title
	var list_title := get_node_or_null("Panel/Margin/VBox/Body/ListPanel/Margin/VBox/Title") as Label
	if list_title != null:
		list_title.text = _ui(&"list_title", list_title.text)
	if close_button != null:
		close_button.text = _ui(&"close_button_text", close_button.text)
	if facility_button != null:
		facility_button.text = _ui(&"facility_button_text", facility_button.text)
	if secondary_button != null:
		secondary_button.text = _ui(&"secondary_button_text", secondary_button.text)


func _mode_title() -> String:
	match mode:
		MODE_HANGAR:
			return _ui(&"hangar_title")
		MODE_SKILL_TERMINAL:
			return _ui(&"skill_terminal_title")
		MODE_WORKSHOP:
			return _ui(&"workshop_title")
		MODE_MISSION_BOARD:
			return _ui(&"mission_board_title")
	return ""


func _mode_focus_template() -> String:
	match mode:
		MODE_HANGAR:
			return _ui(&"hangar_focus_body_template", focus_body_label.text if focus_body_label != null else "")
		MODE_SKILL_TERMINAL:
			return _ui(&"skill_terminal_focus_body_template", focus_body_label.text if focus_body_label != null else "")
		MODE_WORKSHOP:
			return _ui(&"workshop_focus_body_template", focus_body_label.text if focus_body_label != null else "")
		MODE_MISSION_BOARD:
			return _ui(&"mission_board_focus_body_template", focus_body_label.text if focus_body_label != null else "")
	return focus_body_label.text if focus_body_label != null else ""
