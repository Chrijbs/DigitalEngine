class_name TitleScreen2D
extends Control

@export_file("*.tscn") var main_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var module_scene_path := "res://scenes/ui/module_tree_2d.tscn"

@export var start_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/StartButton"
@export var module_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/ModuleButton"
@export var quit_button_path: NodePath = ^"SafeArea/Layout/MainRow/MenuPanel/VBox/QuitButton"

@onready var start_button: Button = get_node(start_button_path) as Button
@onready var module_button: Button = get_node(module_button_path) as Button
@onready var quit_button: Button = get_node(quit_button_path) as Button


func _ready() -> void:
	start_button.pressed.connect(_start_game)
	module_button.pressed.connect(_open_modules)
	quit_button.pressed.connect(func(): get_tree().quit())
	start_button.grab_focus()


func _start_game() -> void:
	get_tree().change_scene_to_file(main_scene_path)


func _open_modules() -> void:
	get_tree().change_scene_to_file(module_scene_path)
