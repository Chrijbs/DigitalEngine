@tool
extends Node2D
class_name TimeShard

@export var size := Vector2(34.0, 34.0)
@export var speed_factor := 0.92
@export var texture: Texture2D
@export var shard_visual_size := Vector2(42.0, 42.0)

var passed := false
var hit := false
var magnetized := false
var ultimate_shard := false
var locked_hint := false

signal collected()

var magnet_component: MagnetComponent
var collectible_component: CollectibleComponent

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	# Setup MagnetComponent
	magnet_component = get_node_or_null("MagnetComponent") as MagnetComponent
	if magnet_component == null:
		magnet_component = MagnetComponent.new()
		magnet_component.name = "MagnetComponent"
		magnet_component.speed_factor = speed_factor
		add_child(magnet_component)

	# Setup CollectibleComponent
	collectible_component = get_node_or_null("CollectibleComponent") as CollectibleComponent
	if collectible_component == null:
		collectible_component = CollectibleComponent.new()
		collectible_component.name = "CollectibleComponent"
		collectible_component.type = "time_shard"
		add_child(collectible_component)

	var shape_node = collectible_component.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		shape_node = CollisionShape2D.new()
		shape_node.name = "CollisionShape2D"
		collectible_component.add_child(shape_node)

	if shape_node.shape == null:
		shape_node.shape = RectangleShape2D.new()

	(shape_node.shape as RectangleShape2D).size = size
	collectible_component.collected.connect(func(): collected.emit())

func get_rect() -> Rect2:
	return Rect2(position - size * 0.5, size)

func update_entity(delta: float, scroll_speed: float, player_pos: Vector2, can_absorb: bool, magnet_range: float, backlash_active: bool = false) -> void:
	if Engine.is_editor_hint():
		return

	modulate = Color(0.35, 0.35, 0.35, 1.0) if backlash_active else Color.WHITE

	if magnet_component != null:
		magnet_component.update_magnet(delta, scroll_speed, player_pos, can_absorb, magnet_range, ultimate_shard, hit)

	if collectible_component != null:
		collectible_component.collect_overlapping_hurtboxes()

	queue_redraw()

func _draw() -> void:
	var can_absorb := false
	if not Engine.is_editor_hint():
		var main = get_tree().current_scene
		if main != null and "active_mode" in main:
			can_absorb = main.active_mode == TimeController.SpeedMode.SLOW

	var alpha := 1.0 if can_absorb else 0.4
	if texture != null:
		_draw_texture_centered(texture, Vector2.ZERO, shard_visual_size, 0.0, Color(1.0, 1.0, 1.0, alpha))
	else:
		var shard_color := Color(0.25, 0.95, 1.0, alpha)
		var center_color := Color(0.9, 1.0, 1.0, alpha)
		draw_polygon(PackedVector2Array([Vector2(0.0, -17.0), Vector2(17.0, 0.0), Vector2(0.0, 17.0), Vector2(-17.0, 0.0)]), PackedColorArray([shard_color, shard_color, shard_color, shard_color]))
		draw_circle(Vector2.ZERO, 6.0, center_color)

func _draw_texture_centered(tex: Texture2D, center: Vector2, target_size: Vector2, rot: float, mod: Color) -> void:
	draw_set_transform(center, rot, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-target_size * 0.5, target_size), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
