class_name PreparationScreen2D
extends Control

@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export var ui_text: Resource = preload("res://data/ui/preparation_ui_text_default.tres")
@export var ship_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_ship_button_2d.tscn")
@export var skill_tree_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_skill_tree_button_2d.tscn")
@export var shop_row_button_scene: PackedScene = preload("res://scenes/ui/widgets/preparation_shop_row_button_2d.tscn")
@export_file("*.tscn") var main_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"

@onready var progression: Node = $ProgressionRepository
@onready var coin_label: Label = $SafeArea/Panel/Root/VBox/Header/CoinLabel
@onready var selected_ship_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/SelectedShipLabel
@onready var selected_trees_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/SelectedTreesLabel
@onready var meta_hub_label: Label = $SafeArea/Panel/Root/VBox/Body/ActionPanel/Margin/VBox/MetaHubLabel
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
	progression.configure(catalog)
	_equipped_tree_ids = progression.get_equipped_skill_tree_ids()
	back_button.pressed.connect(func(): get_tree().change_scene_to_file(title_scene_path))
	start_button.pressed.connect(_start_run)
	shop_button.pressed.connect(_open_shop)
	shop_close_button.pressed.connect(func(): shop_overlay.hide())
	shop_ship_tab.pressed.connect(func(): _set_shop_tab("ships"))
	shop_tree_tab.pressed.connect(func(): _set_shop_tab("trees"))
	shop_permanent_tab.pressed.connect(func(): _set_shop_tab("permanent"))
	shop_slot_button.pressed.connect(_buy_slot)
	_build_ship_buttons()
	_build_tree_buttons()
	shop_overlay.hide()
	_refresh()
	start_button.grab_focus()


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
			String(variant.description),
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


func _set_shop_tab(tab: String) -> void:
	_shop_tab = tab
	_refresh_shop()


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
			return _ui(&"shop_item_format") % [String(item.display_name), String(item.description), _ui(&"price_format") % _price(item)]
		"trees":
			if progression.is_skill_tree_unlocked(id):
				return _ui(&"owned_item_format") % [String(item.display_name), _ui(&"unlocked_text")]
			return _ui(&"shop_item_format") % [String(item.display_name), String(item.description), _ui(&"price_format") % _price(item)]
		_:
			var level: int = progression.get_permanent_upgrade_level(id)
			var max_level := int(item.max_level)
			if level >= max_level:
				return _ui(&"permanent_max_format") % [String(item.display_name), level, max_level, _ui(&"max_level_text")]
			return _ui(&"permanent_item_format") % [String(item.display_name), level, max_level, String(item.description), _ui(&"price_format") % _permanent_cost(item, level)]


func _shop_item_disabled(item: Resource) -> bool:
	var id: StringName = _id(item)
	match _shop_tab:
		"ships":
			return progression.is_player_variant_owned(id) or progression.currency < _price(item)
		"trees":
			return progression.is_skill_tree_unlocked(id) or progression.currency < _price(item)
		_:
			var level: int = progression.get_permanent_upgrade_level(id)
			return level >= int(item.max_level) or progression.currency < _permanent_cost(item, level)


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
	progression.set_equipped_skill_trees(_equipped_tree_ids)
	_equipped_tree_ids = progression.get_equipped_skill_tree_ids()
	_refresh()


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
	_request_refresh()


func _buy_slot() -> void:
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
	if not facility_lines.is_empty() and facility_summary_format != "":
		facility_text = facility_summary_format % ", ".join(facility_lines)
	var lines: Array[String] = []
	for line in [pilot_text, mastery_text, facility_text]:
		if line != "":
			lines.append(line)
	return "\n".join(lines)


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


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)
