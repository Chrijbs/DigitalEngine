class_name RunSummary2D
extends Control

signal restart_requested()
signal title_requested()

@export var score_label_path: NodePath = ^"Center/Panel/VBox/ScoreValue"
@export var coins_label_path: NodePath = ^"Center/Panel/VBox/CoinsValue"
@export var restart_button_path: NodePath = ^"Center/Panel/VBox/ButtonRow/RestartButton"
@export var title_button_path: NodePath = ^"Center/Panel/VBox/ButtonRow/TitleButton"

@onready var score_label: Label = get_node(score_label_path) as Label
@onready var coins_label: Label = get_node(coins_label_path) as Label
@onready var restart_button: Button = get_node(restart_button_path) as Button
@onready var title_button: Button = get_node(title_button_path) as Button


func _ready() -> void:
	hide()
	restart_button.pressed.connect(func(): restart_requested.emit())
	title_button.pressed.connect(func(): title_requested.emit())


func open(score: float, coins: int) -> void:
	score_label.text = "Score %06d" % int(score)
	coins_label.text = "Coins %05d" % coins
	show()
	restart_button.grab_focus()
