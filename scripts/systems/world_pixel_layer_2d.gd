class_name WorldPixelLayer2D
extends SubViewportContainer

@export var subviewport_path: NodePath = ^"SubViewport"
@export var pixelize_effect_path: NodePath = ^"SubViewport/WorldPixelizeEffect"

@onready var subviewport: SubViewport = get_node_or_null(subviewport_path) as SubViewport
@onready var pixelize_effect: Node = get_node_or_null(pixelize_effect_path)

var visual_config: Resource
var game_config: Resource


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = false
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	_sync_viewport_size()
	var root_viewport := get_viewport()
	if root_viewport != null and not root_viewport.size_changed.is_connected(_sync_viewport_size):
		root_viewport.size_changed.connect(_sync_viewport_size)
	_configure_pixelize_effect()


func configure(p_visual_config: Resource, p_game_config: Resource = null) -> void:
	visual_config = p_visual_config
	game_config = p_game_config
	_configure_pixelize_effect()


func _process(_delta: float) -> void:
	_sync_viewport_size()


func _sync_viewport_size() -> void:
	if subviewport == null:
		return
	var rect_size := get_viewport().get_visible_rect().size
	position = Vector2.ZERO
	size = rect_size
	var next_size := Vector2i(maxi(1, int(round(rect_size.x))), maxi(1, int(round(rect_size.y))))
	if subviewport.size != next_size:
		subviewport.size = next_size


func _configure_pixelize_effect() -> void:
	if pixelize_effect != null and pixelize_effect.has_method("configure"):
		pixelize_effect.configure(visual_config, game_config)
