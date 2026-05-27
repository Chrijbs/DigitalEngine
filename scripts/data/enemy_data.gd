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

@export_group("特殊行为：冲刺型 (Rusher)")
@export var rush_delay: float = 0.0
@export var rush_speed: float = 0.0

@export_group("特殊行为：追踪型 (Missile/Clutcher/Blocker)")
@export var track_vertical_speed: float = 0.0
@export var track_activation_threshold: float = 0.0

@export_group("特殊行为：正弦型 (Sinewave)")
@export var sine_frequency: float = 0.0
@export var sine_amplitude: float = 0.0

@export_group("特殊行为：抗时间控制")
@export var time_locked: bool = false

@export_group("特殊行为：镜像追踪")
@export var mirror_track_speed: float = 0.0

@export_group("特殊行为：生成型 (Spawner)")
@export var spawn_interval: float = 2.5
@export var spawn_count: int = 4
@export var child_scale: float = 0.55
@export var child_speed_mult: float = 0.7

@export_group("特殊行为：导弹型 (Missile)")
@export var missile_track_duration: float = 0.0
@export var missile_lock_duration: float = 0.0
@export var missile_rush_speed: float = 0.0

@export_group("爆炸型 (Unstable)")
@export var explosion_radius: float = 190.0
@export var explosion_score: int = 650

@export_group("行为类型标志")
@export var is_meteor: bool = false
@export var laser_sweep_enabled: bool = false
@export var back_tracker_lifetime: float = 0.0
