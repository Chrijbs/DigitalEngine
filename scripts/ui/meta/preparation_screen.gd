extends Control
class_name PreparationScreen

signal start_requested

@onready var currency_label: Label = $Panel/Margin/Root/Header/CurrencyLabel
@onready var variant_list: VBoxContainer = $Panel/Margin/Root/Body/VariantPanel/Margin/VariantList
@onready var module_list: VBoxContainer = $Panel/Margin/Root/Body/ModulePanel/Margin/ModuleList
@onready var skill_list: VBoxContainer = $Panel/Margin/Root/Body/SkillPanel/Margin/SkillList
@onready var start_button: Button = $Panel/Margin/Root/Footer/StartButton
@onready var clear_module_button: Button = $Panel/Margin/Root/Footer/ClearModuleButton

func _ready() -> void:
	fit_to_viewport()
	get_viewport().size_changed.connect(fit_to_viewport)
	if has_node("Dim"):
		$Dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_button.pressed.connect(_on_start_pressed)
	clear_module_button.pressed.connect(_on_clear_module_pressed)

	var progression = _progression()
	if progression != null and not progression.changed.is_connected(_refresh):
		progression.changed.connect(_refresh)
	_refresh()

func open() -> void:
	fit_to_viewport()
	_refresh()
	show()
	start_button.grab_focus()

func fit_to_viewport() -> void:
	var viewport_size := get_viewport_rect().size
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2.ZERO
	size = viewport_size
	offset_left = 0.0
	offset_top = 0.0
	offset_right = viewport_size.x
	offset_bottom = viewport_size.y

	var dim := $Dim as ColorRect
	dim.set_anchors_preset(Control.PRESET_TOP_LEFT)
	dim.position = Vector2.ZERO
	dim.size = viewport_size

	var panel := $Panel as PanelContainer
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(90.0, 70.0)
	panel.size = viewport_size - Vector2(180.0, 140.0)

func _refresh() -> void:
	if not is_inside_tree():
		return

	var progression = _progression()
	if progression == null:
		currency_label.text = "时间残片  0"
		return

	currency_label.text = "时间残片  %d" % int(progression.currency)
	_refresh_variants(progression)
	_refresh_modules(progression)
	_refresh_skills(progression)

func _refresh_variants(progression) -> void:
	_clear_container(variant_list)
	_add_heading(variant_list, "机体")
	for variant in progression.player_variants:
		var button := Button.new()
		var variant_id := String(variant.get("id"))
		button.custom_minimum_size = Vector2(0.0, 74.0)
		button.text = _variant_button_text(variant, progression)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_variant_pressed.bind(variant_id))
		var owned := bool(progression.call("owns_player_variant", variant_id))
		button.disabled = not owned and int(progression.currency) < int(variant.get("cost"))
		var selected := String(progression.selected_player_variant_id) == variant_id
		if selected:
			button.add_theme_color_override("font_color", Color(0.4, 0.95, 1.0))
		variation_add_child(variant_list, button)

func _refresh_modules(progression) -> void:
	_clear_container(module_list)
	_add_heading(module_list, "模块")
	for module in progression.modules:
		var button := Button.new()
		var module_id := String(module.get("id"))
		button.custom_minimum_size = Vector2(0.0, 74.0)
		button.text = _module_button_text(module, progression)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_module_pressed.bind(module_id))
		var unlocked := bool(progression.call("has_module", module_id))
		button.disabled = not unlocked and int(progression.currency) < int(module.get("cost"))
		if progression.equipped_module_ids.has(module_id):
			button.add_theme_color_override("font_color", Color(0.4, 1.0, 0.55))
		variation_add_child(module_list, button)

func _refresh_skills(progression) -> void:
	_clear_container(skill_list)
	_add_heading(skill_list, "技能树")
	for skill_node in progression.skill_nodes:
		var button := Button.new()
		var skill_id := String(skill_node.get("id"))
		button.custom_minimum_size = Vector2(0.0, 66.0)
		button.text = _skill_button_text(skill_node, progression)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_skill_pressed.bind(skill_id))
		var unlocked := bool(progression.call("has_skill_node", skill_id))
		var can_unlock := bool(skill_node.call("can_unlock", progression.unlocked_skill_node_ids))
		button.disabled = unlocked or not can_unlock or int(progression.currency) < int(skill_node.get("cost"))
		if unlocked:
			button.add_theme_color_override("font_color", Color(0.5, 1.0, 0.65))
		elif can_unlock:
			button.add_theme_color_override("font_color", Color(1.0, 0.86, 0.48))
		variation_add_child(skill_list, button)

func variation_add_child(container: VBoxContainer, child: Control) -> void:
	container.add_child(child)

func _variant_button_text(variant: Resource, progression) -> String:
	var variant_id := String(variant.get("id"))
	var state := "已选择" if String(progression.selected_player_variant_id) == variant_id else "已拥有"
	if not bool(progression.call("owns_player_variant", variant_id)):
		state = "购买 %d" % int(variant.get("cost"))
	var summary := "%s  生命:%d  速度:%.0f%%" % [
		String(variant.get("display_name")),
		int(variant.get("max_lives")),
		float(variant.get("move_speed_multiplier")) * 100.0,
	]
	return "%s  [%s]\n%s" % [summary, state, String(variant.get("description"))]

func _module_button_text(module: Resource, progression) -> String:
	var module_id := String(module.get("id"))
	var state := "已装备" if progression.equipped_module_ids.has(module_id) else "已解锁"
	if not bool(progression.call("has_module", module_id)):
		state = "解锁 %d" % int(module.get("cost"))
	var tag_text := ", ".join(module.get("tags"))
	if tag_text.is_empty():
		tag_text = "通用"
	var summary := "%s [%s]" % [String(module.get("display_name")), tag_text]
	return "%s  [%s]\n%s" % [summary, state, String(module.get("description"))]

func _skill_button_text(skill_node: Resource, progression) -> String:
	var skill_id := String(skill_node.get("id"))
	var state := "已解锁" if bool(progression.call("has_skill_node", skill_id)) else "解锁 %d" % int(skill_node.get("cost"))
	if not bool(skill_node.call("can_unlock", progression.unlocked_skill_node_ids)) and not bool(progression.call("has_skill_node", skill_id)):
		state = "需要前置"
	return "%s / %s  [%s]\n%s" % [
		String(skill_node.get("branch")),
		String(skill_node.get("display_name")),
		state,
		String(skill_node.get("description")),
	]

func _on_variant_pressed(id: String) -> void:
	var progression = _progression()
	if progression == null:
		return
	if bool(progression.call("owns_player_variant", id)):
		progression.call("select_player_variant", id)
	else:
		progression.call("buy_player_variant", id)
		progression.call("select_player_variant", id)

func _on_module_pressed(id: String) -> void:
	var progression = _progression()
	if progression == null:
		return
	if bool(progression.call("has_module", id)):
		progression.call("equip_module", id)
	else:
		progression.call("buy_module", id)
		progression.call("equip_module", id)

func _on_skill_pressed(id: String) -> void:
	var progression = _progression()
	if progression != null:
		progression.call("buy_skill_node", id)

func _on_clear_module_pressed() -> void:
	var progression = _progression()
	if progression != null:
		progression.call("clear_module")

func _on_start_pressed() -> void:
	hide()
	start_requested.emit()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed and start_button.get_global_rect().has_point(mouse_event.position):
			get_viewport().set_input_as_handled()
			_on_start_pressed()

func _clear_container(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()

func _add_heading(container: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 23)
	container.add_child(label)

func _progression():
	return get_node_or_null("/root/Progression")
