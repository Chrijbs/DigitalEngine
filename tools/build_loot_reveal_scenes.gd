extends SceneTree

const ROW_SCENE_PATH := "res://scenes/ui/widgets/loot_reveal_row_2d.tscn"
const SCREEN_SCENE_PATH := "res://scenes/ui/loot_reveal_screen_2d.tscn"
const ROW_SCRIPT_PATH := "res://scripts/ui/widgets/loot_reveal_row_2d.gd"
const SCREEN_SCRIPT_PATH := "res://scripts/ui/loot_reveal_screen_2d.gd"


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes/ui/widgets"))
	_write_row_scene()
	_write_screen_scene()
	print("Built loot reveal UI scenes.")
	quit()


func _write_row_scene() -> void:
	var theme := load("res://scenes/ui/styles/operator_theme.tres")
	var panel_style := load("res://scenes/ui/styles/operator_card.tres")
	var root := PanelContainer.new()
	root.name = "LootRevealRow2D"
	root.custom_minimum_size = Vector2(420, 58)
	root.theme = theme
	root.add_theme_stylebox_override("panel", panel_style)
	root.set_script(load(ROW_SCRIPT_PATH))

	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	root.add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.name = "HBox"
	hbox.add_theme_constant_override("separation", 10)
	margin.add_child(hbox)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.custom_minimum_size = Vector2(34, 34)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hbox.add_child(icon)

	var text_stack := VBoxContainer.new()
	text_stack.name = "TextStack"
	text_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_stack.add_theme_constant_override("separation", 2)
	hbox.add_child(text_stack)

	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = "材料"
	name_label.clip_text = true
	text_stack.add_child(name_label)

	var detail_label := Label.new()
	detail_label.name = "DetailLabel"
	detail_label.text = "战利品"
	detail_label.clip_text = true
	detail_label.add_theme_font_size_override("font_size", 12)
	text_stack.add_child(detail_label)

	var amount_label := Label.new()
	amount_label.name = "AmountLabel"
	amount_label.custom_minimum_size = Vector2(64, 0)
	amount_label.text = "x0"
	amount_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	amount_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hbox.add_child(amount_label)

	_save_scene(root, ROW_SCENE_PATH)


func _write_screen_scene() -> void:
	var theme := load("res://scenes/ui/styles/operator_theme.tres")
	var panel_style := load("res://scenes/ui/styles/vi_screen_panel.tres")
	var button_style := load("res://scenes/ui/styles/vi_screen_button.tres")
	var primary_button_style := load("res://scenes/ui/styles/vi_screen_button_primary.tres")
	var root := Control.new()
	root.name = "LootRevealScreen2D"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = theme
	root.set_script(load(SCREEN_SCRIPT_PATH))
	root.set("empty_text", "没有可揭示的战利品")
	root.set("next_hint_text", "点击按钮揭示下一项")
	root.set("close_hint_text", "点击按钮关闭")
	root.set("advance_button_text", "揭示")
	root.set("close_button_text", "关闭")
	root.set("status_format", "%d/%d")
	root.set("coin_format", "+%05d")
	root.set("coin_count_seconds", 3.0)

	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.68)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -270.0
	panel.offset_top = -236.0
	panel.offset_right = 270.0
	panel.offset_bottom = 236.0
	panel.add_theme_stylebox_override("panel", panel_style)
	dim.add_child(panel)

	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	header.name = "Header"
	header.add_theme_constant_override("separation", 14)
	vbox.add_child(header)

	var title := Label.new()
	title.name = "Title"
	title.text = "战利品回收"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color(0, 0.95, 0.58, 1))
	title.add_theme_font_size_override("font_size", 18)
	header.add_child(title)

	var status := Label.new()
	status.name = "Status"
	status.text = "0/0"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_theme_color_override("font_color", Color(0.52, 0.76, 1, 1))
	status.add_theme_font_size_override("font_size", 14)
	header.add_child(status)

	var coin_panel := PanelContainer.new()
	coin_panel.name = "CoinPanel"
	coin_panel.custom_minimum_size = Vector2(0, 48)
	coin_panel.add_theme_stylebox_override("panel", button_style)
	vbox.add_child(coin_panel)

	var coin_margin := MarginContainer.new()
	coin_margin.name = "Margin"
	coin_margin.add_theme_constant_override("margin_left", 14)
	coin_margin.add_theme_constant_override("margin_top", 8)
	coin_margin.add_theme_constant_override("margin_right", 14)
	coin_margin.add_theme_constant_override("margin_bottom", 8)
	coin_panel.add_child(coin_margin)

	var coin_hbox := HBoxContainer.new()
	coin_hbox.name = "HBox"
	coin_hbox.add_theme_constant_override("separation", 12)
	coin_margin.add_child(coin_hbox)

	var coin_title := Label.new()
	coin_title.name = "CoinTitle"
	coin_title.text = "金币回收"
	coin_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coin_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2, 1.0))
	coin_title.add_theme_font_size_override("font_size", 14)
	coin_hbox.add_child(coin_title)

	var coin_value := Label.new()
	coin_value.name = "CoinValue"
	coin_value.text = "+00000"
	coin_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	coin_value.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2, 1.0))
	coin_value.add_theme_font_size_override("font_size", 18)
	coin_hbox.add_child(coin_value)

	var list := VBoxContainer.new()
	list.name = "List"
	list.custom_minimum_size = Vector2(0, 320)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	vbox.add_child(list)

	var hint := Label.new()
	hint.name = "Hint"
	hint.text = "点击按钮揭示下一项"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.68, 0.72, 0.84, 1))
	hint.add_theme_font_size_override("font_size", 13)
	vbox.add_child(hint)

	var button := Button.new()
	button.name = "AdvanceButton"
	button.text = "揭示"
	button.custom_minimum_size = Vector2(0, 34)
	button.add_theme_stylebox_override("normal", button_style)
	button.add_theme_stylebox_override("hover", primary_button_style)
	button.add_theme_stylebox_override("pressed", primary_button_style)
	vbox.add_child(button)

	_save_scene(root, SCREEN_SCENE_PATH)


func _save_scene(root: Node, path: String) -> void:
	_assign_owner(root, root)
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err != OK:
		push_error("Failed packing %s: %s" % [path, error_string(err)])
		return
	err = ResourceSaver.save(packed, path)
	if err != OK:
		push_error("Failed saving %s: %s" % [path, error_string(err)])


func _assign_owner(node: Node, owner: Node) -> void:
	for child in node.get_children():
		child.owner = owner
		_assign_owner(child, owner)
