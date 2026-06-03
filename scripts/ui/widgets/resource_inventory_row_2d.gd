class_name ResourceInventoryRow2D
extends PanelContainer

@export var name_label_path: NodePath = ^"Margin/HBox/NameLabel"
@export var amount_label_path: NodePath = ^"Margin/HBox/AmountLabel"
@export var detail_label_path: NodePath = ^"Margin/HBox/DetailLabel"
@export var empty_color := Color(0.46, 0.55, 0.62, 1.0)
@export var owned_color := Color(0.84, 0.92, 0.92, 1.0)

@onready var name_label: Label = get_node_or_null(name_label_path) as Label
@onready var amount_label: Label = get_node_or_null(amount_label_path) as Label
@onready var detail_label: Label = get_node_or_null(detail_label_path) as Label


func set_resource(resource: Resource, amount: int) -> void:
	var color := owned_color if amount > 0 else empty_color
	if name_label != null:
		name_label.text = _display_name(resource)
		name_label.add_theme_color_override("font_color", _resource_color(resource, color))
	if amount_label != null:
		amount_label.text = "x%d" % amount
		amount_label.add_theme_color_override("font_color", color)
	if detail_label != null:
		detail_label.text = _detail(resource)
		detail_label.add_theme_color_override("font_color", empty_color)


func _display_name(resource: Resource) -> String:
	if resource == null:
		return ""
	var value = resource.get(&"display_name")
	return String(value) if value != null else String(_resource_id(resource))


func _detail(resource: Resource) -> String:
	if resource == null:
		return ""
	var kind := String(resource.get(&"kind") if resource.get(&"kind") != null else "")
	var rarity := String(resource.get(&"rarity") if resource.get(&"rarity") != null else "")
	var description := String(resource.get(&"description") if resource.get(&"description") != null else "")
	var header := "%s / %s" % [kind, rarity] if kind != "" or rarity != "" else ""
	return "%s  %s" % [header, description] if header != "" and description != "" else header if header != "" else description


func _resource_color(resource: Resource, fallback: Color) -> Color:
	if resource == null:
		return fallback
	var value = resource.get(&"tint")
	return value if value is Color else fallback


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
