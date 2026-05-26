extends Control
class_name ModuleTreeScreen

signal back_requested

@export var unlocked_module_tint := Color(0.5, 1.0, 0.65)
@export var locked_module_tint := Color(0.55, 0.55, 0.55)

@onready var currency_label: Label = $Panel/Margin/Root/Header/CurrencyLabel
@onready var module_list: VBoxContainer = $Panel/Margin/Root/Body/BodyMargin/ModuleScroll/ModuleList
@onready var back_button: StyledButton = $Panel/Margin/Root/Footer/BackButton
@onready var heading_template: PulseLabel = $Panel/Margin/Root/Body/BodyMargin/ModuleScroll/ModuleList/HeadingTemplate
@onready var module_template: StyledButton = $Panel/Margin/Root/Body/BodyMargin/ModuleScroll/ModuleList/ModuleTemplate

var _branch_order := ["生存", "收益", "机动"]


func _ready() -> void:
	_apply_static_text()
	if has_node("Dim"):
		$Dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back_button.pressed.connect(func() -> void: back_requested.emit())

	var progression = _progression()
	if progression != null and not progression.changed.is_connected(_refresh):
		progression.changed.connect(_refresh)
	_refresh()


func open() -> void:
	_refresh()
	show()
	back_button.grab_focus()


func _refresh() -> void:
	if not is_inside_tree():
		return
	var progression = _progression()
	if progression == null:
		currency_label.text = "金币  0"
		return

	currency_label.text = "金币  %d" % int(progression.currency)
	_clear_container(module_list)

	var grouped: Dictionary = {}
	for module in progression.modules:
		var branch := String(module.get("branch"))
		if branch.is_empty():
			branch = "通用"
		if not grouped.has(branch):
			grouped[branch] = []
		grouped[branch].append(module)

	for branch in _branch_order:
		if grouped.has(branch):
			_add_branch_heading(branch)
			var modules: Array = grouped[branch]
			modules.sort_custom(func(a, b): return int(a.get("cost")) < int(b.get("cost")))
			for module in modules:
				_add_module_button(module, progression)
			grouped.erase(branch)

	for branch in grouped:
		_add_branch_heading(branch)
		for module in grouped[branch]:
			_add_module_button(module, progression)


func _add_branch_heading(text: String) -> void:
	var label: PulseLabel = heading_template.duplicate(7) as PulseLabel
	label.visible = true
	label.label_text = "— %s —" % text
	module_list.add_child(label)


func _add_module_button(module: Resource, progression) -> void:
	var module_id := String(module.get("id"))
	var parent_id := String(module.get("parent_id"))
	var level := int(module.get("level"))
	var unlocked := bool(progression.call("has_module", module_id))

	var prereq_id := String(module.get("prerequisite_id"))
	var prereq_met := true
	var prereq_text := ""
	if not prereq_id.is_empty():
		prereq_met = bool(progression.call("has_module", prereq_id))
		if not prereq_met:
			var prereq_module: Resource = progression.call("get_module", prereq_id)
			if prereq_module != null:
				prereq_text = " 需要 [%s]" % String(prereq_module.get("display_name"))

	var prev_level_owned := true
	if level > 1:
		prev_level_owned = false
		for m in progression.modules:
			if String(m.get("parent_id")) == parent_id and int(m.get("level")) == level - 1:
				prev_level_owned = bool(progression.call("has_module", String(m.get("id"))))

	var affordable := int(progression.currency) >= int(module.get("cost"))

	var state: String
	if unlocked:
		state = "已激活"
	elif not prereq_met:
		state = "未解锁%s" % prereq_text
	elif not prev_level_owned:
		state = "需先升上一级  %d" % int(module.get("cost"))
	elif not affordable:
		state = "金币不足 %d" % int(module.get("cost"))
	else:
		state = "解锁 %d" % int(module.get("cost"))

	var indent := ""
	if level > 1:
		indent = "  ".repeat(level - 1)

	var button: StyledButton = module_template.duplicate(7) as StyledButton
	button.visible = true
	button.button_text = "%sLv%d %s  [%s]\n%s%s" % [
		indent,
		level,
		String(module.get("display_name")),
		state,
		indent,
		String(module.get("description")),
	]
	button.disabled = unlocked or not prereq_met or not prev_level_owned or not affordable
	button.set_meta("module_id", module_id)
	if unlocked:
		button.modulate = unlocked_module_tint
	elif not prereq_met or not prev_level_owned:
		button.modulate = locked_module_tint
	button.pressed.connect(_on_module_pressed.bind(module_id))
	module_list.add_child(button)


func _on_module_pressed(id: String) -> void:
	var progression = _progression()
	if progression != null:
		progression.call("buy_module", id)


func _clear_container(container: Node) -> void:
	for child in container.get_children():
		if child == heading_template or child == module_template:
			continue
		child.queue_free()


func _apply_static_text() -> void:
	var title := get_node_or_null("Panel/Margin/Root/Header/TitleBlock/TitleLabel") as Label
	if title != null:
		title.text = "辅助模块树"
	var subtitle := get_node_or_null("Panel/Margin/Root/Header/TitleBlock/SubtitleLabel") as Label
	if subtitle != null:
		subtitle.text = "三级可升级永久加成。购买后每局自动生效。"
	back_button.button_text = "返回"


func _progression():
	return get_node_or_null("/root/Progression")
