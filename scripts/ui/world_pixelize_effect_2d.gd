class_name WorldPixelizeEffect2D
extends Control

@export var pixelize_material: ShaderMaterial

@onready var pixelize_rect: ColorRect = $PixelizeLayer

var visual_config: Resource
var game_config: Resource


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if pixelize_rect != null:
		pixelize_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if pixelize_material != null:
			pixelize_rect.material = pixelize_material
	_apply_visual_config()
	_apply_effect_layout()


func configure(p_visual_config: Resource, p_game_config: Resource = null) -> void:
	visual_config = p_visual_config
	game_config = p_game_config
	_apply_visual_config()
	_apply_effect_layout()


func _process(_delta: float) -> void:
	_apply_effect_layout()


func _apply_visual_config() -> void:
	if pixelize_rect != null:
		pixelize_rect.visible = _visual_bool(&"pixelize_enabled", true)
	if pixelize_material != null:
		_set_shader_float(&"enabled_amount", _visual_float(&"pixelize_amount", 0.92))
		_set_shader_vector2(&"virtual_resolution", _visual_vector2(&"pixel_virtual_resolution", Vector2(480.0, 270.0)))
		_set_shader_float(&"pixel_grid_strength", _visual_float(&"pixel_grid_strength", 0.08))
		_set_shader_float(&"posterize_strength", _visual_float(&"pixel_posterize_strength", 0.42))
		_set_shader_float(&"color_steps", _visual_float(&"pixel_color_steps", 24.0))
		_set_shader_float(&"dither_strength", _visual_float(&"pixel_dither_strength", 0.16))
		_set_shader_float(&"contrast", _visual_float(&"pixel_contrast", 1.08))
		_set_shader_float(&"saturation", _visual_float(&"pixel_saturation", 1.08))
		_set_shader_color(&"shadow_tint", _visual_color(&"pixel_shadow_tint", Color(0.08, 0.10, 0.16, 1.0)))
		_set_shader_float(&"edge_strength", _visual_float(&"pixel_edge_strength", 0.22))
		_set_shader_float(&"edge_threshold", _visual_float(&"pixel_edge_threshold", 0.12))
		_set_shader_float(&"edge_sample_px", _visual_float(&"pixel_edge_sample_px", 1.0))
		_set_shader_float(&"transparent_luma_cutoff", _visual_float(&"world_pixel_transparent_luma_cutoff", 0.012))
		_set_shader_float(&"transparent_luma_softness", _visual_float(&"world_pixel_transparent_luma_softness", 0.01))


func _apply_effect_layout() -> void:
	if pixelize_rect == null:
		return
	var effect_rect := _effect_rect()
	pixelize_rect.set_anchors_preset(Control.PRESET_TOP_LEFT)
	pixelize_rect.position = effect_rect.position
	pixelize_rect.size = effect_rect.size


func _effect_rect() -> Rect2:
	var viewport_size := get_viewport().get_visible_rect().size
	if game_config != null and game_config.has_method("get_play_rect"):
		return game_config.get_play_rect(viewport_size)
	return Rect2(Vector2.ZERO, viewport_size)


func _set_shader_float(parameter: StringName, value: float) -> void:
	if pixelize_material != null:
		pixelize_material.set_shader_parameter(parameter, value)


func _set_shader_vector2(parameter: StringName, value: Vector2) -> void:
	if pixelize_material != null:
		pixelize_material.set_shader_parameter(parameter, value)


func _set_shader_color(parameter: StringName, value: Color) -> void:
	if pixelize_material != null:
		pixelize_material.set_shader_parameter(parameter, value)


func _visual_bool(property: StringName, fallback: bool) -> bool:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return bool(value)
	return fallback


func _visual_float(property: StringName, fallback: float) -> float:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return float(value)
	return fallback


func _visual_vector2(property: StringName, fallback: Vector2) -> Vector2:
	if visual_config != null:
		var value = visual_config.get(property)
		if value is Vector2:
			return value
	return fallback


func _visual_color(property: StringName, fallback: Color) -> Color:
	if visual_config != null:
		var value = visual_config.get(property)
		if value is Color:
			return value
	return fallback
