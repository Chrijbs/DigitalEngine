class_name SettingsScreen2D
extends Control

@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"
@export var ui_text: Resource = preload("res://data/ui/settings_ui_text_default.tres")

@onready var settings: SettingsRepository2D = $SettingsRepository
@onready var master_slider: HSlider = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MasterRow/MasterSlider
@onready var master_value: Label = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MasterRow/MasterValue
@onready var music_slider: HSlider = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MusicRow/MusicSlider
@onready var music_value: Label = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/MusicRow/MusicValue
@onready var sfx_slider: HSlider = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/SfxRow/SfxSlider
@onready var sfx_value: Label = $SafeArea/Center/Panel/Margin/VBox/AudioPanel/Margin/VBox/SfxRow/SfxValue
@onready var fullscreen_toggle: CheckButton = $SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/FullscreenToggle
@onready var vsync_toggle: CheckButton = $SafeArea/Center/Panel/Margin/VBox/DisplayPanel/Margin/VBox/VsyncToggle
@onready var reset_button: Button = $SafeArea/Center/Panel/Margin/VBox/ButtonRow/ResetButton
@onready var back_button: Button = $SafeArea/Center/Panel/Margin/VBox/ButtonRow/BackButton


func _ready() -> void:
	settings.load_state()
	settings.apply()
	_sync_controls()
	master_slider.value_changed.connect(_set_master_volume)
	music_slider.value_changed.connect(_set_music_volume)
	sfx_slider.value_changed.connect(_set_sfx_volume)
	fullscreen_toggle.toggled.connect(settings.set_fullscreen)
	vsync_toggle.toggled.connect(settings.set_vsync_enabled)
	reset_button.pressed.connect(_reset_to_defaults)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file(title_scene_path))
	back_button.grab_focus()


func _set_master_volume(value: float) -> void:
	settings.set_master_volume(value)
	_set_percent_text(master_value, settings.master_volume)


func _set_music_volume(value: float) -> void:
	settings.set_music_volume(value)
	_set_percent_text(music_value, settings.music_volume)


func _set_sfx_volume(value: float) -> void:
	settings.set_sfx_volume(value)
	_set_percent_text(sfx_value, settings.sfx_volume)


func _reset_to_defaults() -> void:
	settings.reset_to_defaults()
	_sync_controls()


func _sync_controls() -> void:
	master_slider.set_value_no_signal(settings.master_volume)
	music_slider.set_value_no_signal(settings.music_volume)
	sfx_slider.set_value_no_signal(settings.sfx_volume)
	fullscreen_toggle.set_pressed_no_signal(settings.fullscreen)
	vsync_toggle.set_pressed_no_signal(settings.vsync_enabled)
	_set_percent_text(master_value, settings.master_volume)
	_set_percent_text(music_value, settings.music_volume)
	_set_percent_text(sfx_value, settings.sfx_volume)
	music_slider.editable = settings.has_bus(SettingsRepository2D.MUSIC_BUS)
	sfx_slider.editable = settings.has_bus(SettingsRepository2D.SFX_BUS)
	if not music_slider.editable:
		music_value.text = _ui(&"unavailable_bus_text")
	if not sfx_slider.editable:
		sfx_value.text = _ui(&"unavailable_bus_text")


func _set_percent_text(label: Label, value: float) -> void:
	label.text = _ui(&"percent_format") % int(round(clampf(value, 0.0, 1.0) * 100.0))


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)
