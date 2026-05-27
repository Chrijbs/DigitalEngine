extends Node

const SETTINGS_PATH := "user://settings.cfg"
const DESIGN_RESOLUTION := Vector2i(1920, 1080)

var master_volume := 0.8:
	set(val):
		master_volume = clampf(val, 0.0, 1.0)
		apply_audio_settings()
var music_volume := 0.8:
	set(val):
		music_volume = clampf(val, 0.0, 1.0)
		apply_audio_settings()
var sfx_volume := 0.8:
	set(val):
		sfx_volume = clampf(val, 0.0, 1.0)
		apply_audio_settings()

var fullscreen := false:
	set(val):
		fullscreen = val
		apply_display_settings()

var screen_shake_scale := 1.0:
	set(val):
		screen_shake_scale = clampf(val, 0.0, 2.0)

func _ready() -> void:
	load_settings()
	apply_settings()

func load_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load(SETTINGS_PATH)
	if err != OK:
		return
	
	master_volume = float(config.get_value("audio", "master", master_volume))
	music_volume = float(config.get_value("audio", "music", music_volume))
	sfx_volume = float(config.get_value("audio", "sfx", sfx_volume))
	fullscreen = bool(config.get_value("display", "fullscreen", fullscreen))
	screen_shake_scale = float(config.get_value("gameplay", "screen_shake_scale", screen_shake_scale))

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("gameplay", "screen_shake_scale", screen_shake_scale)
	config.save(SETTINGS_PATH)

func apply_settings() -> void:
	apply_audio_settings()
	apply_display_settings()

func apply_audio_settings() -> void:
	_set_bus_volume_db("Master", master_volume)
	_set_bus_volume_db("Music", music_volume)
	_set_bus_volume_db("SFX", sfx_volume)

func apply_display_settings() -> void:
	if Engine.is_editor_hint():
		return
	var window := get_window()
	if window != null:
		window.content_scale_size = DESIGN_RESOLUTION
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var mode := DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)

func _set_bus_volume_db(bus_name: String, linear_val: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		return
	
	if linear_val <= 0.0001:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		var db := linear_to_db(linear_val)
		AudioServer.set_bus_volume_db(bus_index, db)
