class_name HubFacilityFocusEffect2D
extends CanvasLayer

@export var desaturate_rect_path: NodePath = ^"DesaturateRect"
@export var focus_sprite_path: NodePath = ^"FocusSprite"
@export var desaturate_material: ShaderMaterial
@export_range(0.0, 1.0, 0.01) var desaturation_amount := 1.0
@export_range(0.0, 2.0, 0.01, "or_greater") var transition_seconds := 0.28

@onready var desaturate_rect: ColorRect = get_node_or_null(desaturate_rect_path) as ColorRect
@onready var focus_sprite: Sprite2D = get_node_or_null(focus_sprite_path) as Sprite2D

var _runtime_material: ShaderMaterial
var _source_sprite: Sprite2D
var _amount := 0.0
var _tween: Tween


func _ready() -> void:
	_runtime_material = desaturate_material.duplicate() as ShaderMaterial if desaturate_material != null else null
	if desaturate_rect != null:
		desaturate_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _runtime_material != null:
			desaturate_rect.material = _runtime_material
	_set_amount(0.0)
	_show_nodes(false)


func _process(_delta: float) -> void:
	_sync_focus_sprite()


func set_focus_source(source: Sprite2D, enabled: bool) -> void:
	_source_sprite = source if enabled else null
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
	_set_amount(0.0)
	_show_nodes(false)


func _show_effect(enabled: bool) -> void:
	if _runtime_material == null or desaturate_rect == null:
		return
	if enabled:
		_show_nodes(true)
	var target := clampf(desaturation_amount, 0.0, 1.0) if enabled else 0.0
	var duration := maxf(0.0, transition_seconds)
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


func _show_nodes(visible: bool) -> void:
	if desaturate_rect != null:
		desaturate_rect.visible = visible
	if focus_sprite != null:
		focus_sprite.visible = visible and _source_sprite != null and is_instance_valid(_source_sprite)
	set_process(visible)


func _sync_focus_sprite() -> void:
	if focus_sprite == null:
		return
	if _source_sprite == null or not is_instance_valid(_source_sprite):
		focus_sprite.visible = false
		return
	focus_sprite.texture = _source_sprite.texture
	focus_sprite.centered = _source_sprite.centered
	focus_sprite.offset = _source_sprite.offset
	focus_sprite.flip_h = _source_sprite.flip_h
	focus_sprite.flip_v = _source_sprite.flip_v
	focus_sprite.hframes = _source_sprite.hframes
	focus_sprite.vframes = _source_sprite.vframes
	focus_sprite.frame = _source_sprite.frame
	focus_sprite.region_enabled = _source_sprite.region_enabled
	focus_sprite.region_rect = _source_sprite.region_rect
	focus_sprite.modulate = _source_sprite.modulate
	focus_sprite.self_modulate = _source_sprite.self_modulate
	focus_sprite.transform = _source_sprite.get_global_transform_with_canvas()
	focus_sprite.visible = desaturate_rect == null or desaturate_rect.visible
