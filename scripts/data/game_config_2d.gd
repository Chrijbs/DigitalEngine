class_name GameConfig2D
extends Resource

@export_group("Runtime Resources")
@export var run_balance_config: Resource
@export var player_tuning_config: Resource
@export var time_mode_config: Resource
@export var reward_config: Resource
@export var spawn_tuning_config: Resource
@export var spawn_telegraph_config: Resource
@export var feedback_visual_config: Resource
@export var world_background_config: Resource
@export var route_map_config: Resource
@export var pickup_spawn_config: Resource
@export var rewind_config: Resource
@export var death_wall_config: Resource
@export var meta_progression_config: Resource
@export var tutorial_config: Resource
@export var mission_config: Resource
@export var run_telemetry_config: Resource


func get_play_rect(viewport_size: Vector2) -> Rect2:
	if run_balance_config != null and run_balance_config.has_method("get_play_rect"):
		return run_balance_config.get_play_rect(viewport_size)
	return Rect2(Vector2.ZERO, Vector2(maxf(1.0, viewport_size.x), maxf(1.0, viewport_size.y)))
