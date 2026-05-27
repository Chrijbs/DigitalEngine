class_name BossBalanceConfig
extends Resource

@export_multiline var description := ""

@export_group("Boss 本体")
@export var boss_spawn_x := 1850.0
@export var laser_thickness := 40.0
@export var shield_mult_floor := 0.4

@export_group("子弹")
@export var bullet_speed := 200.0
@export var bullet_lifetime := 20.0
@export var bullet_damage := 1.0
@export var bullet_rate_min := 2.0

@export_group("随从")
@export var minion_size := Vector2(66.0, 36.0)
@export var minion_rate_min := 2.5
@export var minion_speed_base := 0.85

@export_group("能量碎片")
@export var fragment_cooldown_min := 1.8

@export_group("边界清理")
@export var bullet_cleanup_margin := 150.0

@export_group("随从波次冷却")
@export var stage1_minion_cooldown := 9999.0
@export var stage2_minion_cooldown := 4.0