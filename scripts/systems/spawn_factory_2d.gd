class_name SpawnFactory2D
extends RefCounted

var catalog: Resource
var config: Resource
var spawn_config: Resource
var time_config: Resource


func configure(p_catalog: Resource, p_config: Resource = null) -> void:
	catalog = p_catalog
	config = p_config
	spawn_config = _resource_property(config, &"spawn_tuning_config", config) as Resource
	time_config = _resource_property(config, &"time_mode_config", config) as Resource


func create_actor(entity_id: StringName, spawn_position: Vector2):
	if catalog == null:
		return null
	var data: Resource = catalog.find_entity(entity_id)
	if data == null:
		push_error("SpawnFactory2D: missing entity '%s'." % String(entity_id))
		return null
	var actor = null
	if data.scene != null:
		actor = data.scene.instantiate()
	if actor == null:
		actor = Area2D.new()
		actor.name = "Actor_%s" % String(entity_id)
		_add_default_nodes(actor)
	if "visual_config" in actor and config != null:
		actor.visual_config = config.feedback_visual_config
	actor.configure(data)
	if "offscreen_padding" in actor and config != null and config.rewind_config != null:
		var rewind_config: Resource = config.rewind_config
		var base_scroll_speed := float(_resource_property(spawn_config, &"base_scroll_speed", 360.0))
		var fast_world_scale := float(_resource_property(time_config, &"fast_world_scale", 3.0))
		var padding_x: float = maxf(rewind_config.minimum_offscreen_padding, base_scroll_speed * fast_world_scale * rewind_config.offscreen_padding_seconds)
		actor.offscreen_padding = Vector2(padding_x, actor.offscreen_padding.y)
	actor.position = spawn_position
	return actor


func _add_default_nodes(actor: Node) -> void:
	var visual_root := Node2D.new()
	visual_root.name = "VisualRoot"
	actor.add_child(visual_root)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	visual_root.add_child(sprite)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	actor.add_child(shape)


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
