extends SceneTree

const SCENE_PATHS := [
	"res://scenes/ui/hub_hangar_screen_2d.tscn",
	"res://scenes/ui/hub_skill_terminal_screen_2d.tscn",
	"res://scenes/ui/hub_workshop_screen_2d.tscn",
	"res://scenes/ui/hub_mission_board_screen_2d.tscn",
]

const THEME_PATH := "res://scenes/ui/styles/operator_theme.tres"
const CARD_STYLE_PATH := "res://scenes/ui/styles/operator_card.tres"
const BUTTON_STYLE_PATH := "res://scenes/ui/styles/operator_button.tres"
const BUTTON_PRIMARY_STYLE_PATH := "res://scenes/ui/styles/operator_button_primary.tres"
const BUTTON_HOVER_STYLE_PATH := "res://scenes/ui/styles/operator_button_hover.tres"
const BUTTON_DISABLED_STYLE_PATH := "res://scenes/ui/styles/operator_button_disabled.tres"

var _theme: Theme
var _card_style: StyleBox
var _button_style: StyleBox
var _button_primary_style: StyleBox
var _button_hover_style: StyleBox
var _button_disabled_style: StyleBox


func _init() -> void:
	_theme = load(THEME_PATH)
	_card_style = load(CARD_STYLE_PATH)
	_button_style = load(BUTTON_STYLE_PATH)
	_button_primary_style = load(BUTTON_PRIMARY_STYLE_PATH)
	_button_hover_style = load(BUTTON_HOVER_STYLE_PATH)
	_button_disabled_style = load(BUTTON_DISABLED_STYLE_PATH)
	var failed := false
	for path in SCENE_PATHS:
		var err := _update_scene(path)
		if err != OK:
			push_error("Failed to update %s: %s" % [path, error_string(err)])
			failed = true
	quit(1 if failed else 0)


func _update_scene(path: String) -> Error:
	var packed := load(path) as PackedScene
	if packed == null:
		return ERR_CANT_OPEN
	var root := packed.instantiate()
	if root == null:
		return ERR_CANT_CREATE
	var list_vbox := root.get_node_or_null("Panel/SplitOverlay/ListPanel/Margin/VBox") as VBoxContainer
	if list_vbox == null:
		root.free()
		return ERR_DOES_NOT_EXIST
		_build_left_tabs(root, list_vbox, path.ends_with("hub_mission_board_screen_2d.tscn"))
	_remove_right_facility_button(root)
	_set_owner_recursive(root, root)
	var out := PackedScene.new()
	var pack_err := out.pack(root)
	if pack_err != OK:
		root.free()
		return pack_err
	var save_err := ResourceSaver.save(out, path)
	root.free()
	return save_err


func _build_left_tabs(root: Node, list_vbox: VBoxContainer, include_goal_page := false) -> void:
	var tab_bar := _ensure_node(root, list_vbox, "TabBar", "HBoxContainer") as HBoxContainer
	tab_bar.layout_mode = 2
	tab_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_bar.add_theme_constant_override("separation", 8)
	list_vbox.move_child(tab_bar, 0)

	var list_tab := _ensure_button(root, tab_bar, "ListTabButton", "清单")
	_apply_button_style(list_tab, false)
	if include_goal_page:
		var goal_tab := _ensure_button(root, tab_bar, "GoalTabButton", "长期目标")
		_apply_button_style(goal_tab, false)
		tab_bar.move_child(goal_tab, 1)
	var facility_tab := _ensure_button(root, tab_bar, "FacilityTabButton", "设施升级")
	_apply_button_style(facility_tab, false)
	tab_bar.move_child(facility_tab, 2 if include_goal_page else 1)

	var list_page := _ensure_node(root, list_vbox, "ListPage", "VBoxContainer") as VBoxContainer
	list_page.layout_mode = 2
	list_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_page.add_theme_constant_override("separation", 10)
	list_vbox.move_child(list_page, 1)

	_reparent_if_needed(list_vbox, list_page, "Title")
	_reparent_if_needed(list_vbox, list_page, "Scroll")
	var title := list_page.get_node_or_null("Title") as Label
	if title != null:
		title.layout_mode = 2
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.text = "清单"
	var scroll := list_page.get_node_or_null("Scroll") as ScrollContainer
	if scroll != null:
		scroll.layout_mode = 2
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	if include_goal_page:
		_build_goal_page(root, list_vbox)

	var page := _ensure_node(root, list_vbox, "FacilityUpgradePage", "PanelContainer") as PanelContainer
	page.layout_mode = 2
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.theme = _theme
	page.add_theme_stylebox_override("panel", _card_style)
	list_vbox.move_child(page, 3 if include_goal_page else 2)

	var margin := _ensure_node(root, page, "Margin", "MarginContainer") as MarginContainer
	margin.layout_mode = 2
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)

	var page_vbox := _ensure_node(root, margin, "VBox", "VBoxContainer") as VBoxContainer
	page_vbox.layout_mode = 2
	page_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_vbox.add_theme_constant_override("separation", 12)

	_configure_label(_ensure_node(root, page_vbox, "FacilityTitle", "Label") as Label, "设施升级", Color(0, 0.86, 0.62, 1), 16)
	_configure_label(_ensure_node(root, page_vbox, "FacilityLevel", "Label") as Label, "设施 Lv0/0", Color(0.56, 0.68, 1, 1), 14)
	_configure_label(_ensure_node(root, page_vbox, "FacilityDescription", "Label") as Label, "功能", Color(0.84, 0.92, 0.92, 1), 14)
	_configure_label(_ensure_node(root, page_vbox, "FacilityEffect", "Label") as Label, "效果", Color(0.84, 0.92, 0.92, 1), 14)
	_configure_label(_ensure_node(root, page_vbox, "FacilityCostTitle", "Label") as Label, "设施升级", Color(0.46, 0.55, 0.62, 1), 13)

	var cost_slots := _ensure_node(root, page_vbox, "FacilityCostSlots", "VBoxContainer") as VBoxContainer
	cost_slots.layout_mode = 2
	cost_slots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cost_slots.add_theme_constant_override("separation", 8)

	var spacer := _ensure_node(root, page_vbox, "FacilitySpacer", "Control") as Control
	spacer.layout_mode = 2
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var action := _ensure_button(root, page_vbox, "FacilityActionButton", "升级设施")
	_apply_button_style(action, true)


func _build_goal_page(root: Node, list_vbox: VBoxContainer) -> void:
	var page := _ensure_node(root, list_vbox, "GoalPage", "VBoxContainer") as VBoxContainer
	page.layout_mode = 2
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 10)
	list_vbox.move_child(page, 2)
	_configure_label(_ensure_node(root, page, "Title", "Label") as Label, "长期目标", Color(0, 0.86, 0.62, 1), 16)
	var scroll := _ensure_node(root, page, "Scroll", "ScrollContainer") as ScrollContainer
	scroll.layout_mode = 2
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := _ensure_node(root, scroll, "GoalList", "VBoxContainer") as VBoxContainer
	list.layout_mode = 2
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	_configure_label(_ensure_node(root, list, "GoalEmptyLabel", "Label") as Label, "暂无内容", Color(0.46, 0.55, 0.62, 1), 13)


func _remove_right_facility_button(root: Node) -> void:
	var old_button := root.get_node_or_null("Panel/SplitOverlay/RightScroll/RightStack/ActionRow/FacilityButton")
	if old_button != null:
		old_button.get_parent().remove_child(old_button)
		old_button.free()


func _ensure_node(root: Node, parent: Node, name: String, type_name: String) -> Node:
	var node := parent.get_node_or_null(name)
	if node != null:
		return node
	node = ClassDB.instantiate(type_name) as Node
	node.name = name
	parent.add_child(node)
	node.owner = root
	return node


func _ensure_button(root: Node, parent: Node, name: String, text: String) -> Button:
	var button := _ensure_node(root, parent, name, "Button") as Button
	button.layout_mode = 2
	button.custom_minimum_size = Vector2(0, 34)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.text = text
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	return button


func _configure_label(label: Label, text: String, color: Color, font_size: int) -> void:
	if label == null:
		return
	label.layout_mode = 2
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", font_size)


func _apply_button_style(button: Button, primary: bool) -> void:
	if button == null:
		return
	button.add_theme_color_override("font_color", Color(0.84, 0.92, 0.92, 1))
	button.add_theme_color_override("font_disabled_color", Color(0.46, 0.55, 0.62, 1))
	button.add_theme_stylebox_override("normal", _button_primary_style if primary else _button_style)
	button.add_theme_stylebox_override("pressed", _button_primary_style)
	button.add_theme_stylebox_override("hover", _button_hover_style)
	button.add_theme_stylebox_override("disabled", _button_disabled_style)
	button.add_theme_stylebox_override("focus", _button_style)


func _reparent_if_needed(old_parent: Node, new_parent: Node, child_name: String) -> void:
	if new_parent.get_node_or_null(child_name) != null:
		return
	var child := old_parent.get_node_or_null(child_name)
	if child == null:
		return
	child.reparent(new_parent, false)


func _set_owner_recursive(node: Node, owner: Node) -> void:
	if node != owner:
		node.owner = owner
	for child in node.get_children():
		_set_owner_recursive(child, owner)
