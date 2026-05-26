extends Resource
class_name EnemyData

@export_multiline var description := ""

@export_group("Visual")
@export var texture: Texture2D
@export var material: Material

@export_group("Gameplay")
@export var subtype: String = "grunt"
@export var scene: PackedScene
@export var base_size: Vector2 = Vector2(70.0, 40.0)
@export var base_speed_factor: float = 1.0
@export var score_reward: int = 100
