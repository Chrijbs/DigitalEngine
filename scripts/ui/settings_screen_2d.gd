class_name SettingsScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"
@export var ui_text: Resource = preload("res://data/ui/settings_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")
@export var panel_path: NodePath = ^"SafeArea/Center/Panel"

const TEXT_BINDINGS := [
	["SafeArea/Center/Panel/Margin/VBox/Title", "screen_title"],
	["SafeArea/Center/Panel/Margin/VBox/Subtitle", "status_text"],
	["SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/Title", "audio_title"],
	["SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MasterRow/Label", "master_volume_label"],
	["SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MusicRow/Label", "music_volume_label"],
	["SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/SfxRow/Label", "sfx_volume_label"],
	["SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/Title", "display_title"],
	["SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/ResolutionRow/Label", "resolution_label"],
	["SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/FullscreenToggle", "fullscreen_text"],
	["SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/VsyncToggle", "vsync_text"],
	["SafeArea/Center/Panel/Margin/VBox/ButtonRow/ResetButton", "reset_button_text"],
	["SafeArea/Center/Panel/Margin/VBox/ButtonRow/BackButton", "back_button_text"],
]

@onready var settings: SettingsRepository2D = $SettingsRepository
@onready var panel: Control = get_node_or_null(panel_path) as Control
@onready var master_slider: HSlider = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MasterRow/MasterSlider
@onready var master_value: Label = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MasterRow/MasterValue
@onready var music_slider: HSlider = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MusicRow/MusicSlider
@onready var music_value: Label = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MusicRow/MusicValue
@onready var sfx_slider: HSlider = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/SfxRow/SfxSlider
@onready var sfx_value: Label = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/SfxRow/SfxValue
@onready var resolution_options: OptionButton = $SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/ResolutionRow/ResolutionOptions
@onready var fullscreen_toggle: CheckButton = $SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/FullscreenToggle
@onready var vsync_toggle: CheckButton = $SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/VsyncToggle
@onready var reset_button: Button = $SafeArea/Center/Panel/Margin/VBox/ButtonRow/ResetButton
@onready var back_button: Button = $SafeArea/Center/Panel/Margin/VBox/ButtonRow/BackButton


func _ready() -> void:
	_apply_static_texts()
	settings.load_state()
	settings.apply()
	_populate_resolution_options()
	_sync_controls()
	master_slider.value_changed.connect(_set_master_volume)
	music_slider.value_changed.connect(_set_music_volume)
	sfx_slider.value_changed.connect(_set_sfx_volume)
	resolution_options.item_selected.connect(_set_resolution_index)
	fullscreen_toggle.toggled.connect(_set_fullscreen)
	vsync_toggle.toggled.connect(settings.set_vsync_enabled)
	reset_button.pressed.connect(_reset_to_defaults)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file(title_scene_path))
	_wire_motion()
	call_deferred("_play_entry_motion")
	call_deferred("_release_ui_focus")


func _set_master_volume(value: float) -> void:
	settings.set_master_volume(value)
	_set_percent_text(master_value, settings.master_volume)


func _set_music_volume(value: float) -> void:
	settings.set_music_volume(value)
	_set_percent_text(music_value, settings.music_volume)


func _set_sfx_volume(value: float) -> void:
	settings.set_sfx_volume(value)
	_set_percent_text(sfx_value, settings.sfx_volume)


func _set_resolution_index(index: int) -> void:
	settings.set_resolution_index(index)
	_sync_display_controls()


func _set_fullscreen(enabled: bool) -> void:
	settings.set_fullscreen(enabled)
	_sync_display_controls()


func _reset_to_defaults() -> void:
	settings.reset_to_defaults()
	_sync_controls()
	MenuMotion.success_pulse(self, reset_button, menu_motion_config)


func _sync_controls() -> void:
	master_slider.set_value_no_signal(settings.master_volume)
	music_slider.set_value_no_signal(settings.music_volume)
	sfx_slider.set_value_no_signal(settings.sfx_volume)
	_sync_display_controls()
	_set_percent_text(master_value, settings.master_volume)
	_set_percent_text(music_value, settings.music_volume)
	_set_percent_text(sfx_value, settings.sfx_volume)
	music_slider.editable = settings.has_bus(SettingsRepository2D.MUSIC_BUS)
	sfx_slider.editable = settings.has_bus(SettingsRepository2D.SFX_BUS)
	if not music_slider.editable:
		music_value.text = _ui(&"unavailable_bus_text")
	if not sfx_slider.editable:
		sfx_value.text = _ui(&"unavailable_bus_text")


func _sync_display_controls() -> void:
	if resolution_options.get_item_count() == 0:
		_populate_resolution_options()
	resolution_options.select(settings.get_resolution_index())
	resolution_options.disabled = settings.fullscreen
	fullscreen_toggle.set_pressed_no_signal(settings.fullscreen)
	vsync_toggle.set_pressed_no_signal(settings.vsync_enabled)


func _populate_resolution_options() -> void:
	resolution_options.clear()
	var options := settings.get_resolution_options()
	for i in range(options.size()):
		resolution_options.add_item(settings.get_resolution_label(i), i)


func _set_percent_text(label: Label, value: float) -> void:
	label.text = _ui(&"percent_format") % int(round(clampf(value, 0.0, 1.0) * 100.0))


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)


func _release_ui_focus() -> void:
	get_viewport().gui_release_focus()


func _apply_static_texts() -> void:
	for binding in TEXT_BINDINGS:
		var node := get_node_or_null(NodePath(String(binding[0])))
		if node == null:
			continue
		var text := _ui(StringName(String(binding[1])))
		if text != "" and "text" in node:
			node.text = text


func _wire_motion() -> void:
	for button in [resolution_options, fullscreen_toggle, vsync_toggle, reset_button, back_button]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func _play_entry_motion() -> void:
	MenuMotion.panel_in(self, panel, menu_motion_config)
