class_name SettingsRepository2D
extends Node

signal changed()

const SETTINGS_PATH := "user://settings.cfg"
const SECTION_AUDIO := "audio"
const SECTION_DISPLAY := "display"
const MASTER_BUS := "Master"
const MUSIC_BUS := "Music"
const SFX_BUS := "SFX"
const DEFAULT_RESOLUTION := Vector2i(1920, 1080)
const RESOLUTION_OPTIONS := [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
]

@export_range(0.0, 1.0, 0.01) var master_volume := 1.0
@export_range(0.0, 1.0, 0.01) var music_volume := 1.0
@export_range(0.0, 1.0, 0.01) var sfx_volume := 1.0
@export var fullscreen := false
@export var vsync_enabled := true
@export var resolution_width := DEFAULT_RESOLUTION.x
@export var resolution_height := DEFAULT_RESOLUTION.y


func load_state() -> void:
	var config_file := ConfigFile.new()
	if config_file.load(SETTINGS_PATH) != OK:
		_apply_sanitized_values()
		return
	master_volume = _volume_from_config(config_file, SECTION_AUDIO, "master_volume", master_volume)
	music_volume = _volume_from_config(config_file, SECTION_AUDIO, "music_volume", music_volume)
	sfx_volume = _volume_from_config(config_file, SECTION_AUDIO, "sfx_volume", sfx_volume)
	fullscreen = bool(config_file.get_value(SECTION_DISPLAY, "fullscreen", fullscreen))
	vsync_enabled = bool(config_file.get_value(SECTION_DISPLAY, "vsync_enabled", vsync_enabled))
	resolution_width = int(config_file.get_value(SECTION_DISPLAY, "resolution_width", resolution_width))
	resolution_height = int(config_file.get_value(SECTION_DISPLAY, "resolution_height", resolution_height))
	_apply_sanitized_values()


func save_state() -> void:
	var config_file := ConfigFile.new()
	config_file.set_value(SECTION_AUDIO, "master_volume", master_volume)
	config_file.set_value(SECTION_AUDIO, "music_volume", music_volume)
	config_file.set_value(SECTION_AUDIO, "sfx_volume", sfx_volume)
	config_file.set_value(SECTION_DISPLAY, "fullscreen", fullscreen)
	config_file.set_value(SECTION_DISPLAY, "vsync_enabled", vsync_enabled)
	config_file.set_value(SECTION_DISPLAY, "resolution_width", resolution_width)
	config_file.set_value(SECTION_DISPLAY, "resolution_height", resolution_height)
	config_file.save(SETTINGS_PATH)
	changed.emit()


func apply() -> void:
	_apply_sanitized_values()
	_apply_bus_volume(MASTER_BUS, master_volume)
	_apply_bus_volume(MUSIC_BUS, music_volume)
	_apply_bus_volume(SFX_BUS, sfx_volume)
	_apply_display_mode()
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED
	)


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume(MASTER_BUS, master_volume)
	save_state()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume(MUSIC_BUS, music_volume)
	save_state()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume(SFX_BUS, sfx_volume)
	save_state()


func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	_apply_display_mode()
	save_state()


func set_vsync_enabled(enabled: bool) -> void:
	vsync_enabled = enabled
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED
	)
	save_state()


func set_resolution_index(index: int) -> void:
	var options := get_resolution_options()
	if index < 0 or index >= options.size():
		return
	set_resolution_size(options[index])


func set_resolution_size(size: Vector2i) -> void:
	resolution_width = size.x
	resolution_height = size.y
	_apply_sanitized_values()
	if not fullscreen:
		_apply_window_resolution()
	save_state()


func get_resolution_options() -> Array:
	return RESOLUTION_OPTIONS.duplicate()


func get_resolution_size() -> Vector2i:
	return Vector2i(resolution_width, resolution_height)


func get_resolution_index() -> int:
	var index := _resolution_index_for(get_resolution_size())
	return index if index >= 0 else _default_resolution_index()


func get_resolution_label(index: int) -> String:
	var options := get_resolution_options()
	if index < 0 or index >= options.size():
		return ""
	var size: Vector2i = options[index]
	return "%d x %d" % [size.x, size.y]


func reset_to_defaults() -> void:
	master_volume = 1.0
	music_volume = 1.0
	sfx_volume = 1.0
	fullscreen = false
	vsync_enabled = true
	resolution_width = DEFAULT_RESOLUTION.x
	resolution_height = DEFAULT_RESOLUTION.y
	apply()
	save_state()


func has_bus(bus_name: String) -> bool:
	return AudioServer.get_bus_index(bus_name) >= 0


func _apply_sanitized_values() -> void:
	master_volume = clampf(master_volume, 0.0, 1.0)
	music_volume = clampf(music_volume, 0.0, 1.0)
	sfx_volume = clampf(sfx_volume, 0.0, 1.0)
	if _resolution_index_for(get_resolution_size()) < 0:
		resolution_width = DEFAULT_RESOLUTION.x
		resolution_height = DEFAULT_RESOLUTION.y


func _apply_display_mode() -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	)
	if not fullscreen:
		_apply_window_resolution()


func _apply_window_resolution() -> void:
	var resolution := get_resolution_size()
	DisplayServer.window_set_size(resolution)
	var screen_size := DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	if screen_size.x > 0 and screen_size.y > 0:
		var centered_position := Vector2i(
			int(round(float(screen_size.x - resolution.x) * 0.5)),
			int(round(float(screen_size.y - resolution.y) * 0.5))
		)
		DisplayServer.window_set_position(centered_position)


func _resolution_index_for(size: Vector2i) -> int:
	for i in range(RESOLUTION_OPTIONS.size()):
		if RESOLUTION_OPTIONS[i] == size:
			return i
	return -1


func _default_resolution_index() -> int:
	var index := _resolution_index_for(DEFAULT_RESOLUTION)
	return maxi(0, index)


func _apply_bus_volume(bus_name: String, linear_value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	var volume := clampf(linear_value, 0.0, 1.0)
	AudioServer.set_bus_mute(bus_index, is_zero_approx(volume))
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, 0.0001)))


func _volume_from_config(config_file: ConfigFile, section: String, key: String, default_value: float) -> float:
	return clampf(float(config_file.get_value(section, key, default_value)), 0.0, 1.0)
