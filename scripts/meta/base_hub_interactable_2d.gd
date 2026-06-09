class_name BaseHubInteractable2D
extends Area2D

signal focus_entered(interactable: BaseHubInteractable2D)
signal focus_exited(interactable: BaseHubInteractable2D)

@export var station: Resource
@export var icon_path: NodePath = ^"Icon"
@export var label_path: NodePath = ^"Label"

@onready var icon: Sprite2D = get_node_or_null(icon_path) as Sprite2D
@onready var label: Label = get_node_or_null(label_path) as Label

var _base_icon_scale := Vector2.ONE
var _base_label_scale := Vector2.ONE
var _facility_level := 0


func _ready() -> void:
	add_to_group("base_hub_interactable")
	if icon != null:
		_base_icon_scale = icon.scale
	if label != null:
		_base_label_scale = label.scale
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_refresh_visuals()


func display_name() -> String:
	return String(_resource_property(station, &"display_name", name))


func description() -> String:
	return String(_resource_property(station, &"description", ""))


func prompt() -> String:
	var value := String(_resource_property(station, &"prompt", ""))
	return value if value != "" else display_name()


func input_label() -> String:
	return String(_resource_property(station, &"input_label", ""))


func action() -> String:
	return String(_resource_property(station, &"action", "preparation"))


func target_scene_path() -> String:
	return String(_resource_property(station, &"target_scene_path", ""))


func focus_camera_position() -> Vector2:
	return global_position + _resource_vector2(&"camera_offset", Vector2.ZERO)


func focus_camera_zoom(default_zoom: Vector2) -> Vector2:
	var zoom := _resource_vector2(&"camera_zoom", Vector2.ZERO)
	return default_zoom if zoom == Vector2.ZERO else zoom


func terminal_camera_zoom(default_zoom: Vector2) -> Vector2:
	var zoom := _resource_vector2(&"terminal_camera_zoom", Vector2.ZERO)
	return focus_camera_zoom(default_zoom) if zoom == Vector2.ZERO else zoom


func uses_hover_camera_zoom() -> bool:
	return bool(_resource_property(station, &"hover_camera_zoom_enabled", false))


func panel_screen_offset() -> Vector2:
	return _resource_vector2(&"panel_screen_offset", Vector2.ZERO)


func panel_size() -> Vector2:
	return _resource_vector2(&"panel_size", Vector2(900.0, 520.0))


func set_focus_active(active: bool) -> void:
	if icon != null:
		icon.scale = _base_icon_scale * (1.16 if active else 1.0)
	if label != null:
		label.scale = _base_label_scale * (1.06 if active else 1.0)


func set_facility_level(level: int) -> void:
	_facility_level = maxi(0, level)
	_refresh_visuals()


func _refresh_visuals() -> void:
	var accent := _station_accent_for_level()
	if label != null:
		label.text = display_name()
		label.add_theme_color_override("font_color", accent)
	if icon != null:
		var texture := _station_icon_for_level()
		if texture != null:
			icon.texture = texture
		icon.modulate = accent if bool(_resource_property(station, &"tint_icon", true)) else Color.WHITE


func _station_icon_for_level() -> Texture2D:
	if station != null and station.has_method("icon_for_level"):
		return station.call("icon_for_level", _facility_level) as Texture2D
	return _resource_property(station, &"icon_texture", null) as Texture2D


func _station_accent_for_level() -> Color:
	if station != null and station.has_method("accent_for_level"):
		var accent = station.call("accent_for_level", _facility_level)
		return accent if accent is Color else Color(1, 1, 1)
	return _resource_property(station, &"accent_color", Color(1, 1, 1))


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("base_hub_player"):
		focus_entered.emit(self)


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("base_hub_player"):
		focus_exited.emit(self)


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_vector2(property: StringName, fallback: Vector2) -> Vector2:
	var value = _resource_property(station, property, fallback)
	return value if value is Vector2 else fallback
