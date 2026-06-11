class_name LootRevealScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

signal closed

@export var row_scene: PackedScene = preload("res://scenes/ui/widgets/loot_reveal_row_2d.tscn")
@export var list_path: NodePath = ^"Dim/Panel/Margin/VBox/List"
@export var title_path: NodePath = ^"Dim/Panel/Margin/VBox/Header/Title"
@export var status_path: NodePath = ^"Dim/Panel/Margin/VBox/Header/Status"
@export var coin_label_path: NodePath = ^"Dim/Panel/Margin/VBox/CoinPanel/Margin/HBox/CoinValue"
@export var hint_path: NodePath = ^"Dim/Panel/Margin/VBox/Hint"
@export var advance_button_path: NodePath = ^"Dim/Panel/Margin/VBox/AdvanceButton"
@export var empty_text := ""
@export var next_hint_text := ""
@export var close_hint_text := ""
@export var advance_button_text := ""
@export var close_button_text := ""
@export var status_format := ""
@export var coin_format := ""
@export var coin_count_seconds := 3.0
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")

@onready var list: VBoxContainer = get_node_or_null(list_path) as VBoxContainer
@onready var title_label: Label = get_node_or_null(title_path) as Label
@onready var status_label: Label = get_node_or_null(status_path) as Label
@onready var coin_label: Label = get_node_or_null(coin_label_path) as Label
@onready var hint_label: Label = get_node_or_null(hint_path) as Label
@onready var advance_button: Button = get_node_or_null(advance_button_path) as Button

var _catalog: ContentCatalog2D
var _items: Array[Dictionary] = []
var _next_index := 0
var _coin_tween: Tween


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	if advance_button != null and not advance_button.pressed.is_connected(advance):
		advance_button.pressed.connect(advance)


func open_rewards(items: Array, catalog: ContentCatalog2D) -> void:
	open_return_loot({
		"route_loot": items,
		"settlement_coins": 0,
	}, catalog)


func open_return_loot(payload: Dictionary, catalog: ContentCatalog2D) -> void:
	_resolve_nodes()
	_catalog = catalog
	var items: Array = payload.get("route_loot", []) if payload.get("route_loot", []) is Array else []
	_items = _sorted_items(_combined_reveal_items(items, payload), catalog)
	_next_index = 0
	_clear_list()
	visible = true
	_start_coin_count(maxi(0, int(payload.get("settlement_coins", 0))))
	if _items.is_empty():
		if hint_label != null:
			hint_label.text = empty_text
	else:
		_refresh_labels()


func advance() -> void:
	_resolve_nodes()
	if not visible:
		return
	if _items.is_empty():
		close()
		return
	if _next_index >= _items.size():
		close()
		return
	_add_reward_row(_items[_next_index])
	_next_index += 1
	_refresh_labels()


func close() -> void:
	_resolve_nodes()
	if _coin_tween != null:
		_coin_tween.kill()
		_coin_tween = null
	visible = false
	_clear_list()
	_items.clear()
	_next_index = 0
	closed.emit()


func _add_reward_row(item: Dictionary) -> void:
	if row_scene == null or list == null:
		return
	var row := row_scene.instantiate()
	list.add_child(row)
	if row.has_method("set_reward"):
		row.set_reward(item, _catalog)
	MenuMotion.loot_row_enter(self, row, menu_motion_config, _next_index)


func _refresh_labels() -> void:
	_resolve_nodes()
	if status_label != null:
		status_label.text = status_format % [_next_index, _items.size()]
	if hint_label != null:
		hint_label.text = close_hint_text if _next_index >= _items.size() else next_hint_text
	if advance_button != null:
		advance_button.text = close_button_text if _next_index >= _items.size() else advance_button_text


func _clear_list() -> void:
	_resolve_nodes()
	if list == null:
		return
	for child in list.get_children():
		child.queue_free()


func _start_coin_count(target: int) -> void:
	if _coin_tween != null:
		_coin_tween.kill()
		_coin_tween = null
	if coin_label != null:
		coin_label.scale = Vector2.ONE
	_set_coin_count(0)
	var duration: float = MenuMotion.duration(menu_motion_config, &"loot_coin_count_seconds", coin_count_seconds)
	if target <= 0 or duration <= 0.0:
		_set_coin_count(target)
		return
	_coin_tween = create_tween()
	_coin_tween.set_parallel(true)
	_coin_tween.tween_method(_set_coin_count, 0, target, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if coin_label != null:
		_coin_tween.tween_property(coin_label, "scale", Vector2(1.12, 1.12), duration * 0.82).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_coin_tween.tween_property(coin_label, "scale", Vector2.ONE, duration * 0.18).set_delay(duration * 0.82).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _set_coin_count(value: int) -> void:
	if coin_label != null:
		coin_label.text = coin_format % maxi(0, value) if coin_format != "" else str(maxi(0, value))


func _sorted_items(items: Array, catalog: ContentCatalog2D) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in items:
		if item is Dictionary:
			result.append(item.duplicate(true))
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var reveal_a := _item_reveal_rank(a)
		var reveal_b := _item_reveal_rank(b)
		if reveal_a != reveal_b:
			return reveal_a < reveal_b
		var rank_a := _item_rarity_rank(a, catalog)
		var rank_b := _item_rarity_rank(b, catalog)
		if rank_a == rank_b:
			return _item_sort_order(a, catalog) < _item_sort_order(b, catalog)
		return rank_a < rank_b
	)
	return result


func _combined_reveal_items(route_items: Array, payload: Dictionary) -> Array:
	var result := route_items.duplicate(true)
	var route_unlocks: Array = payload.get("route_maps_unlocked", []) if payload.get("route_maps_unlocked", []) is Array else []
	for route_map in route_unlocks:
		if not (route_map is Dictionary):
			continue
		var item: Dictionary = route_map.duplicate(true)
		item["kind"] = "route_unlock"
		item["amount"] = 1
		result.append(item)
	return result


func _item_reveal_rank(item: Dictionary) -> int:
	return -10 if String(item.get("kind", "")) == "route_unlock" else 0


func _item_rarity_rank(item: Dictionary, catalog: ContentCatalog2D) -> int:
	var material_data := _material_resource(item, catalog)
	var pack := _resource_property(material_data, &"loot_pack", null) as Resource
	if pack != null:
		return int(_resource_property(pack, &"rarity_rank", 0))
	match String(_resource_property(material_data, &"rarity", item.get("rarity", "common"))):
		"uncommon":
			return 1
		"rare":
			return 2
		"epic":
			return 3
		_:
			return 0


func _item_sort_order(item: Dictionary, catalog: ContentCatalog2D) -> int:
	var material_data := _material_resource(item, catalog)
	return int(_resource_property(material_data, &"sort_order", item.get("sort_order", 0)))


func _material_resource(item: Dictionary, catalog: ContentCatalog2D) -> Resource:
	if catalog == null or not catalog.has_method("find_material"):
		return null
	var value = item.get("id", &"")
	var id: StringName = &""
	if value is StringName:
		id = value
	elif value is String:
		id = StringName(value)
	return catalog.find_material(id) if id != &"" else null


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resolve_nodes() -> void:
	if list == null:
		list = get_node_or_null(list_path) as VBoxContainer
	if title_label == null:
		title_label = get_node_or_null(title_path) as Label
	if status_label == null:
		status_label = get_node_or_null(status_path) as Label
	if coin_label == null:
		coin_label = get_node_or_null(coin_label_path) as Label
	if hint_label == null:
		hint_label = get_node_or_null(hint_path) as Label
	if advance_button == null:
		advance_button = get_node_or_null(advance_button_path) as Button
	if advance_button != null and not advance_button.pressed.is_connected(advance):
		advance_button.pressed.connect(advance)
