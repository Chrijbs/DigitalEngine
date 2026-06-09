class_name GameRoot2D
extends Node2D

const TITLE_SCREEN_PATH := "res://scenes/ui/title_screen_2d.tscn"
const PREPARATION_SCREEN_PATH := "res://scenes/ui/preparation_screen_2d.tscn"
const BASE_HUB_SCENE_PATH := "res://scenes/meta/base_hub_2d.tscn"

@export var config: Resource
@export var catalog: Resource

@onready var world_pixel_layer: Node = $WorldPixelLayer
@onready var player: Node = $WorldPixelLayer/SubViewport/World/Player
@onready var entity_container: Node2D = $WorldPixelLayer/SubViewport/World/EntityContainer
@onready var run_loop: Node = $Systems/RunLoop
@onready var run_state: Node = $Systems/RunState
@onready var input_controller: Node = $Systems/InputController
@onready var world_background: Node = $WorldBackground
@onready var visual_canvas: Node = $WorldPixelLayer/SubViewport/VisualCanvas
@onready var time_mode: Node = $Systems/TimeModeController
@onready var reward: Node = $Systems/RewardSystem
@onready var spawn: Node = $Systems/SpawnSystem
@onready var distance_system: Node = $Systems/RunDistanceSystem
@onready var route_segment: Node = $Systems/RouteSegmentSystem
@onready var run_loot: Node = $Systems/RunLootSystem
@onready var spawn_telegraph: Node = $WorldPixelLayer/SubViewport/SpawnTelegraphSystem
@onready var interaction: Node = $Systems/InteractionSystem
@onready var time_skill: Node = $Systems/TimeSkillSystem
@onready var timeline_rewind: Node = $Systems/TimelineRewindSystem
@onready var death_wall: Node = $Systems/DeathWallSystem
@onready var upgrade_system: Node = $Systems/UpgradeSystem
@onready var progression: Node = get_node_or_null("Systems/ProgressionRepository")
@onready var tutorial_system: Node = $Systems/TutorialSystem
@onready var mission_system: Node = $Systems/MissionSystem
@onready var feedback: Node = $WorldPixelLayer/SubViewport/FeedbackSystem
@onready var screen_effects: Node = $ScreenEffects
@onready var audio: Node = $Systems/AudioSystem
@onready var hud: Node = $HUD
@onready var tutorial_overlay: Node = $TutorialOverlay
@onready var upgrade_choice: Node = $UpgradeChoice
@onready var hud_presenter: Node = $Systems/HudPresenter
@onready var cheat_panel: Node = $CheatPanel
@onready var cheat_api: Node = $Systems/CheatApi
@onready var summary: Node = $RunSummary


func _ready() -> void:
	run_loop.config = config
	run_loop.catalog = catalog
	run_loop.bind({
		"player": player,
		"entity_container": entity_container,
		"run_state": run_state,
		"input": input_controller,
		"time_mode": time_mode,
		"reward": reward,
		"spawn": spawn,
		"distance_system": distance_system,
		"route_segment": route_segment,
		"run_loot": run_loot,
		"spawn_telegraph": spawn_telegraph,
		"interaction": interaction,
		"time_skill": time_skill,
		"timeline_rewind": timeline_rewind,
		"death_wall": death_wall,
		"upgrade_system": upgrade_system,
		"tutorial_system": tutorial_system,
		"tutorial_overlay": tutorial_overlay,
		"mission_system": mission_system,
		"progression": progression,
		"upgrade_choice": upgrade_choice,
		"feedback": feedback,
		"screen_effects": screen_effects,
		"audio": audio,
	})
	world_background.bind(config, {
		"run_state": run_state,
		"run_loop": run_loop,
		"time_mode": time_mode,
		"spawn": spawn,
		"upgrade_system": upgrade_system,
	})
	if route_segment != null and route_segment.has_signal("segment_changed"):
		route_segment.segment_changed.connect(_on_route_segment_changed)
		if route_segment.has_method("get_current_segment"):
			_apply_route_segment_background(route_segment.get_current_segment())
	if world_pixel_layer != null and world_pixel_layer.has_method("configure"):
		world_pixel_layer.configure(config.feedback_visual_config if config != null else null, config)
	if screen_effects != null and screen_effects.has_method("configure"):
		screen_effects.configure(config.feedback_visual_config if config != null else null, config, {
			"time_mode": time_mode,
		})
	visual_canvas.bind(config, {
		"run_state": run_state,
		"time_mode": time_mode,
		"reward": reward,
		"death_wall": death_wall,
		"player": player,
	})
	hud_presenter.bind({
		"hud": hud,
		"run_loop": run_loop,
		"run_state": run_state,
		"reward": reward,
		"time_mode": time_mode,
		"player": player,
		"upgrade_system": upgrade_system,
		"route_segment": route_segment,
		"mission_system": mission_system,
	})
	cheat_api.bind(run_loop)
	input_controller.cheat_panel_pressed.connect(cheat_panel.toggle)
	cheat_panel.burst_requested.connect(_trigger_time_burst)
	cheat_panel.score_requested.connect(func(amount: float): run_loop.add_score(amount))
	cheat_panel.time_requested.connect(func(amount: float): run_loop.add_time(amount))
	cheat_panel.coins_requested.connect(func(amount: int): run_loop.add_coins(amount))
	cheat_panel.energy_requested.connect(run_loop.fill_energy)
	cheat_panel.heal_requested.connect(run_loop.restore_player_health)
	cheat_panel.upgrade_requested.connect(run_loop.force_upgrade_choice)
	cheat_panel.god_requested.connect(run_loop.toggle_god_mode)
	if hud.has_signal("pause_resume_requested"):
		hud.connect("pause_resume_requested", _resume_run_from_ui)
	if hud.has_signal("pause_restart_requested"):
		hud.connect("pause_restart_requested", _restart_run_from_ui)
	if hud.has_signal("pause_title_requested"):
		hud.connect("pause_title_requested", _return_to_title)
	if hud.has_signal("pause_base_requested"):
		hud.connect("pause_base_requested", _return_to_base_hub)
	run_loop.run_summary_requested.connect(summary.open)
	summary.restart_requested.connect(_restart_run_from_ui)
	summary.preparation_requested.connect(_return_to_preparation)
	summary.base_requested.connect(_return_to_base_hub)
	if tutorial_system != null and tutorial_system.has_signal("completed"):
		tutorial_system.completed.connect(_on_tutorial_completed)
	if mission_system != null and mission_system.has_signal("run_started"):
		mission_system.run_started.connect(_on_mission_run_started)
	if mission_system != null and mission_system.has_signal("mission_completed"):
		mission_system.mission_completed.connect(_on_mission_completed)
	run_loop.start_run(_should_start_tutorial())


func _trigger_time_burst() -> void:
	cheat_api.trigger_time_burst()


func _resume_run_from_ui() -> void:
	run_state.set_paused(false)


func _restart_run_from_ui() -> void:
	if summary != null:
		summary.hide()
	run_loop.start_run(_should_start_tutorial())
	world_background.reset_scroll()


func _on_tutorial_completed() -> void:
	if progression != null and progression.has_method("mark_tutorial_completed"):
		progression.mark_tutorial_completed()
	if run_loop != null and run_loop.has_method("finish_tutorial_into_play"):
		run_loop.finish_tutorial_into_play()


func _on_mission_run_started(missions: Array) -> void:
	if tutorial_overlay != null and tutorial_overlay.has_method("show_mission_start"):
		tutorial_overlay.show_mission_start(missions)


func _on_mission_completed(mission: Dictionary) -> void:
	if tutorial_overlay != null and tutorial_overlay.has_method("show_mission_completed"):
		tutorial_overlay.show_mission_completed(mission)


func _on_route_segment_changed(segment: Resource, _state: Dictionary) -> void:
	_apply_route_segment_background(segment)


func _apply_route_segment_background(segment: Resource) -> void:
	if world_background == null or not world_background.has_method("set_background_config"):
		return
	var background_config: Resource = null
	if segment != null:
		background_config = segment.get(&"background_config") as Resource
	world_background.set_background_config(background_config)


func _return_to_title() -> void:
	get_tree().change_scene_to_file(TITLE_SCREEN_PATH)


func _return_to_preparation() -> void:
	if progression != null and progression.has_method("is_onboarding_hub_guidance_pending") and progression.is_onboarding_hub_guidance_pending():
		_return_to_base_hub()
		return
	get_tree().change_scene_to_file(PREPARATION_SCREEN_PATH)


func _return_to_base_hub() -> void:
	get_tree().change_scene_to_file(BASE_HUB_SCENE_PATH)


func _quit_game() -> void:
	get_tree().quit()


func _should_start_tutorial() -> bool:
	return progression != null and "tutorial_completed" in progression and not progression.tutorial_completed
