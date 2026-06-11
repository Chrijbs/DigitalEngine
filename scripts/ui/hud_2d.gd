class_name Hud2D
extends CanvasLayer

signal pause_resume_requested()
signal pause_restart_requested()
signal pause_title_requested()
signal pause_base_requested()

@export var needle_min_rotation: float = -1.15
@export var needle_max_rotation: float = 1.15
@export var ui_text: Resource = preload("res://data/ui/hud_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

const TEXT_BINDINGS := [
	["GameplayRoot/ScoreTitle", "score_label"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/Title", "pause_title"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/Subtitle", "pause_subtitle"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/ScoreTitle", "pause_score_label"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/TimeTitle", "pause_time_label"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/LevelTitle", "pause_level_label"],
	["PauseScreen/MissionPanel/MissionMargin/MissionVBox/MissionTitle", "mission_title"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowTop/ResumeButton", "resume_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowTop/RestartButton", "restart_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/TitleButton", "title_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/SettingsButton", "settings_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/BaseButton", "base_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SettingsTitle", "settings_title"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/AudioTitle", "audio_title"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/MasterRow/MasterLabel", "master_volume_label"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/MusicRow/MusicLabel", "music_volume_label"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SfxRow/SfxLabel", "sfx_volume_label"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/DisplayTitle", "display_title"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/ResolutionRow/ResolutionLabel", "resolution_label"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/FullscreenToggle", "fullscreen_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/VsyncToggle", "vsync_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SettingsButtonRow/ResetButton", "reset_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SettingsButtonRow/BackButton", "back_button_text"],
	["GameOverScreen/Label", "game_over_label"],
]

@onready var gameplay_root: Control = get_node_or_null("GameplayRoot") as Control
@onready var distance_value: Label = get_node_or_null("GameplayRoot/DistanceValue") as Label
@onready var route_segment_value: Label = get_node_or_null("GameplayRoot/RouteSegmentValue") as Label
@onready var score_value: Label = get_node_or_null("GameplayRoot/ScoreValue") as Label
@onready var coin_cluster: Control = get_node_or_null("GameplayRoot/CoinCluster") as Control
@onready var heart_1_empty: TextureRect = get_node_or_null("GameplayRoot/HudModule/LifeRow/Heart1/Empty") as TextureRect
@onready var heart_1_full: TextureRect = get_node_or_null("GameplayRoot/HudModule/LifeRow/Heart1/Full") as TextureRect
@onready var heart_2_empty: TextureRect = get_node_or_null("GameplayRoot/HudModule/LifeRow/Heart2/Empty") as TextureRect
@onready var heart_2_full: TextureRect = get_node_or_null("GameplayRoot/HudModule/LifeRow/Heart2/Full") as TextureRect
@onready var heart_3_empty: TextureRect = get_node_or_null("GameplayRoot/HudModule/LifeRow/Heart3/Empty") as TextureRect
@onready var heart_3_full: TextureRect = get_node_or_null("GameplayRoot/HudModule/LifeRow/Heart3/Full") as TextureRect
@onready var time_value: Label = get_node_or_null("GameplayRoot/HudModule/TimeValue") as Label
@onready var reserve_value: Label = get_node_or_null("GameplayRoot/HudModule/ReserveValue") as Label
@onready var fast_value: Label = get_node_or_null("GameplayRoot/HudModule/FastDial/SpeedValue") as Label
@onready var fast_needle: Control = get_node_or_null("GameplayRoot/HudModule/FastDial/SpeedNeedle") as Control
@onready var slow_value: Label = get_node_or_null("GameplayRoot/HudModule/SlowDial/SnapValue") as Label
@onready var slow_needle: Control = get_node_or_null("GameplayRoot/HudModule/SlowDial/SnapNeedle") as Control
@onready var burst_mini_dial: Control = get_node_or_null("GameplayRoot/HudModule/BurstMiniDial") as Control
@onready var burst_value: Label = get_node_or_null("GameplayRoot/HudModule/BurstMiniDial/BurstValue") as Label
@onready var burst_needle: Control = get_node_or_null("GameplayRoot/HudModule/BurstMiniDial/BurstNeedle") as Control
@onready var snap_mini_dial: Control = get_node_or_null("GameplayRoot/HudModule/SnapMiniDial") as Control
@onready var snap_status_value: Label = get_node_or_null("GameplayRoot/HudModule/SnapMiniDial/SnapValue") as Label
@onready var snap_status_needle: Control = get_node_or_null("GameplayRoot/HudModule/SnapMiniDial/SnapStatusNeedle") as Control
@onready var energy_progress: ProgressBar = get_node_or_null("GameplayRoot/TopEnergy/EnergyProgress") as ProgressBar
@onready var player_cooldown_root: Control = get_node_or_null("PlayerCooldownRoot") as Control
@onready var snap_player_cooldown: Control = get_node_or_null("PlayerCooldownRoot/SnapCooldownRing") as Control
@onready var burst_player_cooldown: Control = get_node_or_null("PlayerCooldownRoot/BurstCooldownRing") as Control
@onready var progression_toast: Control = get_node_or_null("ProgressionToast") as Control
@onready var progression_toast_label: Label = get_node_or_null("ProgressionToast/Margin/Label") as Label
@onready var near_death_overlay: ColorRect = get_node_or_null("NearDeathOverlay") as ColorRect
@onready var backlash_overlay: ColorRect = get_node_or_null("BacklashOverlay") as ColorRect
@onready var settings: SettingsRepository2D = get_node_or_null("SettingsRepository") as SettingsRepository2D
@onready var pause_screen: Control = get_node_or_null("PauseScreen") as Control
@onready var pause_backdrop: Control = get_node_or_null("PauseScreen/RightBlur") as Control
@onready var pause_side_panel: Control = get_node_or_null("PauseScreen/PauseCenter") as Control
@onready var pause_subtitle: Control = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/Subtitle") as Control
@onready var pause_stats_grid: Control = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid") as Control
@onready var pause_score_value: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/ScoreValue") as Label
@onready var pause_time_value: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/TimeValue") as Label
@onready var pause_coin_title: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/CoinTitle") as Label
@onready var pause_coin_value: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/CoinValue") as Label
@onready var pause_level_value: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid/LevelValue") as Label
@onready var pause_mission_panel: Control = get_node_or_null("PauseScreen/MissionPanel") as Control
@onready var pause_mission_list: VBoxContainer = get_node_or_null("PauseScreen/MissionPanel/MissionMargin/MissionVBox/MissionList") as VBoxContainer
@onready var pause_button_row_top: Control = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowTop") as Control
@onready var pause_button_row_bottom: Control = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom") as Control
@onready var pause_resume_button: Button = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowTop/ResumeButton") as Button
@onready var pause_restart_button: Button = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowTop/RestartButton") as Button
@onready var pause_title_button: Button = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/TitleButton") as Button
@onready var pause_settings_button: Button = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/SettingsButton") as Button
@onready var pause_base_button: Button = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/BaseButton") as Button
@onready var pause_settings_panel: Control = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel") as Control
@onready var pause_master_slider: HSlider = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/MasterRow/MasterSlider") as HSlider
@onready var pause_master_value: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/MasterRow/MasterValue") as Label
@onready var pause_music_slider: HSlider = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/MusicRow/MusicSlider") as HSlider
@onready var pause_music_value: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/MusicRow/MusicValue") as Label
@onready var pause_sfx_slider: HSlider = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SfxRow/SfxSlider") as HSlider
@onready var pause_sfx_value: Label = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SfxRow/SfxValue") as Label
@onready var pause_resolution_options: OptionButton = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/ResolutionRow/ResolutionOptions") as OptionButton
@onready var pause_fullscreen_toggle: CheckButton = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/FullscreenToggle") as CheckButton
@onready var pause_vsync_toggle: CheckButton = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/VsyncToggle") as CheckButton
@onready var pause_reset_settings_button: Button = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SettingsButtonRow/ResetButton") as Button
@onready var pause_back_settings_button: Button = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SettingsButtonRow/BackButton") as Button
@onready var game_over_screen: Control = get_node_or_null("GameOverScreen") as Control

var _pause_visible_last_frame := false
var _pause_screen_closing := false
var _progression_toast_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_static_texts()
	_hide_gameplay_coin_ui()
	if near_death_overlay != null:
		near_death_overlay.hide()
	if backlash_overlay != null:
		backlash_overlay.hide()
	if pause_screen != null:
		pause_screen.hide()
	if pause_backdrop != null:
		pause_backdrop.hide()
	if pause_settings_panel != null:
		pause_settings_panel.hide()
	if pause_mission_panel != null:
		pause_mission_panel.hide()
	if game_over_screen != null:
		game_over_screen.hide()
	if progression_toast != null:
		progression_toast.hide()
	if burst_mini_dial != null:
		burst_mini_dial.hide()
	if snap_mini_dial != null:
		snap_mini_dial.hide()
	if settings != null:
		settings.load_state()
		settings.apply()
		_populate_pause_resolution_options()
		_sync_settings_controls()
	if pause_resume_button != null:
		pause_resume_button.pressed.connect(_on_pause_resume_pressed)
	if pause_restart_button != null:
		pause_restart_button.pressed.connect(_on_pause_restart_pressed)
	if pause_title_button != null:
		pause_title_button.pressed.connect(_on_pause_title_pressed)
	if pause_settings_button != null:
		pause_settings_button.pressed.connect(_open_pause_settings)
	if pause_base_button != null:
		pause_base_button.pressed.connect(_on_pause_base_pressed)
	_connect_pause_settings_controls()
	_wire_pause_menu_motion()


func update_state(state: Dictionary) -> void:
	var score := float(state.get("score", 0.0))
	var time_left := float(state.get("time_left", 0.0))
	var distance_meters := float(state.get("distance_meters", 0.0))
	var route_segment := _dictionary(state.get("route_segment", {}))
	var lives := int(state.get("lives", 0))
	var max_lives := maxi(1, int(state.get("max_lives", 1)))
	var throttle := float(state.get("time_throttle", 0.0))
	var snap_cd := float(state.get("snap_cd", 0.0))
	var snap_total := float(state.get("snap_total", 1.0))
	var burst_cd := float(state.get("burst_cd", 0.0))
	var burst_total := float(state.get("burst_total", 1.0))
	var snap_ready := _cooldown_ready_ratio_values(snap_cd, snap_total)
	var burst_ready := _cooldown_ready_ratio_values(burst_cd, burst_total)
	var upgrade := _dictionary(state.get("upgrade", {}))
	var fast_ratio := clampf(throttle, 0.0, 1.0)
	var slow_ratio := clampf(-throttle, 0.0, 1.0)

	_set_label(score_value, _ui(&"score_value_format") % int(round(score)))
	_set_label(distance_value, _ui(&"distance_format") % int(round(maxf(distance_meters, 0.0))))
	_set_route_segment_label(route_segment)
	_set_label(time_value, _ui(&"time_value_format") % int(ceil(maxf(time_left, 0.0))))
	_set_label(reserve_value, _format_reserve_value(lives, max_lives))
	_set_label(fast_value, _ui(&"dial_value_format") % int(round(fast_ratio * 99.0)))
	_set_label(slow_value, _ui(&"dial_value_format") % int(round(slow_ratio * 99.0)))
	_set_label(burst_value, _ui(&"dial_value_format") % int(round(burst_ready * 99.0)))
	_set_label(snap_status_value, _ui(&"dial_value_format") % int(round(snap_ready * 99.0)))
	_set_label(pause_score_value, _ui(&"score_value_format") % int(round(score)))
	_set_label(pause_time_value, _ui(&"time_value_format") % int(ceil(maxf(time_left, 0.0))))
	_set_label(pause_level_value, _ui(&"pause_level_value_format") % int(upgrade.get("level", 0)))
	_update_pause_missions(state.get("missions", []))

	_set_hearts(lives, max_lives)
	_set_progress(energy_progress, _ratio(float(state.get("energy", 0.0)), float(state.get("max_energy", 1.0))) * 100.0)
	_set_needle(fast_needle, fast_ratio)
	_set_needle(slow_needle, slow_ratio)
	_set_needle(burst_needle, burst_ready)
	_set_needle(snap_status_needle, snap_ready)
	_update_player_cooldowns(state, snap_cd, snap_total, burst_cd, burst_total)
	_update_near_death_overlay(
		float(state.get("near_death_pressure", 0.0)),
		float(state.get("near_death_desaturation_max", 0.78))
	)
	show_message(String(state.get("message", "")))


func update_backlash(intensity: float) -> void:
	if backlash_overlay == null:
		return
	if intensity > 0.0:
		backlash_overlay.show()
		var mat := backlash_overlay.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("intensity", intensity)
		else:
			backlash_overlay.color.a = clampf(intensity, 0.0, 1.0)
	else:
		backlash_overlay.hide()


func show_upgrade_applied(upgrade: Resource) -> void:
	if upgrade == null:
		return
	var display_name := String(upgrade.get(&"display_name"))
	var tree_name := String(upgrade.get(&"tree_display_name"))
	var label := display_name
	if tree_name != "":
		label = "%s / %s" % [tree_name, display_name]
	var format := _ui(&"upgrade_applied_format")
	if format != "":
		show_progression_notice(format % label)
	else:
		show_progression_notice(label)


func show_progression_notice(text: String, hold_seconds := 1.7) -> void:
	if progression_toast == null or progression_toast_label == null or text.strip_edges() == "":
		return
	if _progression_toast_tween != null and _progression_toast_tween.is_valid():
		_progression_toast_tween.kill()
	_progression_toast_tween = null
	progression_toast_label.text = text
	progression_toast.show()
	progression_toast.modulate.a = 0.0
	progression_toast.scale = Vector2(0.98, 0.98)
	_progression_toast_tween = create_tween()
	_progression_toast_tween.tween_property(progression_toast, "modulate:a", 1.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_progression_toast_tween.parallel().tween_property(progression_toast, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_progression_toast_tween.tween_interval(maxf(0.1, hold_seconds))
	_progression_toast_tween.tween_property(progression_toast, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_progression_toast_tween.tween_callback(Callable(progression_toast, "hide"))


func _update_near_death_overlay(pressure: float, max_desaturation: float) -> void:
	if near_death_overlay == null:
		return
	var safe_pressure := clampf(pressure, 0.0, 1.0)
	if safe_pressure <= 0.01:
		near_death_overlay.hide()
		var inactive_material := near_death_overlay.material as ShaderMaterial
		if inactive_material != null:
			inactive_material.set_shader_parameter("desaturation", 0.0)
		return
	near_death_overlay.show()
	var shader_material := near_death_overlay.material as ShaderMaterial
	if shader_material != null:
		shader_material.set_shader_parameter("desaturation", safe_pressure * clampf(max_desaturation, 0.0, 1.0))


func show_message(text: String) -> void:
	var is_paused := text == "PAUSED"
	var is_game_over := text == "GAME OVER"
	var is_run_ending := text == "RUN ENDING"
	if pause_screen != null:
		if is_paused:
			_show_pause_screen()
		elif _pause_visible_last_frame:
			_hide_pause_screen()
		elif not _pause_screen_closing:
			pause_screen.hide()
	_pause_visible_last_frame = is_paused
	if game_over_screen != null:
		game_over_screen.visible = is_game_over
	if gameplay_root != null:
		gameplay_root.visible = not is_game_over and not is_run_ending
	if player_cooldown_root != null:
		player_cooldown_root.visible = not is_game_over and not is_run_ending


func _show_pause_screen() -> void:
	if pause_screen == null:
		return
	if pause_screen.visible and not _pause_screen_closing:
		return
	_pause_screen_closing = false
	pause_screen.show()
	_show_pause_main(false)
	if pause_backdrop != null:
		MenuMotion.backdrop_in(self, pause_backdrop, menu_motion_config)
	if pause_side_panel != null:
		MenuMotion.side_panel_in(self, pause_side_panel, menu_motion_config)
	if pause_mission_panel != null:
		pause_mission_panel.hide()
		MenuMotion.secondary_panel_in(self, pause_mission_panel, menu_motion_config)
	call_deferred("_release_ui_focus")


func _hide_pause_screen() -> void:
	if pause_screen == null or not pause_screen.visible or _pause_screen_closing:
		return
	_pause_screen_closing = true
	if pause_backdrop != null:
		MenuMotion.backdrop_out(self, pause_backdrop, menu_motion_config)
	if pause_mission_panel != null and pause_mission_panel.visible:
		MenuMotion.secondary_panel_out(self, pause_mission_panel, menu_motion_config)
	if pause_side_panel != null:
		MenuMotion.side_panel_out(self, pause_side_panel, menu_motion_config, Callable(self, "_finish_hide_pause_screen"))
	else:
		_finish_hide_pause_screen()


func _finish_hide_pause_screen() -> void:
	if pause_screen == null:
		return
	_pause_screen_closing = false
	if _pause_visible_last_frame:
		return
	if pause_mission_panel != null:
		pause_mission_panel.hide()
	pause_screen.hide()


func _set_label(label: Label, text: String) -> void:
	if label != null:
		label.text = text


func _set_route_segment_label(segment: Dictionary) -> void:
	if route_segment_value == null:
		return
	var display_name := String(segment.get("display_name", ""))
	if display_name == "":
		route_segment_value.text = _ui(&"route_segment_empty_text")
		route_segment_value.visible = route_segment_value.text != ""
		return
	route_segment_value.text = _ui(&"route_segment_format") % display_name
	route_segment_value.visible = true


func _format_reserve_value(lives: int, max_lives: int) -> String:
	return _ui(&"reserve_format") % [maxi(0, lives), maxi(1, max_lives)]


func _update_pause_missions(missions_value) -> void:
	if pause_mission_list == null:
		return
	var missions: Array = missions_value if missions_value is Array else []
	var labels := _pause_mission_labels()
	for i in range(labels.size()):
		var label := labels[i] as Label
		if label == null:
			continue
		if i >= missions.size():
			label.text = _ui(&"mission_empty_text")
			continue
		label.text = _format_mission(missions[i])


func _pause_mission_labels() -> Array:
	var labels := []
	_collect_pause_mission_labels(pause_mission_list, labels)
	return labels


func _collect_pause_mission_labels(node: Node, labels: Array) -> void:
	if node == null:
		return
	for child in node.get_children():
		if child is Label:
			labels.append(child)
			continue
		_collect_pause_mission_labels(child, labels)


func _format_mission(value) -> String:
	var mission: Dictionary = value if value is Dictionary else {}
	var progress := float(mission.get("progress", 0.0))
	var target := maxf(1.0, float(mission.get("target", 1.0)))
	var reward := int(mission.get("reward_coins", 0))
	return _ui(&"mission_format") % [
		String(mission.get("difficulty_label", "I")),
		String(mission.get("title", "")),
		int(floor(progress)),
		int(ceil(target)),
		reward,
	]


func _connect_pause_settings_controls() -> void:
	if pause_master_slider != null:
		pause_master_slider.value_changed.connect(_set_master_volume)
	if pause_music_slider != null:
		pause_music_slider.value_changed.connect(_set_music_volume)
	if pause_sfx_slider != null:
		pause_sfx_slider.value_changed.connect(_set_sfx_volume)
	if pause_resolution_options != null:
		pause_resolution_options.item_selected.connect(_set_resolution_index)
	if pause_fullscreen_toggle != null:
		pause_fullscreen_toggle.toggled.connect(_set_fullscreen)
	if pause_vsync_toggle != null:
		pause_vsync_toggle.toggled.connect(_set_vsync_enabled)
	if pause_reset_settings_button != null:
		pause_reset_settings_button.pressed.connect(_reset_pause_settings)
	if pause_back_settings_button != null:
		pause_back_settings_button.pressed.connect(_show_pause_main)


func _wire_pause_menu_motion() -> void:
	for button in [
		pause_resume_button,
		pause_restart_button,
		pause_title_button,
		pause_settings_button,
		pause_base_button,
		pause_resolution_options,
		pause_reset_settings_button,
		pause_back_settings_button,
	]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func _open_pause_settings() -> void:
	if pause_settings_panel == null:
		return
	_sync_settings_controls()
	_set_pause_main_visible(false)
	if pause_mission_panel != null and pause_mission_panel.visible:
		MenuMotion.secondary_panel_out(self, pause_mission_panel, menu_motion_config)
	pause_settings_panel.show()
	MenuMotion.content_switch(self, pause_settings_panel, menu_motion_config)
	call_deferred("_release_ui_focus")


func _show_pause_main(grab := true) -> void:
	_set_pause_main_visible(true)
	if pause_settings_panel != null:
		pause_settings_panel.hide()
	if grab and pause_side_panel != null:
		MenuMotion.content_switch(self, pause_side_panel, menu_motion_config)
	if grab and pause_mission_panel != null:
		MenuMotion.secondary_panel_in(self, pause_mission_panel, menu_motion_config, 0.0)
	call_deferred("_release_ui_focus")


func _set_pause_main_visible(visible_flag: bool) -> void:
	for node in [pause_subtitle, pause_stats_grid, pause_button_row_top, pause_button_row_bottom]:
		if node != null:
			node.visible = visible_flag


func _set_master_volume(value: float) -> void:
	if settings == null:
		return
	settings.set_master_volume(value)
	_set_percent_text(pause_master_value, settings.master_volume)


func _set_music_volume(value: float) -> void:
	if settings == null:
		return
	settings.set_music_volume(value)
	_set_percent_text(pause_music_value, settings.music_volume)


func _set_sfx_volume(value: float) -> void:
	if settings == null:
		return
	settings.set_sfx_volume(value)
	_set_percent_text(pause_sfx_value, settings.sfx_volume)


func _set_fullscreen(enabled: bool) -> void:
	if settings == null:
		return
	settings.set_fullscreen(enabled)
	_sync_pause_display_controls()


func _set_vsync_enabled(enabled: bool) -> void:
	if settings != null:
		settings.set_vsync_enabled(enabled)


func _set_resolution_index(index: int) -> void:
	if settings == null:
		return
	settings.set_resolution_index(index)
	_sync_pause_display_controls()


func _reset_pause_settings() -> void:
	if settings == null:
		return
	settings.reset_to_defaults()
	_sync_settings_controls()


func _sync_settings_controls() -> void:
	if settings == null:
		return
	if pause_master_slider != null:
		pause_master_slider.set_value_no_signal(settings.master_volume)
	if pause_music_slider != null:
		pause_music_slider.set_value_no_signal(settings.music_volume)
	if pause_sfx_slider != null:
		pause_sfx_slider.set_value_no_signal(settings.sfx_volume)
	_sync_pause_display_controls()
	if pause_music_slider != null:
		pause_music_slider.editable = settings.has_bus(SettingsRepository2D.MUSIC_BUS)
	if pause_sfx_slider != null:
		pause_sfx_slider.editable = settings.has_bus(SettingsRepository2D.SFX_BUS)
	_set_percent_text(pause_master_value, settings.master_volume)
	_set_percent_text(pause_music_value, settings.music_volume)
	_set_percent_text(pause_sfx_value, settings.sfx_volume)


func _sync_pause_display_controls() -> void:
	if settings == null:
		return
	if pause_resolution_options != null:
		if pause_resolution_options.get_item_count() == 0:
			_populate_pause_resolution_options()
		pause_resolution_options.select(settings.get_resolution_index())
		pause_resolution_options.disabled = settings.fullscreen
	if pause_fullscreen_toggle != null:
		pause_fullscreen_toggle.set_pressed_no_signal(settings.fullscreen)
	if pause_vsync_toggle != null:
		pause_vsync_toggle.set_pressed_no_signal(settings.vsync_enabled)


func _populate_pause_resolution_options() -> void:
	if settings == null or pause_resolution_options == null:
		return
	pause_resolution_options.clear()
	var options := settings.get_resolution_options()
	for i in range(options.size()):
		pause_resolution_options.add_item(settings.get_resolution_label(i), i)


func _set_percent_text(label: Label, value: float) -> void:
	if label != null:
		label.text = _ui(&"percent_format") % int(round(clampf(value, 0.0, 1.0) * 100.0))


func _set_progress(progress: ProgressBar, value: float) -> void:
	if progress != null:
		progress.value = clampf(value, 0.0, 100.0)


func _set_needle(needle: Control, ratio: float) -> void:
	if needle != null:
		needle.rotation = lerpf(needle_min_rotation, needle_max_rotation, clampf(ratio, 0.0, 1.0))


func _set_hearts(lives: int, max_lives: int) -> void:
	_set_heart(heart_1_empty, heart_1_full, lives, max_lives, 1)
	_set_heart(heart_2_empty, heart_2_full, lives, max_lives, 2)
	_set_heart(heart_3_empty, heart_3_full, lives, max_lives, 3)


func _set_heart(empty: TextureRect, full: TextureRect, lives: int, max_lives: int, index: int) -> void:
	var available := index <= max_lives
	if empty != null:
		empty.visible = available and lives < index
	if full != null:
		full.visible = available and lives >= index


func _ratio(value: float, max_value: float) -> float:
	return clampf(value / maxf(1.0, max_value), 0.0, 1.0)


func _cooldown_ready_ratio(state: Dictionary, prefix: String) -> float:
	var total := maxf(0.01, float(state.get(prefix + "_total", 1.0)))
	return 1.0 - clampf(float(state.get(prefix + "_cd", 0.0)) / total, 0.0, 1.0)


func _cooldown_ready_ratio_values(remaining: float, total: float) -> float:
	return 1.0 - clampf(maxf(0.0, remaining) / maxf(0.01, total), 0.0, 1.0)


func _update_player_cooldowns(state: Dictionary, snap_cd: float, snap_total: float, burst_cd: float, burst_total: float) -> void:
	if player_cooldown_root == null:
		return
	var message := String(state.get("message", ""))
	var enabled := bool(state.get("player_visible", false)) and message != "PAUSED" and message != "GAME OVER" and message != "RUN ENDING"
	player_cooldown_root.visible = enabled
	var world_position = state.get("player_world_position", Vector2.ZERO)
	var screen_position := _world_to_screen(world_position if world_position is Vector2 else Vector2.ZERO)
	_set_player_cooldown_ring(snap_player_cooldown, snap_cd, snap_total, screen_position, enabled)
	_set_player_cooldown_ring(burst_player_cooldown, burst_cd, burst_total, screen_position, enabled)


func _set_player_cooldown_ring(ring: Control, remaining: float, total: float, screen_position: Vector2, enabled: bool) -> void:
	if ring == null:
		return
	if ring.has_method("set_cooldown"):
		ring.call("set_cooldown", remaining, total, screen_position, enabled)
	else:
		ring.visible = enabled and remaining > 0.01


func _world_to_screen(world_position: Vector2) -> Vector2:
	var viewport := get_viewport()
	if viewport == null:
		return world_position
	return viewport.get_canvas_transform() * world_position


func _apply_static_texts() -> void:
	for binding in TEXT_BINDINGS:
		var node := get_node_or_null(NodePath(String(binding[0])))
		if node == null:
			continue
		var text := _ui(StringName(String(binding[1])), "")
		if text != "" and "text" in node:
			node.text = text


func _hide_gameplay_coin_ui() -> void:
	for node in [coin_cluster, pause_coin_title, pause_coin_value]:
		if node != null:
			node.hide()


func _ui(property: StringName, fallback := "") -> String:
	if ui_text != null:
		var value = ui_text.get(property)
		if value != null and String(value) != "":
			return String(value)
	return fallback


func _release_ui_focus() -> void:
	get_viewport().gui_release_focus()


func _fever_remaining(state: Dictionary) -> float:
	if not bool(state.get("fever", false)):
		return 0.0
	var duration := maxf(0.01, float(state.get("fever_min_duration", 1.0)))
	return maxf(0.0, duration - float(state.get("fever_elapsed", 0.0)))


func _fever_ratio(state: Dictionary) -> float:
	if not bool(state.get("fever", false)):
		return 0.0
	var duration := maxf(0.01, float(state.get("fever_min_duration", 1.0)))
	return clampf(_fever_remaining(state) / duration, 0.0, 1.0)


func _dictionary(value) -> Dictionary:
	return value if value is Dictionary else {}


func _on_pause_resume_pressed() -> void:
	pause_resume_requested.emit()


func _on_pause_restart_pressed() -> void:
	pause_restart_requested.emit()


func _on_pause_title_pressed() -> void:
	pause_title_requested.emit()


func _on_pause_base_pressed() -> void:
	pause_base_requested.emit()
