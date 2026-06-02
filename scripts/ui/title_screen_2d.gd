class_name TitleScreen2D
extends Control

const SaveSlotManager2D := preload("res://scripts/meta/save_slot_manager_2d.gd")

@export_file("*.tscn") var main_scene_path := "res://scenes/meta/base_hub_2d.tscn"
@export_file("*.tscn") var save_slot_scene_path := "res://scenes/ui/save_slot_screen_2d.tscn"
@export_file("*.tscn") var settings_scene_path := "res://scenes/ui/settings_screen_2d.tscn"

@export var settings_repository_path: NodePath = ^"SettingsRepository"
@export var start_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/StartButton"
@export var continue_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/ContinueButton"
@export var settings_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/SettingsButton"
@export var quit_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/QuitButton"

@onready var settings_repository: SettingsRepository2D = get_node_or_null(settings_repository_path) as SettingsRepository2D
@onready var start_button: Button = get_node(start_button_path) as Button
@onready var continue_button: Button = get_node(continue_button_path) as Button
@onready var settings_button: Button = get_node(settings_button_path) as Button
@onready var quit_button: Button = get_node(quit_button_path) as Button


func _ready() -> void:
	if settings_repository != null:
		settings_repository.load_state()
		settings_repository.apply()
	start_button.text = "开始新存档"
	continue_button.text = "继续游戏"
	continue_button.disabled = not SaveSlotManager2D.any_slot_exists()
	start_button.pressed.connect(_start_new_save)
	continue_button.pressed.connect(_continue_game)
	settings_button.pressed.connect(_open_settings)
	quit_button.pressed.connect(func(): get_tree().quit())
	start_button.grab_focus()


func _start_new_save() -> void:
	SaveSlotManager2D.set_slot_screen_mode(SaveSlotManager2D.MODE_NEW)
	get_tree().change_scene_to_file(save_slot_scene_path)


func _continue_game() -> void:
	SaveSlotManager2D.set_slot_screen_mode(SaveSlotManager2D.MODE_CONTINUE)
	get_tree().change_scene_to_file(save_slot_scene_path)


func _open_settings() -> void:
	get_tree().change_scene_to_file(settings_scene_path)
