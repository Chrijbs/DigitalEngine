class_name BaseHubStatusUIConfig2D
extends Resource

@export var prompt_prefix := ""
@export var idle_prompt_key := ""
@export var idle_prompt_title := ""
@export var terminal_prompt_key := ""
@export var terminal_prompt_title := ""
@export var launch_blocked_key := ""
@export var launch_blocked_title := ""
@export var status_coin_format := ""
@export var status_material_format := ""
@export var status_empty_material_text := ""
@export var status_best_format := ""
@export var collector_ready_text := ""
@export var collector_empty_text := ""
@export var core_level_format := ""
@export var core_progress_format := ""
@export var core_next_goal_format := ""
@export var onboarding_step_key := ""
@export var onboarding_step_actions: Array[StringName] = []
@export var onboarding_step_titles: PackedStringArray = []
@export_multiline var onboarding_step_prompts: PackedStringArray = []
@export_multiline var idle_prompt := ""
@export_multiline var terminal_prompt := ""
@export_multiline var launch_blocked_prompt := ""
@export_multiline var onboarding_status_suffix := ""
@export_multiline var onboarding_idle_prompt := ""
