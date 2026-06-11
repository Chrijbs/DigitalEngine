class_name LootRevealRow2D
extends PanelContainer

@export var icon_path: NodePath = ^"Margin/HBox/Icon"
@export var name_label_path: NodePath = ^"Margin/HBox/TextStack/NameLabel"
@export var detail_label_path: NodePath = ^"Margin/HBox/TextStack/DetailLabel"
@export var amount_label_path: NodePath = ^"Margin/HBox/AmountLabel"
@export var fallback_color := Color(0.84, 0.92, 0.92, 1.0)
@export var muted_color := Color(0.52, 0.58, 0.7, 1.0)
@export var route_unlock_color := Color(0.0, 0.95, 0.58, 1.0)
@export var route_unlock_detail := "Route unlocked"

@onready var icon_rect: TextureRect = get_node_or_null(icon_path) as TextureRect
@onready var name_label: Label = get_node_or_null(name_label_path) as Label
@onready var detail_label: Label = get_node_or_null(detail_label_path) as Label
@onready var amount_label: Label = get_node_or_null(amount_label_path) as Label


func set_reward(item: Dictionary, catalog: ContentCatalog2D) -> void:
	_resolve_nodes()
	if _is_route_unlock(item):
		_set_route_unlock(item)
		return
	var material_data := _material_resource(item, catalog)
	var tint := _resource_color(material_data, fallback_color)
	if icon_rect != null:
		icon_rect.texture = _reward_icon(material_data)
		icon_rect.visible = icon_rect.texture != null
		icon_rect.modulate = tint
	if name_label != null:
		name_label.text = _display_name(item, material_data)
		name_label.add_theme_color_override("font_color", tint)
	if detail_label != null:
		detail_label.text = _detail(material_data)
		detail_label.add_theme_color_override("font_color", muted_color)
	if amount_label != null:
		amount_label.text = "x%d" % maxi(0, int(item.get("amount", 0)))
		amount_label.add_theme_color_override("font_color", tint)


func _set_route_unlock(item: Dictionary) -> void:
	if icon_rect != null:
		icon_rect.texture = null
		icon_rect.hide()
	if name_label != null:
		name_label.text = String(item.get("display_name", item.get("id", "")))
		name_label.add_theme_color_override("font_color", route_unlock_color)
	if detail_label != null:
		detail_label.text = route_unlock_detail
		detail_label.add_theme_color_override("font_color", muted_color)
	if amount_label != null:
		amount_label.text = ""


func _is_route_unlock(item: Dictionary) -> bool:
	return String(item.get("kind", "")) == "route_unlock"


func _material_resource(item: Dictionary, catalog: ContentCatalog2D) -> Resource:
	if catalog == null or not catalog.has_method("find_material"):
		return null
	var id := _item_id(item)
	return catalog.find_material(id) if id != &"" else null


func _display_name(item: Dictionary, material_data: Resource) -> String:
	var value = _resource_property(material_data, &"display_name", null)
	if value != null:
		return String(value)
	return String(item.get("display_name", item.get("id", "")))


func _detail(material_data: Resource) -> String:
	var rarity := String(_resource_property(material_data, &"rarity", ""))
	var kind := String(_resource_property(material_data, &"kind", ""))
	var pack := _resource_property(material_data, &"loot_pack", null) as Resource
	var pack_name := String(_resource_property(pack, &"display_name", ""))
	var parts: Array[String] = []
	if pack_name != "":
		parts.append(pack_name)
	if rarity != "":
		parts.append(rarity)
	if kind != "":
		parts.append(kind)
	return " / ".join(parts)


func _reward_icon(material_data: Resource) -> Texture2D:
	var icon := _resource_property(material_data, &"icon", null) as Texture2D
	if icon != null:
		return icon
	var pack := _resource_property(material_data, &"loot_pack", null) as Resource
	return _resource_property(pack, &"icon", null) as Texture2D


func _resource_color(resource: Resource, fallback: Color) -> Color:
	var value = _resource_property(resource, &"tint", null)
	return value if value is Color else fallback


func _item_id(item: Dictionary) -> StringName:
	var value = item.get("id", &"")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resolve_nodes() -> void:
	if icon_rect == null:
		icon_rect = get_node_or_null(icon_path) as TextureRect
	if name_label == null:
		name_label = get_node_or_null(name_label_path) as Label
	if detail_label == null:
		detail_label = get_node_or_null(detail_label_path) as Label
	if amount_label == null:
		amount_label = get_node_or_null(amount_label_path) as Label
