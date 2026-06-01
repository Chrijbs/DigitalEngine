class_name TutorialStepData2D
extends Resource

@export var id: StringName = &""
@export var tutorial_stage := 0
@export var title := ""
@export_multiline var body := ""
@export var goal_text := ""
@export var completion_key: StringName = &""
@export var target_value := 1.0
@export var min_seconds := 0.8
@export var grant_energy_ratio := 0.0
@export var grant_score_to_next_upgrade := false
@export var grant_score_delay := 0.0
@export var start_time_left := -1.0
@export var clear_entities_on_start := false
@export var spawns_enabled := true
