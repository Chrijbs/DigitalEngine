class_name HubFacilityFocusEffect2D
extends CanvasLayer

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

@export var desaturate_rect_path: NodePath = ^"DesaturateRect"
@export var focus_sprite_path: NodePath = ^"FocusSprite"
@export var foreground_sprite_path: NodePath = ^"PlayerFocusSprite"
@export var desaturate_material: ShaderMaterial
@export var foreground_desaturate_material: ShaderMaterial
@export_range(0.0, 1.0, 0.01) var desaturation_amount := 1.0
@export_range(0.0, 2.0, 0.01, "or_greater") var transition_seconds := 0.28
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")
@export var focus_sprite_z_index := 10
@export var foreground_sprite_z_index := 20

@onready var desaturate_rect: ColorRect = get_node_or_null(desaturate_rect_path) as ColorRect
@onready var focus_sprite: Sprite2D = get_node_or_null(focus_sprite_path) as Sprite2D
@onready var foreground_sprite: Sprite2D = get_node_or_null(foreground_sprite_path) as Sprite2D

var _runtime_material: ShaderMaterial
var _foreground_runtime_material: ShaderMaterial
var _source_sprite: Sprite2D
var _foreground_source_sprite: Sprite2D
var _amount := 0.0
var _tween: Tween


func _ready() -> void:
	_runtime_material = desaturate_material.duplicate() as ShaderMaterial if desaturate_material != null else null
	_foreground_runtime_material = foreground_desaturate_material.duplicate() as ShaderMaterial if foreground_desaturate_material != null else null
	if desaturate_rect != null:
		desaturate_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _runtime_material != null:
			desaturate_rect.material = _runtime_material
	if focus_sprite != null:
		focus_sprite.z_index = focus_sprite_z_index
	if foreground_sprite != null:
		foreground_sprite.z_index = foreground_sprite_z_index
		if _foreground_runtime_material != null:
			foreground_sprite.material = _foreground_runtime_material
	_set_amount(0.0)
	_show_nodes(false)


func _process(_delta: float) -> void:
	_sync_focus_sprite()


func set_focus_source(source: Sprite2D, enabled: bool, foreground_source: Sprite2D = null) -> void:
	_source_sprite = source if enabled else null
	_foreground_source_sprite = foreground_source if enabled else null
	if enabled and _source_sprite == null:
		enabled = false
	if enabled:
		_sync_focus_sprite()
	_show_effect(enabled)


func clear_now() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	_source_sprite = null
	_foreground_source_sprite = null
	_set_amount(0.0)
	_show_nodes(false)


func _show_effect(enabled: bool) -> void:
	if _runtime_material == null or desaturate_rect == null:
		return
	if enabled:
		_show_nodes(true)
	var target := clampf(desaturation_amount, 0.0, 1.0) if enabled else 0.0
	var duration: float = MenuMotion.duration(menu_motion_config, &"hub_focus_transition_seconds", transition_seconds)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	if duration <= 0.0:
		_set_amount(target)
		if not enabled:
			_show_nodes(false)
		return
	_tween = create_tween()
	_tween.tween_method(_set_amount, _amount, target, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not enabled:
		_tween.tween_callback(_show_nodes.bind(false))


func _set_amount(value: float) -> void:
	_amount = clampf(value, 0.0, 1.0)
	if _runtime_material != null:
		_runtime_material.set_shader_parameter("desaturation", _amount)
	if _foreground_runtime_material != null:
		_foreground_runtime_material.set_shader_parameter("desaturation", _amount)


func _show_nodes(should_show: bool) -> void:
	if desaturate_rect != null:
		desaturate_rect.visible = should_show
	if focus_sprite != null:
		focus_sprite.visible = should_show and _source_sprite != null and is_instance_valid(_source_sprite)
	if foreground_sprite != null:
		foreground_sprite.visible = should_show and _foreground_source_sprite != null and is_instance_valid(_foreground_source_sprite)
	set_process(should_show)


func _sync_focus_sprite() -> void:
	_sync_sprite_copy(focus_sprite, _source_sprite)
	_sync_sprite_copy(foreground_sprite, _foreground_source_sprite)


func _sync_sprite_copy(target: Sprite2D, source: Sprite2D) -> void:
	if target == null:
		return
	if source == null or not is_instance_valid(source):
		target.visible = false
		return
	target.texture = source.texture
	target.centered = source.centered
	target.offset = source.offset
	target.flip_h = source.flip_h
	target.flip_v = source.flip_v
	target.hframes = source.hframes
	target.vframes = source.vframes
	target.frame = source.frame
	target.region_enabled = source.region_enabled
	target.region_rect = source.region_rect
	target.modulate = source.modulate
	target.self_modulate = source.self_modulate
	target.transform = source.get_global_transform_with_canvas()
	target.visible = source.visible and (desaturate_rect == null or desaturate_rect.visible)
