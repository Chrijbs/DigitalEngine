class_name ResourceInventoryPanel2D
extends PanelContainer

@export var row_scene: PackedScene = preload("res://scenes/ui/widgets/resource_inventory_row_2d.tscn")
@export var title_label_path: NodePath = ^"Margin/VBox/TitleLabel"
@export var list_path: NodePath = ^"Margin/VBox/List"
@export var title_text := ""
@export var empty_text := ""

@onready var title_label: Label = get_node_or_null(title_label_path) as Label
@onready var list: VBoxContainer = get_node_or_null(list_path) as VBoxContainer


func _ready() -> void:
	if title_label != null:
		title_label.text = title_text


func set_inventory(materials: Array, inventory: Dictionary) -> void:
	if title_label != null:
		title_label.text = title_text
	if list == null:
		return
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	var count := 0
	for material_resource in materials:
		if material_resource == null:
			continue
		var row := row_scene.instantiate()
		if row == null:
			continue
		list.add_child(row)
		var id := _resource_id(material_resource)
		var amount := int(inventory.get(String(id), 0))
		if row.has_method("set_resource"):
			row.set_resource(material_resource, amount)
		count += 1
	if count == 0 and empty_text != "":
		var label := Label.new()
		label.text = empty_text
		list.add_child(label)
	visible = count > 0


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
