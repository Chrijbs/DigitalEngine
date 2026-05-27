@tool
extends Node2D
class_name Coin

signal collected()

@export_group("Economy")
@export var value := 1

@export_group("Movement")
@export var size := Vector2(26.0, 26.0)
@export var speed_factor := 0.72
@export var drag := 260.0
@export var magnet_speed := 980.0
@export var magnet_acceleration := 1400.0
@export var magnet_delay := 0.0
@export var lifetime := 8.0

var velocity := Vector2.ZERO
var hit := false
var magnetized := false
var magnet_velocity := 0.0
var life_left := 0.0
var age := 0.0

var collectible_component: CollectibleComponent

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	life_left = lifetime
	collectible_component = get_node_or_null("CollectibleComponent") as CollectibleComponent
	if collectible_component == null:
		collectible_component = CollectibleComponent.new()
		collectible_component.name = "CollectibleComponent"
		collectible_component.type = "coin"
		add_child(collectible_component)

	var shape_node := collectible_component.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		shape_node = CollisionShape2D.new()
		shape_node.name = "CollisionShape2D"
		collectible_component.add_child(shape_node)

	if shape_node.shape == null:
		shape_node.shape = CircleShape2D.new()

	if shape_node.shape is CircleShape2D:
		(shape_node.shape as CircleShape2D).radius = maxf(size.x, size.y) * 0.5
	elif shape_node.shape is RectangleShape2D:
		(shape_node.shape as RectangleShape2D).size = size

	if not collectible_component.collected.is_connected(_on_collected):
		collectible_component.collected.connect(_on_collected)

func launch(initial_velocity: Vector2) -> void:
	velocity = initial_velocity

func get_rect() -> Rect2:
	return Rect2(position - size * 0.5, size)

func update_entity(delta: float, scroll_speed: float, player_pos: Vector2, can_magnet: bool, magnet_range: float, magnet_speed_multiplier: float = 1.0) -> void:
	if Engine.is_editor_hint():
		return

	life_left -= delta
	age += delta
	position.x -= scroll_speed * speed_factor * delta
	position += velocity * delta
	velocity = velocity.move_toward(Vector2.ZERO, drag * delta)

	if hit:
		return

	modulate = Color.WHITE if can_magnet else Color(0.35, 0.35, 0.35, 1.0)

	var to_player := player_pos - position
	var distance := to_player.length()
	if can_magnet and age >= magnet_delay and distance <= magnet_range:
		magnetized = true

	if magnetized and distance > 0.001:
		var target_speed := magnet_speed * magnet_speed_multiplier
		magnet_velocity = move_toward(magnet_velocity, target_speed, magnet_acceleration * magnet_speed_multiplier * delta)
		position += to_player.normalized() * magnet_velocity * delta

	if collectible_component != null:
		collectible_component.collect_overlapping_hurtboxes()

func expired() -> bool:
	return life_left <= 0.0

func _on_collected() -> void:
	if not hit:
		collected.emit()
