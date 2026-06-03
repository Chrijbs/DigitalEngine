class_name ResourceChip2D
extends PanelContainer

@export var icon_path: NodePath = ^"Margin/HBox/Icon"
@export var name_label_path: NodePath = ^"Margin/HBox/NameLabel"
@export var amount_label_path: NodePath = ^"Margin/HBox/AmountLabel"
@export var enough_color := Color(0.84, 0.92, 0.92, 1.0)
@export var missing_color := Color(1.0, 0.43, 0.22, 1.0)
@export var muted_color := Color(0.46, 0.55, 0.62, 1.0)
@export var amount_format := "x%d"
@export var cost_format := "%d/%d"

@onready var icon_rect: TextureRect = get_node_or_null(icon_path) as TextureRect
@onready var name_label: Label = get_node_or_null(name_label_path) as Label
@onready var amount_label: Label = get_node_or_null(amount_label_path) as Label

var _label := ""
var _amount_text := ""
var _texture: Texture2D
var _tint := Color(0.84, 0.92, 0.92, 1.0)
var _available := true


func _ready() -> void:
	_apply()


func set_resource_amount(resource: Resource, amount: int) -> void:
	var tint := _resource_color(resource, enough_color)
	var label := _resource_display_name(resource)
	set_plain(label, amount_format % amount, tint, _resource_icon(resource), true)


func set_cost_state(state: Dictionary) -> void:
	var required := int(state.get("required", 0))
	var owned := int(state.get("owned", 0))
	var satisfied := bool(state.get("satisfied", owned >= required))
	var label := String(state.get("display_name", state.get("id", "")))
	var color := enough_color if satisfied else missing_color
	set_plain(label, cost_format % [owned, required], color, null, satisfied)


func set_plain(label: String, amount_text: String, tint := Color(0.84, 0.92, 0.92, 1.0), texture: Texture2D = null, available := true) -> void:
	_label = label
	_amount_text = amount_text
	_texture = texture
	_tint = tint if available else muted_color
	_available = available
	_apply()


func _apply() -> void:
	if name_label != null:
		name_label.text = _label
		name_label.add_theme_color_override("font_color", _tint)
	if amount_label != null:
		amount_label.text = _amount_text
		amount_label.add_theme_color_override("font_color", _tint)
	if icon_rect != null:
		icon_rect.texture = _texture
		icon_rect.visible = _texture != null
		icon_rect.modulate = _tint if _texture != null else Color.WHITE
	modulate.a = 1.0 if _available else 0.82


func _resource_display_name(resource: Resource) -> String:
	if resource == null:
		return ""
	var value = resource.get(&"display_name")
	return String(value) if value != null else String(_resource_id(resource))


func _resource_icon(resource: Resource) -> Texture2D:
	if resource == null:
		return null
	var value = resource.get(&"icon")
	return value as Texture2D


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
