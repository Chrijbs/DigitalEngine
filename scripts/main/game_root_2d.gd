class_name GameRoot2D
extends Node2D

const TITLE_SCREEN_PATH := "res://scenes/ui/title_screen_2d.tscn"

@export var config: Resource
@export var catalog: Resource

@onready var player: Node = $World/Player
@onready var entity_container: Node2D = $World/EntityContainer
@onready var run_loop: Node = $Systems/RunLoop
@onready var run_state: Node = $Systems/RunState
@onready var input_controller: Node = $Systems/InputController
@onready var world_background: Node = $WorldBackground
@onready var visual_canvas: Node = $VisualCanvas
@onready var time_mode: Node = $Systems/TimeModeController
@onready var reward: Node = $Systems/RewardSystem
@onready var spawn: Node = $Systems/SpawnSystem
@onready var interaction: Node = $Systems/InteractionSystem
@onready var time_skill: Node = $Systems/TimeSkillSystem
@onready var timeline_rewind: Node = $Systems/TimelineRewindSystem
@onready var death_wall: Node = $Systems/DeathWallSystem
@onready var upgrade_system: Node = $Systems/UpgradeSystem
@onready var progression: Node = get_node_or_null("Systems/ProgressionRepository")
@onready var feedback: Node = $FeedbackSystem
@onready var screen_effects: Node = $ScreenEffects
@onready var audio: Node = $Systems/AudioSystem
@onready var hud: Node = $HUD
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
		"interaction": interaction,
		"time_skill": time_skill,
		"timeline_rewind": timeline_rewind,
		"death_wall": death_wall,
		"upgrade_system": upgrade_system,
		"progression": progression,
		"upgrade_choice": upgrade_choice,
		"feedback": feedback,
		"screen_effects": screen_effects,
		"audio": audio,
	})
	world_background.bind(config, {
		"run_state": run_state,
		"time_mode": time_mode,
		"spawn": spawn,
		"upgrade_system": upgrade_system,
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
		"run_state": run_state,
		"reward": reward,
		"time_mode": time_mode,
		"player": player,
		"upgrade_system": upgrade_system,
	})
	cheat_api.bind(run_loop)
	input_controller.cheat_panel_pressed.connect(cheat_panel.toggle)
	cheat_panel.burst_requested.connect(_trigger_time_burst)
	cheat_panel.score_requested.connect(func(amount: float): run_loop.add_score(amount))
	cheat_panel.time_requested.connect(func(amount: float): run_loop.add_time(amount))
	cheat_panel.energy_requested.connect(run_loop.fill_energy)
	cheat_panel.god_requested.connect(run_loop.toggle_god_mode)
	if hud.has_signal("pause_resume_requested"):
		hud.connect("pause_resume_requested", _resume_run_from_ui)
	if hud.has_signal("pause_restart_requested"):
		hud.connect("pause_restart_requested", _restart_run_from_ui)
	if hud.has_signal("pause_title_requested"):
		hud.connect("pause_title_requested", _return_to_title)
	if hud.has_signal("pause_quit_requested"):
		hud.connect("pause_quit_requested", _quit_game)
	run_loop.run_summary_requested.connect(summary.open)
	summary.restart_requested.connect(_restart_run_from_ui)
	summary.title_requested.connect(_return_to_title)
	run_loop.start_run(false)


func _trigger_time_burst() -> void:
	cheat_api.trigger_time_burst()


func _resume_run_from_ui() -> void:
	run_state.set_paused(false)


func _restart_run_from_ui() -> void:
	if summary != null:
		summary.hide()
	run_loop.start_run(false)
	world_background.reset_scroll()


func _return_to_title() -> void:
	get_tree().change_scene_to_file(TITLE_SCREEN_PATH)


func _quit_game() -> void:
	get_tree().quit()
