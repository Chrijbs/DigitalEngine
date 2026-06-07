class_name CheatPanel2D
extends CanvasLayer

signal burst_requested()
signal score_requested(amount: float)
signal time_requested(amount: float)
signal coins_requested(amount: int)
signal energy_requested()
signal heal_requested()
signal upgrade_requested()
signal god_requested()

@export var root_path: NodePath = ^"Root"
@export var burst_button_path: NodePath = ^"Root/Panel/VBox/BurstButton"
@export var score_button_path: NodePath = ^"Root/Panel/VBox/ScoreButton"
@export var time_button_path: NodePath = ^"Root/Panel/VBox/TimeButton"
@export var coins_button_path: NodePath = ^"Root/Panel/VBox/CoinsButton"
@export var energy_button_path: NodePath = ^"Root/Panel/VBox/EnergyButton"
@export var heal_button_path: NodePath = ^"Root/Panel/VBox/HealButton"
@export var upgrade_button_path: NodePath = ^"Root/Panel/VBox/UpgradeButton"
@export var god_button_path: NodePath = ^"Root/Panel/VBox/GodButton"
@export var score_cheat_amount := 10000.0
@export var time_cheat_amount := 30.0
@export var coins_cheat_amount := 500

@onready var root: Control = get_node(root_path) as Control
@onready var burst_button: Button = get_node(burst_button_path) as Button
@onready var score_button: Button = get_node(score_button_path) as Button
@onready var time_button: Button = get_node(time_button_path) as Button
@onready var coins_button: Button = get_node(coins_button_path) as Button
@onready var energy_button: Button = get_node(energy_button_path) as Button
@onready var heal_button: Button = get_node(heal_button_path) as Button
@onready var upgrade_button: Button = get_node(upgrade_button_path) as Button
@onready var god_button: Button = get_node(god_button_path) as Button


func _ready() -> void:
	root.visible = false
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.focus_mode = Control.FOCUS_NONE
	burst_button.focus_mode = Control.FOCUS_NONE
	score_button.focus_mode = Control.FOCUS_NONE
	time_button.focus_mode = Control.FOCUS_NONE
	coins_button.focus_mode = Control.FOCUS_NONE
	energy_button.focus_mode = Control.FOCUS_NONE
	heal_button.focus_mode = Control.FOCUS_NONE
	upgrade_button.focus_mode = Control.FOCUS_NONE
	god_button.focus_mode = Control.FOCUS_NONE
	burst_button.pressed.connect(func(): burst_requested.emit())
	score_button.pressed.connect(func(): score_requested.emit(score_cheat_amount))
	time_button.pressed.connect(func(): time_requested.emit(time_cheat_amount))
	coins_button.pressed.connect(func(): coins_requested.emit(coins_cheat_amount))
	energy_button.pressed.connect(func(): energy_requested.emit())
	heal_button.pressed.connect(func(): heal_requested.emit())
	upgrade_button.pressed.connect(func(): upgrade_requested.emit())
	god_button.pressed.connect(func(): god_requested.emit())


func toggle() -> void:
	root.visible = not root.visible
