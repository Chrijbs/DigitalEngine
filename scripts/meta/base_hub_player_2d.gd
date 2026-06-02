class_name BaseHubPlayer2D
extends CharacterBody2D

@export var speed := 260.0
@export var movement_bounds := Rect2(Vector2.ZERO, Vector2(1088, 640))
@export var sprite_path: NodePath = ^"Sprite"

@onready var sprite: Sprite2D = get_node_or_null(sprite_path) as Sprite2D


func _ready() -> void:
	add_to_group("base_hub_player")


func configure(config: Resource, player_variant: Resource) -> void:
	speed = _resource_float(config, &"player_speed", speed)
	movement_bounds = _resource_rect(config, &"movement_bounds", movement_bounds)
	position = _resource_vector2(config, &"player_start_position", position)
	var texture := _player_texture(player_variant)
	if texture == null:
		texture = _resource_property(config, &"fallback_player_texture", null) as Texture2D
	if sprite != null:
		sprite.texture = texture
		sprite.scale = _resource_vector2(config, &"player_sprite_scale", Vector2.ONE)


func _physics_process(_delta: float) -> void:
	var direction := _input_direction()
	velocity = direction * speed
	move_and_slide()
	position.x = clampf(position.x, movement_bounds.position.x, movement_bounds.end.x)
	position.y = clampf(position.y, movement_bounds.position.y, movement_bounds.end.y)


func _input_direction() -> Vector2:
	var direction := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0
	return direction.normalized()


func _player_texture(player_variant: Resource) -> Texture2D:
	if player_variant == null:
		return null
	var visual_config := _resource_property(player_variant, &"visual_config", null) as Resource
	return _resource_property(visual_config, &"idle_texture", null) as Texture2D


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(resource, property, fallback))


func _resource_vector2(resource: Resource, property: StringName, fallback: Vector2) -> Vector2:
	var value = _resource_property(resource, property, fallback)
	return value if value is Vector2 else fallback


func _resource_rect(resource: Resource, property: StringName, fallback: Rect2) -> Rect2:
	var value = _resource_property(resource, property, fallback)
	return value if value is Rect2 else fallback
