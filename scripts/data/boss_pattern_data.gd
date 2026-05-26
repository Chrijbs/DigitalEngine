class_name BossPatternData
extends Resource

enum PatternType { FAN_SPREAD, TARGETED_BURST, SWEEPING_FAN, LASER }

@export var pattern_type: PatternType = PatternType.FAN_SPREAD
@export var bullet_count: int = 5
@export var bullet_speed: float = 220.0
@export var spread_angle: float = PI * 0.35
@export var laser_warning_duration: float = 1.0
@export var laser_fire_duration: float = 0.8
@export var sweep_speed: float = 0.15
@export var sweep_arc: float = 0.6