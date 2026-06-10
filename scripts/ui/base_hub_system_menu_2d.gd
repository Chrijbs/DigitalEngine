class_name BaseHubSystemMenu2D
extends CanvasLayer

signal resume_requested()
signal title_requested()
signal closed()

@export var ui_text: Resource = preload("res://data/ui/base_hub_system_menu_ui_text_default.tres")
@export var shared_ui_text: Resource = preload("res://data/ui/hud_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

const HUB_TEXT_BINDINGS := [
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/Title", "title"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/Subtitle", "subtitle"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowTop/ResumeButton", "continue_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/SettingsButton", "settings_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/ButtonRowBottom/TitleButton", "title_button_text"],
	["PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel/SettingsButtonRow/BackButton", "back_button_text"],
]

const SHARED_TEXT_BINDINGS := [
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
]

@onready var settings: SettingsRepository2D = get_node_or_null("SettingsRepository") as SettingsRepository2D
@onready var pause_screen: Control = get_node_or_null("PauseScreen") as Control
@onready var pause_backdrop: Control = get_node_or_null("PauseScreen/RightBlur") as Control
@onready var pause_side_panel: Control = get_node_or_null("PauseScreen/PauseCenter") as Control
@onready var pause_subtitle: Control = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/Subtitle") as Control
@onready var pause_stats_grid: Control = get_node_or_null("PauseScreen/PauseCenter/PausePanel/Margin/VBox/StatsGrid") as Control
@onready var pause_mission_panel: Control = get_node_or_null("PauseScreen/MissionPanel") as Control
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

var _closing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_apply_static_texts()
	_prepare_menu_variant()
	if settings != null:
		settings.load_state()
		settings.apply()
		_populate_resolution_options()
		_sync_settings_controls()
	_connect_buttons()
	_connect_settings_controls()
	_wire_menu_motion()


func open() -> void:
	if pause_screen == null:
		return
	if visible and not _closing:
		return
	_closing = false
	visible = true
	pause_screen.show()
	_show_main(false)
	if pause_backdrop != null:
		MenuMotion.backdrop_in(self, pause_backdrop, menu_motion_config)
	if pause_side_panel != null:
		MenuMotion.side_panel_in(self, pause_side_panel, menu_motion_config)
	call_deferred("_focus_continue")


func close() -> void:
	if not is_open() or _closing:
		return
	_closing = true
	if pause_settings_panel != null:
		pause_settings_panel.hide()
	_set_main_visible(true)
	if pause_backdrop != null:
		MenuMotion.backdrop_out(self, pause_backdrop, menu_motion_config)
	if pause_side_panel != null:
		MenuMotion.side_panel_out(self, pause_side_panel, menu_motion_config, Callable(self, "_finish_close"))
	else:
		_finish_close()


func is_open() -> bool:
	return visible


func _finish_close() -> void:
	_closing = false
	if pause_mission_panel != null:
		pause_mission_panel.hide()
	if pause_screen != null:
		pause_screen.hide()
	visible = false
	closed.emit()


func _prepare_menu_variant() -> void:
	if pause_screen != null:
		pause_screen.hide()
	if pause_backdrop != null:
		pause_backdrop.hide()
	if pause_stats_grid != null:
		pause_stats_grid.hide()
	if pause_mission_panel != null:
		pause_mission_panel.hide()
	if pause_restart_button != null:
		pause_restart_button.hide()
	if pause_base_button != null:
		pause_base_button.hide()
	if pause_settings_panel != null:
		pause_settings_panel.hide()


func _connect_buttons() -> void:
	if pause_resume_button != null:
		pause_resume_button.pressed.connect(_on_resume_pressed)
	if pause_title_button != null:
		pause_title_button.pressed.connect(_on_title_pressed)
	if pause_settings_button != null:
		pause_settings_button.pressed.connect(_open_settings)


func _connect_settings_controls() -> void:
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
		pause_reset_settings_button.pressed.connect(_reset_settings)
	if pause_back_settings_button != null:
		pause_back_settings_button.pressed.connect(_show_main)


func _wire_menu_motion() -> void:
	for button in [
		pause_resume_button,
		pause_title_button,
		pause_settings_button,
		pause_resolution_options,
		pause_reset_settings_button,
		pause_back_settings_button,
	]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func _open_settings() -> void:
	if pause_settings_panel == null:
		return
	_sync_settings_controls()
	_set_main_visible(false)
	pause_settings_panel.show()
	MenuMotion.content_switch(self, pause_settings_panel, menu_motion_config)
	call_deferred("_focus_settings_back")


func _show_main(grab := true) -> void:
	_set_main_visible(true)
	if pause_settings_panel != null:
		pause_settings_panel.hide()
	if grab and pause_side_panel != null:
		MenuMotion.content_switch(self, pause_side_panel, menu_motion_config)
	call_deferred("_focus_continue")


func _set_main_visible(visible_flag: bool) -> void:
	for node in [pause_subtitle, pause_button_row_top, pause_button_row_bottom]:
		if node != null:
			node.visible = visible_flag
	if pause_stats_grid != null:
		pause_stats_grid.hide()
	if pause_restart_button != null:
		pause_restart_button.hide()
	if pause_base_button != null:
		pause_base_button.hide()


func _on_resume_pressed() -> void:
	resume_requested.emit()
	close()


func _on_title_pressed() -> void:
	title_requested.emit()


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
	_sync_display_controls()


func _set_vsync_enabled(enabled: bool) -> void:
	if settings != null:
		settings.set_vsync_enabled(enabled)


func _set_resolution_index(index: int) -> void:
	if settings == null:
		return
	settings.set_resolution_index(index)
	_sync_display_controls()


func _reset_settings() -> void:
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
	_sync_display_controls()
	if pause_music_slider != null:
		pause_music_slider.editable = settings.has_bus(SettingsRepository2D.MUSIC_BUS)
	if pause_sfx_slider != null:
		pause_sfx_slider.editable = settings.has_bus(SettingsRepository2D.SFX_BUS)
	_set_percent_text(pause_master_value, settings.master_volume)
	_set_percent_text(pause_music_value, settings.music_volume)
	_set_percent_text(pause_sfx_value, settings.sfx_volume)


func _sync_display_controls() -> void:
	if settings == null:
		return
	if pause_resolution_options != null:
		if pause_resolution_options.get_item_count() == 0:
			_populate_resolution_options()
		pause_resolution_options.select(settings.get_resolution_index())
		pause_resolution_options.disabled = settings.fullscreen
	if pause_fullscreen_toggle != null:
		pause_fullscreen_toggle.set_pressed_no_signal(settings.fullscreen)
	if pause_vsync_toggle != null:
		pause_vsync_toggle.set_pressed_no_signal(settings.vsync_enabled)


func _populate_resolution_options() -> void:
	if settings == null or pause_resolution_options == null:
		return
	pause_resolution_options.clear()
	var options := settings.get_resolution_options()
	for i in range(options.size()):
		pause_resolution_options.add_item(settings.get_resolution_label(i), i)


func _set_percent_text(label: Label, value: float) -> void:
	if label != null:
		label.text = _shared_text(&"percent_format", "%d%%") % int(round(clampf(value, 0.0, 1.0) * 100.0))


func _apply_static_texts() -> void:
	for binding in HUB_TEXT_BINDINGS:
		_set_node_text(String(binding[0]), _hub_text(StringName(binding[1])))
	for binding in SHARED_TEXT_BINDINGS:
		_set_node_text(String(binding[0]), _shared_text(StringName(binding[1])))


func _set_node_text(path: String, value: String) -> void:
	var node := get_node_or_null(path)
	if node == null or value == "":
		return
	if node is Label:
		(node as Label).text = value
	elif node is Button:
		(node as Button).text = value
	elif node is CheckButton:
		(node as CheckButton).text = value


func _hub_text(property: StringName) -> String:
	var value := _resource_text(ui_text, property)
	if value != "":
		return value
	return _shared_text(property)


func _shared_text(property: StringName, fallback := "") -> String:
	var value := _resource_text(shared_ui_text, property)
	return value if value != "" else fallback


func _resource_text(resource: Resource, property: StringName) -> String:
	if resource == null:
		return ""
	var value = resource.get(property)
	return String(value) if value != null else ""


func _focus_continue() -> void:
	if visible and pause_resume_button != null and pause_resume_button.visible:
		pause_resume_button.grab_focus()


func _focus_settings_back() -> void:
	if visible and pause_back_settings_button != null and pause_back_settings_button.visible:
		pause_back_settings_button.grab_focus()

