class_name BaseHubSidePlayer2D
extends CharacterBody2D

@export var speed := 250.0
@export var acceleration := 1200.0
@export var deceleration := 1700.0
@export var gravity := 1450.0
@export var jump_velocity := 430.0
@export var max_fall_speed := 900.0
@export var movement_bounds := Rect2(Vector2.ZERO, Vector2(1536, 576))
@export var sprite_path: NodePath = ^"Sprite"

@onready var sprite: Sprite2D = get_node_or_null(sprite_path) as Sprite2D

var input_enabled := true


func _ready() -> void:
	add_to_group("base_hub_player")


func configure(config: Resource, player_variant: Resource) -> void:
	var player_config := _resource_property(config, &"player_config", config) as Resource
	var map_config := _resource_property(config, &"map_config", config) as Resource
	speed = _resource_float(player_config, &"speed", speed)
	acceleration = _resource_float(player_config, &"acceleration", acceleration)
	deceleration = _resource_float(player_config, &"deceleration", deceleration)
	gravity = _resource_float(player_config, &"gravity", gravity)
	jump_velocity = _resource_float(player_config, &"jump_velocity", jump_velocity)
	max_fall_speed = _resource_float(player_config, &"max_fall_speed", max_fall_speed)
	floor_snap_length = _resource_float(player_config, &"floor_snap_length", floor_snap_length)
	movement_bounds = _resource_rect(map_config, &"movement_bounds", movement_bounds)
	position = _resource_vector2(player_config, &"start_position", position)
	var texture := _player_texture(player_variant)
	if texture == null:
		texture = _resource_property(player_config, &"fallback_player_texture", null) as Texture2D
	if sprite != null:
		sprite.texture = texture
		sprite.scale = _resource_vector2(player_config, &"sprite_scale", Vector2.ONE)


func set_input_enabled(enabled: bool) -> void:
	input_enabled = enabled
	if not input_enabled:
		velocity.x = 0.0


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	if input_enabled:
		_apply_horizontal_input(delta)
		_apply_jump_input()
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
	move_and_slide()
	_clamp_to_bounds()


func _apply_gravity(delta: float) -> void:
	if is_on_floor() and velocity.y > 0.0:
		velocity.y = 0.0
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)


func _apply_horizontal_input(delta: float) -> void:
	var direction := _horizontal_direction()
	var target_velocity := direction * speed
	var rate := acceleration if not is_zero_approx(direction) else deceleration
	velocity.x = move_toward(velocity.x, target_velocity, maxf(rate, 0.0) * delta)
	if sprite != null and not is_zero_approx(direction):
		sprite.flip_h = direction < 0.0


func _apply_jump_input() -> void:
	if not is_on_floor():
		return
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		velocity.y = -jump_velocity


func _horizontal_direction() -> float:
	var direction := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction += 1.0
	return direction


func _clamp_to_bounds() -> void:
	var clamped_x := clampf(position.x, movement_bounds.position.x, movement_bounds.end.x)
	var clamped_y := clampf(position.y, movement_bounds.position.y, movement_bounds.end.y)
	if not is_equal_approx(clamped_x, position.x):
		velocity.x = 0.0
	if not is_equal_approx(clamped_y, position.y):
		velocity.y = 0.0
	position = Vector2(clamped_x, clamped_y)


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
