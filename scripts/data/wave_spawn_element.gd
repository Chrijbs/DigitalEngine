extends Resource
class_name WaveSpawnElement

@export_multiline var description := ""
@export_enum("hazard", "time_shard", "boost_gate", "meteor", "back_tracker", "laser_sweep", "mirror_enemy") var kind: String = "hazard"
@export var subtype: String = "grunt"
@export var slot: int = 0
@export var delay: float = 0.0
