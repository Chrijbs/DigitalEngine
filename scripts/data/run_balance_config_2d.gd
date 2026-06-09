class_name RunBalanceConfig2D
extends Resource

@export_group("Run Start")
@export var start_time_seconds := 90.0
@export var max_time_seconds := 200.0

@export_group("Playfield")
@export var play_margin_left := 0.0
@export var play_margin_right := 0.0
@export var play_margin_top := 0.0
@export var play_margin_bottom := 0.0
@export var play_min_size := Vector2(480.0, 270.0)
@export var lane_count := 6

@export_group("Route Distance")
@export var distance_pixels_per_meter := 100.0

@export_group("Run Difficulty")
@export var difficulty_stage_seconds := 45.0
@export var timer_rate_difficulty_max_multiplier := 3.0

@export_group("Level-Up Progression")
@export var upgrade_score_thresholds := PackedFloat32Array()
@export var upgrade_base_score := 20000.0
@export var upgrade_score_growth := 1.65
@export var upgrade_choice_count := 3
@export var upgrade_reroll_count := 1
@export_range(0.0, 20.0, 0.01, "or_greater") var upgrade_tree_focus_weight_bonus := 0.35
@export_range(0.0, 20.0, 0.01, "or_greater") var red_upgrade_weight_multiplier := 0.75

@export_group("Level-Up Presentation")
@export_range(0.0, 2.0, 0.01, "or_greater") var upgrade_hitstop_seconds := 0.0
@export_range(0.0, 1.0, 0.01) var upgrade_presentation_world_scale := 0.08
@export_range(0.0, 2.0, 0.01, "or_greater") var upgrade_choice_open_delay := 1.0
@export_range(0.0, 2.0, 0.01, "or_greater") var upgrade_choice_enter_seconds := 0.18
@export_range(0.0, 2.0, 0.01, "or_greater") var upgrade_choice_exit_seconds := 0.12
@export_range(0.0, 2.0, 0.01, "or_greater") var upgrade_resume_grace_seconds := 0.25


func get_play_rect(viewport_size: Vector2) -> Rect2:
	var left := maxf(0.0, play_margin_left)
	var right := maxf(0.0, play_margin_right)
	var top := maxf(0.0, play_margin_top)
	var bottom := maxf(0.0, play_margin_bottom)
	var min_size := Vector2(
		maxf(1.0, play_min_size.x),
		maxf(1.0, play_min_size.y)
	)
	var width := viewport_size.x - left - right
	var height := viewport_size.y - top - bottom
	if width < min_size.x:
		width = minf(viewport_size.x, min_size.x)
		left = maxf(0.0, (viewport_size.x - width) * 0.5)
	if height < min_size.y:
		height = minf(viewport_size.y, min_size.y)
		top = maxf(0.0, (viewport_size.y - height) * 0.5)
	return Rect2(Vector2(left, top), Vector2(maxf(1.0, width), maxf(1.0, height)))
