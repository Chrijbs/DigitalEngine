extends Control
class_name ModuleTreeScreen

signal back_requested

# ── Editor‑tweakable UI values ──
@export var branch_heading_font_size := 22
@export var branch_heading_color := Color(0.45, 0.85, 1.0)
@export var module_button_min_height := 84.0
@export var unlocked_module_color := Color(0.5, 1.0, 0.65)
@export var locked_module_color := Color(0.55, 0.55, 0.55)

@onready var currency_label: Label = $Panel/Margin/Root/Header/CurrencyLabel
@onready var module_list: VBoxContainer = $Panel/Margin/Root/Body/BodyMargin/ModuleList
@onready var back_button: Button = $Panel/Margin/Root/Footer/BackButton

var _branch_order := ["生存", "收益", "机动"]
var _scroll_wrapped := false


func _ready() -> void:
	_apply_static_text()
	if has_node("Dim"):
		$Dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back_button.pressed.connect(func() -> void: back_requested.emit())

	_wrap_in_scroll()

	var progression = _progression()
	if progression != null and not progression.changed.is_connected(_refresh):
		progression.changed.connect(_refresh)
	_refresh()


func _wrap_in_scroll() -> void:
	if _scroll_wrapped:
		return
	var parent := module_list.get_parent()
	if parent == null:
		return

	var scroll := ScrollContainer.new()
	scroll.name = "ModuleScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true

	parent.remove_child(module_list)
	scroll.add_child(module_list)
	parent.add_child(scroll)
	_scroll_wrapped = true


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

	# Group modules by branch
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

	# Remaining branches
	for branch in grouped:
		_add_branch_heading(branch)
		for module in grouped[branch]:
			_add_module_button(module, progression)


func _add_branch_heading(text: String) -> void:
	var label := Label.new()
	label.text = "— %s —" % text
	label.add_theme_font_size_override("font_size", branch_heading_font_size)
	label.add_theme_color_override("font_color", branch_heading_color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	module_list.add_child(label)


func _add_module_button(module: Resource, progression) -> void:
	var module_id := String(module.get("id"))
	var parent_id := String(module.get("parent_id"))
	var level := int(module.get("level"))
	var unlocked := bool(progression.call("has_module", module_id))

	# Check prerequisite
	var prereq_id := String(module.get("prerequisite_id"))
	var prereq_met := true
	var prereq_text := ""
	if not prereq_id.is_empty():
		prereq_met = bool(progression.call("has_module", prereq_id))
		if not prereq_met:
			var prereq_module: Resource = progression.call("get_module", prereq_id)
			if prereq_module != null:
				prereq_text = " 需要 [%s]" % String(prereq_module.get("display_name"))

	# Determine if lower levels of same parent are owned (shows upgrade progress)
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

	var button := Button.new()
	button.custom_minimum_size = Vector2(0.0, module_button_min_height)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text = "%sLv%d %s  [%s]\n%s%s" % [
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
		button.add_theme_color_override("font_color", unlocked_module_color)
	elif not prereq_met or not prev_level_owned:
		button.add_theme_color_override("font_color", locked_module_color)
	button.pressed.connect(_on_module_pressed.bind(module_id))
	module_list.add_child(button)


func _on_module_pressed(id: String) -> void:
	var progression = _progression()
	if progression != null:
		progression.call("buy_module", id)


func _clear_container(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _apply_static_text() -> void:
	var title := get_node_or_null("Panel/Margin/Root/Header/TitleBlock/TitleLabel") as Label
	if title != null:
		title.text = "辅助模块树"
	var subtitle := get_node_or_null("Panel/Margin/Root/Header/TitleBlock/SubtitleLabel") as Label
	if subtitle != null:
		subtitle.text = "三级可升级永久加成。购买后每局自动生效。"
	back_button.text = "返回"


func _progression():
	return get_node_or_null("/root/Progression")