class_name UpgradeChoice2D
extends CanvasLayer

signal upgrade_selected(upgrade_id: StringName)

@onready var overlay: Control = $Overlay
@onready var buttons: Array[Button] = [
	$Overlay/Panel/Margin/VBox/ChoiceRow/ChoiceA,
	$Overlay/Panel/Margin/VBox/ChoiceRow/ChoiceB,
	$Overlay/Panel/Margin/VBox/ChoiceRow/ChoiceC,
]

var _options: Array[Resource] = []


func _ready() -> void:
	for i in range(buttons.size()):
		buttons[i].pressed.connect(_on_choice_pressed.bind(i))
	hide()


func open(options: Array) -> void:
	_options.clear()
	for option in options:
		if option is Resource:
			_options.append(option)
	visible = true
	if overlay != null:
		overlay.show()
	for i in range(buttons.size()):
		var button := buttons[i]
		var has_option := i < _options.size()
		button.visible = has_option
		button.disabled = not has_option
		if has_option:
			button.text = _format_option(_options[i])
	if buttons.size() > 0 and buttons[0].visible:
		buttons[0].grab_focus()


func close() -> void:
	hide()


func _on_choice_pressed(index: int) -> void:
	if index < 0 or index >= _options.size():
		return
	var upgrade := _options[index]
	var value = upgrade.get(&"id")
	var upgrade_id: StringName = value if value is StringName else StringName(str(value))
	upgrade_selected.emit(upgrade_id)


func _format_option(upgrade: Resource) -> String:
	if upgrade == null:
		return ""
	var title := str(upgrade.get(&"display_name"))
	var desc := str(upgrade.get(&"description"))
	var tree := str(upgrade.get(&"tree_display_name"))
	if tree.is_empty():
		tree = str(upgrade.get(&"tree_id"))
	var tier := int(upgrade.get(&"tier")) if upgrade.get(&"tier") != null else 1
	if desc.is_empty():
		return "%s\n%s / %d级" % [title, tree, tier]
	return "%s\n%s / %d级\n\n%s" % [title, tree, tier, desc]
