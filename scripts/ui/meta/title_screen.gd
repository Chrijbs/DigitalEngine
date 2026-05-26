extends Control
class_name TitleScreen

@onready var start_button: Button = $Background/CenterPanel/MarginContainer/VBoxContainer/StartButton
@onready var load_button: Button = $Background/CenterPanel/MarginContainer/VBoxContainer/LoadButton
@onready var settings_button: Button = $Background/CenterPanel/MarginContainer/VBoxContainer/SettingsButton
@onready var quit_button: Button = $Background/CenterPanel/MarginContainer/VBoxContainer/QuitButton

var _sub_scenes: Dictionary = {}


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	load_button.pressed.connect(_on_load_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()


func _instantiate_subscene(scene_key: String, scene_path: String) -> Control:
	if _sub_scenes.has(scene_key):
		return _sub_scenes[scene_key]

	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("TitleScreen: Failed to load %s" % scene_path)
		return null

	var instance := packed.instantiate()
	instance.hide()
	add_child(instance)
	_sub_scenes[scene_key] = instance
	return instance


func _get_confirm_dialog() -> ConfirmDialog:
	var dlg := _instantiate_subscene("confirm", "res://scenes/ui/meta/confirm_dialog.tscn")
	return dlg as ConfirmDialog if dlg != null else null


func _get_save_load_screen() -> SaveLoadScreen:
	var sl := _instantiate_subscene("saveload", "res://scenes/ui/meta/save_load_screen.tscn")
	return sl as SaveLoadScreen if sl != null else null


func _get_settings_screen() -> SettingsScreen:
	var ss := _instantiate_subscene("settings", "res://scenes/ui/meta/settings_screen.tscn")
	return ss as SettingsScreen if ss != null else null


func _on_start_pressed() -> void:
	var dlg := _get_confirm_dialog()
	if dlg == null:
		_start_new_game()
		return
	if dlg.confirmed.is_connected(_on_start_confirmed):
		dlg.confirmed.disconnect(_on_start_confirmed)
	dlg.confirmed.connect(_on_start_confirmed, CONNECT_ONE_SHOT)
	if dlg.cancelled.is_connected(_on_dialog_cancelled):
		dlg.cancelled.disconnect(_on_dialog_cancelled)
	dlg.cancelled.connect(_on_dialog_cancelled, CONNECT_ONE_SHOT)
	dlg.open()


func _on_dialog_cancelled() -> void:
	var dlg := _get_confirm_dialog()
	if dlg != null:
		dlg.close()
	start_button.grab_focus()


func _on_start_confirmed() -> void:
	var dlg := _get_confirm_dialog()
	if dlg != null:
		dlg.close()
	_start_new_game()

func _start_new_game() -> void:
	var prog := get_node_or_null("/root/Progression")
	if prog != null:
		prog.reset_state()
		prog.request_new_game_launch()

	var sl := _get_save_load_screen()
	if sl != null:
		sl.save_to_slot()

	_start_game()


func _on_load_pressed() -> void:
	var sl := _get_save_load_screen()
	if sl == null:
		return
	if sl.load_confirmed.is_connected(_on_load_confirmed):
		sl.load_confirmed.disconnect(_on_load_confirmed)
	sl.load_confirmed.connect(_on_load_confirmed, CONNECT_ONE_SHOT)
	if sl.back_requested.is_connected(_on_load_back):
		sl.back_requested.disconnect(_on_load_back)
	sl.back_requested.connect(_on_load_back, CONNECT_ONE_SHOT)
	sl.open()


func _on_load_back() -> void:
	var sl := _get_save_load_screen()
	if sl != null:
		sl.close()
	load_button.grab_focus()


func _on_load_confirmed() -> void:
	var sl := _get_save_load_screen()
	if sl != null:
		sl.close()
	var prog := get_node_or_null("/root/Progression")
	if prog != null:
		prog.request_load_game_launch()
	_start_game()


func _on_settings_pressed() -> void:
	var ss := _get_settings_screen()
	if ss == null:
		return
	if ss.back_requested.is_connected(_on_settings_back):
		ss.back_requested.disconnect(_on_settings_back)
	ss.back_requested.connect(_on_settings_back, CONNECT_ONE_SHOT)
	ss.open()


func _on_settings_back() -> void:
	var ss := _get_settings_screen()
	if ss != null:
		ss.close()
	settings_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _start_game() -> void:
	var err := get_tree().change_scene_to_file("res://scenes/main.tscn")
	if err != OK:
		push_error("TitleScreen: Failed to load main.tscn (error %d)" % err)
