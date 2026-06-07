class_name HubCheatPanel2D
extends CanvasLayer

signal mission_coins_requested(amount: int)
signal collector_coins_requested()
signal collector_cargo_requested()
signal loot_reveal_requested()
signal camera_focus_requested()
signal clear_fx_requested()

@export var root_path: NodePath = ^"Root"
@export var mission_coins_button_path: NodePath = ^"Root/Panel/Margin/VBox/MissionCoinsButton"
@export var collector_coins_button_path: NodePath = ^"Root/Panel/Margin/VBox/CollectorCoinsButton"
@export var collector_cargo_button_path: NodePath = ^"Root/Panel/Margin/VBox/CollectorCargoButton"
@export var loot_reveal_button_path: NodePath = ^"Root/Panel/Margin/VBox/LootRevealButton"
@export var camera_focus_button_path: NodePath = ^"Root/Panel/Margin/VBox/CameraFocusButton"
@export var clear_fx_button_path: NodePath = ^"Root/Panel/Margin/VBox/ClearFxButton"
@export var status_label_path: NodePath = ^"Root/Panel/Margin/VBox/StatusLabel"
@export var mission_coin_amount := 120

@onready var root: Control = get_node_or_null(root_path) as Control
@onready var mission_coins_button: Button = get_node_or_null(mission_coins_button_path) as Button
@onready var collector_coins_button: Button = get_node_or_null(collector_coins_button_path) as Button
@onready var collector_cargo_button: Button = get_node_or_null(collector_cargo_button_path) as Button
@onready var loot_reveal_button: Button = get_node_or_null(loot_reveal_button_path) as Button
@onready var camera_focus_button: Button = get_node_or_null(camera_focus_button_path) as Button
@onready var clear_fx_button: Button = get_node_or_null(clear_fx_button_path) as Button
@onready var status_label: Label = get_node_or_null(status_label_path) as Label


func _ready() -> void:
	if root != null:
		root.visible = false
		root.mouse_filter = Control.MOUSE_FILTER_STOP
		root.focus_mode = Control.FOCUS_NONE
	_connect_button(mission_coins_button, func() -> void:
		mission_coins_requested.emit(mission_coin_amount)
		set_status("任务金币测试已触发。")
	)
	_connect_button(collector_coins_button, func() -> void:
		collector_coins_requested.emit()
		set_status("收集器金币飞入已触发。")
	)
	_connect_button(collector_cargo_button, func() -> void:
		collector_cargo_requested.emit()
		set_status("收集器战利品飞入已触发。")
	)
	_connect_button(loot_reveal_button, func() -> void:
		loot_reveal_requested.emit()
		set_status("回收结果弹窗已打开。")
	)
	_connect_button(camera_focus_button, func() -> void:
		camera_focus_requested.emit()
		set_status("收集器镜头聚焦已触发。")
	)
	_connect_button(clear_fx_button, func() -> void:
		clear_fx_requested.emit()
		set_status("FX 已清空。")
	)


func toggle() -> void:
	if root == null:
		return
	root.visible = not root.visible
	if root.visible:
		set_status("` 开关面板。")


func hide_panel() -> void:
	if root != null:
		root.visible = false


func set_status(text: String) -> void:
	if status_label != null:
		status_label.text = text


func _connect_button(button: Button, callback: Callable) -> void:
	if button == null:
		return
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(callback)
