extends Control
class_name PreparationScreen

signal start_requested
signal module_tree_requested

@export var selected_variant_tint := Color(0.4, 0.95, 1.0)

@onready var currency_label: Label = $Panel/Margin/Root/Header/CurrencyLabel
@onready var variant_list: VBoxContainer = $Panel/Margin/Root/Body/VariantPanel/Margin/VariantList
@onready var variant_template: StyledButton = $Panel/Margin/Root/Body/VariantPanel/Margin/VariantList/VariantTemplate
@onready var variant_heading: PulseLabel = $Panel/Margin/Root/Body/VariantPanel/Margin/VariantList/VariantHeading
@onready var module_list: VBoxContainer = $Panel/Margin/Root/Body/ModulePanel/Margin/ModuleList
@onready var module_heading: PulseLabel = $Panel/Margin/Root/Body/ModulePanel/Margin/ModuleList/ModuleHeading
@onready var start_button: StyledButton = $Panel/Margin/Root/Footer/StartButton
@onready var extra_panel: PanelContainer = $Panel/Margin/Root/Body/SkillPanel

var _module_tree_button: StyledButton

func _ready() -> void:
	_apply_static_text()
	if has_node("Dim"):
		$Dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if extra_panel != null:
		extra_panel.hide()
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
	_clear_list_except_template(variant_list)
	for variant in progression.player_variants:
		var button: StyledButton = variant_template.duplicate(7) as StyledButton
		button.visible = true
		var variant_id := String(variant.get("id"))
		button.button_text = _variant_button_text(variant, progression)
		button.pressed.connect(_on_variant_pressed.bind(variant_id))
		var owned := bool(progression.call("owns_player_variant", variant_id))
		button.disabled = not owned and int(progression.currency) < int(variant.get("cost"))
		var selected := String(progression.selected_player_variant_id) == variant_id
		if selected:
			button.modulate = selected_variant_tint
		variant_list.add_child(button)

func _refresh_actions(progression) -> void:
	_clear_list_except_template(module_list)
	_module_tree_button = variant_template.duplicate(7) as StyledButton
	_module_tree_button.visible = true
	_module_tree_button.button_text = "辅助模块树\n%s" % _module_tree_summary(progression)
	_module_tree_button.pressed.connect(_on_module_tree_pressed)
	module_list.add_child(_module_tree_button)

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

func _clear_list_except_template(container: Node) -> void:
	for child in container.get_children():
		if child == variant_template:
			continue
		child.queue_free()

func _apply_static_text() -> void:
	var subtitle := get_node_or_null("Panel/Margin/Root/Header/TitleBlock/SubtitleLabel") as Label
	if subtitle != null:
		subtitle.text = "选择本局机体和局外模块。Boss 奖励可获取局内加成，叠加后强化玩法。"
	var hint := get_node_or_null("Panel/Margin/Root/Footer/FooterHint") as Label
	if hint != null:
		hint.text = "辅助模块是永久加成，局内三选一是本局限定的 Roguelike 增益。"

func _progression():
	return get_node_or_null("/root/Progression")
