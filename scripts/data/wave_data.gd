extends Resource
class_name WaveData

@export_multiline var description := ""

@export var wave_name: String
@export var min_time: float = 0.0
@export var spawn_elements: Array[WaveSpawnElement] = []
