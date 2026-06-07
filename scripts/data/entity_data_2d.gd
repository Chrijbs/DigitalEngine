class_name EntityData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_enum("player", "hazard", "coin", "time_shard", "heart", "boost_gate", "cargo", "boss", "boss_bullet") var kind := "hazard"
@export var scene: PackedScene
@export var texture: Texture2D
@export_enum("auto", "sprite", "coin_diamond", "time_shard_diamond", "heart", "boost_gate", "gravity_hole", "enemy_triangle", "boss_bullet_diamond", "debug_rect") var visual_shape := "auto"
@export var visual_size := Vector2(64.0, 48.0)
@export var tint := Color.WHITE
@export var collision: Resource
@export var movement: Resource
@export_group("Pickup")
@export var collect_requires_slow := false
@export var use_direct_magnet := false
@export var score_value := 100.0
@export var coin_value := 1
@export var time_bonus := 0.0
@export var health_bonus := 0
@export var loot_pack: Resource
@export_group("Combat")
@export var damage := 1
@export var max_health := 1.0
@export var burst_drops_time_shard := true
@export var tags: Array[StringName] = []
@export_group("Spawn")
@export_enum("default", "meteor", "left") var spawn_mode := "default"
@export var spawn_x_offset := 32.0
@export var spawn_y_offset := 0.0
