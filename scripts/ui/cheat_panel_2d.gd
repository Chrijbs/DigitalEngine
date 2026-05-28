class_name CheatPanel2D
extends CanvasLayer

signal burst_requested()
signal score_requested(amount: float)
signal god_requested()

@export var root_path: NodePath = ^"Root"
@export var burst_button_path: NodePath = ^"Root/Panel/VBox/BurstButton"
@export var score_button_path: NodePath = ^"Root/Panel/VBox/ScoreButton"
@export var god_button_path: NodePath = ^"Root/Panel/VBox/GodButton"
@export var score_cheat_amount := 10000.0

@onready var root: Control = get_node(root_path) as Control
@onready var burst_button: Button = get_node(burst_button_path) as Button
@onready var score_button: Button = get_node(score_button_path) as Button
@onready var god_button: Button = get_node(god_button_path) as Button


func _ready() -> void:
	root.visible = false
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.focus_mode = Control.FOCUS_NONE
	burst_button.focus_mode = Control.FOCUS_NONE
	score_button.focus_mode = Control.FOCUS_NONE
	god_button.focus_mode = Control.FOCUS_NONE
	burst_button.pressed.connect(func(): burst_requested.emit())
	score_button.pressed.connect(func(): score_requested.emit(score_cheat_amount))
	god_button.pressed.connect(func(): god_requested.emit())


func toggle() -> void:
	root.visible = not root.visible
