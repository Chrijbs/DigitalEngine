class_name SpawnTelegraphSystem2D
extends Node2D

var config: Resource


func configure(game_config: Resource) -> void:
	config = _resource_property(game_config, &"spawn_telegraph_config", null) as Resource


func show_warning(warning_position: Vector2, context := {}) -> void:
	if config == null or not bool(_resource_property(config, &"enabled", true)):
		return
	var marker_scene := _resource_property(config, &"marker_scene", null) as PackedScene
	if marker_scene == null:
		return
	var marker := marker_scene.instantiate()
	if not (marker is Node2D):
		marker.queue_free()
		return
	add_child(marker)
	marker.position = warning_position
	if marker.has_method("configure"):
		marker.configure(config, context)


func reset() -> void:
	for child in get_children():
		child.queue_free()


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
