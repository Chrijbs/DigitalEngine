extends Control
class_name PreparationScreen

signal start_requested
signal module_tree_requested

@onready var currency_label: Label = $Panel/Margin/Root/Header/CurrencyLabel
@onready var variant_list: VBoxContainer = $Panel/Margin/Root/Body/VariantPanel/Margin/VariantList
@onready var action_panel: PanelContainer = $Panel/Margin/Root/Body/ModulePanel
@onready var action_list: VBoxContainer = $Panel/Margin/Root/Body/ModulePanel/Margin/ModuleList
@onready var extra_panel: PanelContainer = $Panel/Margin/Root/Body/SkillPanel
@onready var start_button: Button = $Panel/Margin/Root/Footer/StartButton
@onready var clear_module_button: Button = get_node_or_null("Panel/Margin/Root/Footer/ClearModuleButton") as Button

var module_tree_button: Button
func _ready() -> void:
	_apply_static_text()
	if has_node("Dim"):
		$Dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if extra_panel != null:
		extra_panel.hide()
	if clear_module_button != null:
		clear_module_button.hide()
	start_button.pressed.connect(_on_start_pressed)

	var progression = _progression()
	if progression != null and not progression.changed.is_connected(_refresh):
		progression.changed.connect(_refresh)
	_refresh()

func open() -> void:
	_refresh()
	show()
	start_button.grab_focus()


func _refresh() -> void:
	if not is_inside_tree():
		return

	var progression = _progression()
	if progression == null:
		currency_label.text = "金币  0"
		return

	currency_label.text = "金币  %d" % int(progression.currency)
	_refresh_variants(progression)
	_refresh_actions(progression)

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

func _refresh_actions(progression) -> void:
	_clear_container(action_list)
	_add_heading(action_list, "配置")
	module_tree_button = _add_action_button(action_list, "辅助模块树", _module_tree_summary(progression), _on_module_tree_pressed)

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

func _module_tree_summary(progression) -> String:
	var unlocked := 0
	for module in progression.modules:
		if bool(progression.call("has_module", String(module.get("id")))):
			unlocked += 1
	return "已激活 %d / %d 个永久辅助模块。购买后每局自动生效。" % [unlocked, progression.modules.size()]

func _on_variant_pressed(id: String) -> void:
	var progression = _progression()
	if progression == null:
		return
	if bool(progression.call("owns_player_variant", id)):
		progression.call("select_player_variant", id)
	else:
		progression.call("buy_player_variant", id)
		progression.call("select_player_variant", id)

func _on_module_tree_pressed() -> void:
	var hud := get_parent()
	if hud != null and hud.has_method("show_module_tree_ui"):
		hud.call("show_module_tree_ui")
		return
	module_tree_requested.emit()

func _on_start_pressed() -> void:
	hide()
	start_requested.emit()

func _clear_container(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()

func _add_heading(container: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 23)
	container.add_child(label)

func _apply_static_text() -> void:
	var title := get_node_or_null("Panel/Margin/Root/Header/TitleBlock/TitleLabel") as Label
	if title != null:
		title.text = "出击准备"
	var subtitle := get_node_or_null("Panel/Margin/Root/Header/TitleBlock/SubtitleLabel") as Label
	if subtitle != null:
		subtitle.text = "选择本局机体和局外模块。Boss 奖励可获取局内加成，叠加后强化玩法。"
	start_button.text = "开始本局"
	if clear_module_button != null:
		clear_module_button.text = ""
	var hint := get_node_or_null("Panel/Margin/Root/Footer/FooterHint") as Label
	if hint != null:
		hint.text = "辅助模块是永久加成，局内三选一是本局限定的 Roguelike 增益。"

func _add_action_button(container: VBoxContainer, title: String, body: String, callback: Callable) -> Button:
	var button := Button.new()
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.custom_minimum_size = Vector2(0.0, 126.0)
	button.text = "%s\n%s" % [title, body]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(callback)
	container.add_child(button)
	return button

func _progression():
	return get_node_or_null("/root/Progression")
