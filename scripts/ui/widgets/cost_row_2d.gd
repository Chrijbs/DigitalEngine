class_name CostRow2D
extends VBoxContainer

@export var resource_chip_scene: PackedScene = preload("res://scenes/ui/widgets/resource_chip_2d.tscn")
@export var title_label_path: NodePath = ^"TitleLabel"
@export var chip_row_path: NodePath = ^"ChipRow"
@export var title_text := ""
@export var coin_label := ""
@export var coin_color := Color(0.98, 0.72, 0.24, 1.0)
@export var missing_coin_color := Color(1.0, 0.43, 0.22, 1.0)

@onready var title_label: Label = get_node_or_null(title_label_path) as Label
@onready var chip_row: HBoxContainer = get_node_or_null(chip_row_path) as HBoxContainer

var _coin_cost := 0
var _resource_states: Array = []
var _can_afford_coins := true


func _ready() -> void:
	_apply()


func set_costs(coin_cost: int, resource_states: Array, can_afford_coins := true) -> void:
	_coin_cost = maxi(0, coin_cost)
	_resource_states = resource_states.duplicate(true)
	_can_afford_coins = can_afford_coins
	_apply()


func clear() -> void:
	_coin_cost = 0
	_resource_states.clear()
	_apply()


func _apply() -> void:
	if title_label != null:
		title_label.text = title_text
	if chip_row == null:
		return
	for child in chip_row.get_children():
		chip_row.remove_child(child)
		child.queue_free()
	if _coin_cost > 0:
		var coin_chip = _new_chip()
		if coin_chip != null and coin_chip.has_method("set_plain"):
			coin_chip.set_plain(coin_label, str(_coin_cost), coin_color if _can_afford_coins else missing_coin_color, null, _can_afford_coins)
	for state in _resource_states:
		if not (state is Dictionary):
			continue
		var chip = _new_chip()
		if chip != null and chip.has_method("set_cost_state"):
			chip.set_cost_state(state)
	visible = _coin_cost > 0 or not _resource_states.is_empty()


func _new_chip() -> Node:
	if resource_chip_scene == null:
		return null
	var chip := resource_chip_scene.instantiate()
	if chip == null:
		return null
	chip_row.add_child(chip)
	return chip
