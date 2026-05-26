extends Control
class_name SettingsScreen

signal back_requested()

const SaveManagerClass := preload("res://scripts/meta/save_manager.gd")

@onready var master_slider: HSlider = $DimPanel/Panel/Margin/VBox/AudioSection/MasterVolume/Slider
@onready var music_slider: HSlider = $DimPanel/Panel/Margin/VBox/AudioSection/MusicVolume/Slider
@onready var sfx_slider: HSlider = $DimPanel/Panel/Margin/VBox/AudioSection/SFXVolume/Slider
@onready var fullscreen_check: CheckBox = $DimPanel/Panel/Margin/VBox/DisplaySection/FullscreenRow/FullscreenCheck
@onready var shake_slider: HSlider = $DimPanel/Panel/Margin/VBox/GameplaySection/ShakeScale/Slider
@onready var back_button: Button = $DimPanel/Panel/Margin/VBox/Footer/BackButton

var _save_manager: Node


func _ready() -> void:
	_save_manager = _find_save_manager()
	back_button.pressed.connect(func() -> void:
		_save_settings()
		back_requested.emit()
	)
	_load_current_settings()
	_connect_signals()


func _find_save_manager() -> Node:
	var autoload := get_node_or_null("/root/SaveManager")
	if autoload != null:
		return autoload
	var sm := SaveManagerClass.new()
	add_child(sm)
	return sm


func _load_current_settings() -> void:
	if _save_manager == null:
		return
	master_slider.value = float(_save_manager.get("master_volume") if "master_volume" in _save_manager else 0.8) * 100.0
	music_slider.value = float(_save_manager.get("music_volume") if "music_volume" in _save_manager else 0.8) * 100.0
	sfx_slider.value = float(_save_manager.get("sfx_volume") if "sfx_volume" in _save_manager else 0.8) * 100.0
	fullscreen_check.button_pressed = bool(_save_manager.get("fullscreen") if "fullscreen" in _save_manager else false)
	shake_slider.value = float(_save_manager.get("screen_shake_scale") if "screen_shake_scale" in _save_manager else 1.0) * 100.0


func _connect_signals() -> void:
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	shake_slider.value_changed.connect(_on_shake_changed)


func _on_master_changed(value: float) -> void:
	if _save_manager != null:
		_save_manager.set("master_volume", value / 100.0)


func _on_music_changed(value: float) -> void:
	if _save_manager != null:
		_save_manager.set("music_volume", value / 100.0)


func _on_sfx_changed(value: float) -> void:
	if _save_manager != null:
		_save_manager.set("sfx_volume", value / 100.0)


func _on_fullscreen_toggled(toggled: bool) -> void:
	if _save_manager != null:
		_save_manager.set("fullscreen", toggled)


func _on_shake_changed(value: float) -> void:
	if _save_manager != null:
		_save_manager.set("screen_shake_scale", value / 100.0)


func _save_settings() -> void:
	if _save_manager != null and _save_manager.has_method("save_settings"):
		_save_manager.save_settings()


func open() -> void:
	_load_current_settings()
	show()
	back_button.grab_focus()


func close() -> void:
	hide()
