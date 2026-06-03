class_name UpgradeCompare2D
extends PanelContainer

@export var title_label_path: NodePath = ^"Margin/VBox/TitleLabel"
@export var description_label_path: NodePath = ^"Margin/VBox/DescriptionLabel"
@export var current_label_path: NodePath = ^"Margin/VBox/Values/CurrentLabel"
@export var next_label_path: NodePath = ^"Margin/VBox/Values/NextLabel"
@export var cost_row_path: NodePath = ^"Margin/VBox/CostRow"
@export var current_prefix := ""
@export var next_prefix := ""

@onready var title_label: Label = get_node_or_null(title_label_path) as Label
@onready var description_label: Label = get_node_or_null(description_label_path) as Label
@onready var current_label: Label = get_node_or_null(current_label_path) as Label
@onready var next_label: Label = get_node_or_null(next_label_path) as Label
@onready var cost_row: Node = get_node_or_null(cost_row_path)


func set_upgrade(title: String, description: String, current_value: String, next_value: String, coin_cost: int, resource_costs: Array, can_afford_coins := true) -> void:
	if title_label != null:
		title_label.text = title
	if description_label != null:
		description_label.text = description
	if current_label != null:
		current_label.text = "%s %s" % [current_prefix, current_value]
	if next_label != null:
		next_label.text = "%s %s" % [next_prefix, next_value]
	if cost_row != null and cost_row.has_method("set_costs"):
		cost_row.set_costs(coin_cost, resource_costs, can_afford_coins)


func clear() -> void:
	set_upgrade("", "", "", "", 0, [], true)
