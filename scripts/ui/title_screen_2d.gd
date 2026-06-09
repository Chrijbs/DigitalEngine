class_name TitleScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

@export_file("*.tscn") var main_scene_path := "res://scenes/ui/preparation_screen_2d.tscn"
@export_file("*.tscn") var save_slot_scene_path := "res://scenes/ui/save_slot_screen_2d.tscn"
@export_file("*.tscn") var settings_scene_path := "res://scenes/ui/settings_screen_2d.tscn"
@export var ui_text: Resource = preload("res://data/ui/title_screen_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")

@export var settings_repository_path: NodePath = ^"SettingsRepository"
@export var copy_block_path: NodePath = ^"SafeArea/Layout/MainRow/CopyBlock"
@export var menu_panel_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel"
@export var start_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/StartButton"
@export var continue_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/ContinueButton"
@export var settings_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/SettingsButton"
@export var quit_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/QuitButton"

@onready var settings_repository: SettingsRepository2D = get_node_or_null(settings_repository_path) as SettingsRepository2D
@onready var copy_block: Control = get_node_or_null(copy_block_path) as Control
@onready var menu_panel: Control = get_node_or_null(menu_panel_path) as Control
@onready var start_button: Button = get_node(start_button_path) as Button
@onready var continue_button: Button = get_node(continue_button_path) as Button
@onready var settings_button: Button = get_node(settings_button_path) as Button
@onready var quit_button: Button = get_node(quit_button_path) as Button

const TEXT_BINDINGS := [
	["SafeArea/Layout/Header/ProjectLabel", "project_label"],
	["SafeArea/Layout/Header/VersionLabel", "version_label"],
	["SafeArea/Layout/MainRow/CopyBlock/TitleLabel", "title_text"],
	["SafeArea/Layout/MainRow/CopyBlock/SubtitleLabel", "subtitle_text"],
	["SafeArea/Layout/MainRow/MenuPanel/VBox/MenuTitle", "menu_title"],
	["SafeArea/Layout/MainRow/MenuPanel/VBox/StartButton", "start_button_text"],
	["SafeArea/Layout/MainRow/MenuPanel/VBox/ContinueButton", "continue_button_text"],
	["SafeArea/Layout/MainRow/MenuPanel/VBox/SettingsButton", "settings_button_text"],
	["SafeArea/Layout/MainRow/MenuPanel/VBox/QuitButton", "quit_button_text"],
]


func _ready() -> void:
	_apply_static_texts()
	if settings_repository != null:
		settings_repository.load_state()
		settings_repository.apply()
	continue_button.disabled = not SaveSlotManager2D.any_slot_exists()
	start_button.pressed.connect(_start_new_save)
	continue_button.pressed.connect(_continue_game)
	settings_button.pressed.connect(_open_settings)
	quit_button.pressed.connect(func(): get_tree().quit())
	_wire_motion()
	call_deferred("_play_entry_motion")
	call_deferred("_release_ui_focus")


func _start_new_save() -> void:
	SaveSlotManager2D.set_slot_screen_mode(SaveSlotManager2D.MODE_NEW)
	get_tree().change_scene_to_file(save_slot_scene_path)


func _continue_game() -> void:
	SaveSlotManager2D.set_slot_screen_mode(SaveSlotManager2D.MODE_CONTINUE)
	get_tree().change_scene_to_file(save_slot_scene_path)


func _open_settings() -> void:
	get_tree().change_scene_to_file(settings_scene_path)


func _apply_static_texts() -> void:
	for binding in TEXT_BINDINGS:
		var node := get_node_or_null(NodePath(String(binding[0])))
		if node == null:
			continue
		var text := _ui(StringName(String(binding[1])))
		if text != "" and "text" in node:
			node.text = text


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)


func _release_ui_focus() -> void:
	get_viewport().gui_release_focus()


func _wire_motion() -> void:
	for button in [start_button, continue_button, settings_button, quit_button]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func _play_entry_motion() -> void:
	MenuMotion.content_switch(self, copy_block, menu_motion_config)
	MenuMotion.panel_in(self, menu_panel, menu_motion_config)
	for i in range([start_button, continue_button, settings_button, quit_button].size()):
		MenuMotion.row_enter(self, [start_button, continue_button, settings_button, quit_button][i], menu_motion_config, i)
