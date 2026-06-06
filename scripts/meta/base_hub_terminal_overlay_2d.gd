class_name BaseHubTerminalOverlay2D
extends Node

var config: BaseHubConfig2D
var _transition_tween: Tween
var _closing := false


func configure(p_config: BaseHubConfig2D) -> void:
	config = p_config
	_closing = false


func is_closing() -> bool:
	return _closing


func set_closing(value: bool) -> void:
	_closing = value


func use_split_layout() -> bool:
	return not _resource_bool(config, &"dock_terminal_panels", false) and _resource_bool(config, &"local_terminal_split_layout", true)


func prepare_terminal(terminal: Control, terminal_focus: BaseHubInteractable2D) -> void:
	var dim := terminal.get_node_or_null("Dim") as CanvasItem
	if dim != null:
		dim.visible = false
	var panel := terminal.get_node_or_null("Panel") as Control
	if panel == null or terminal_focus == null:
		return
	if use_split_layout():
		_prepare_split_terminal_layout(terminal)
	var size := terminal_panel_size(terminal_focus)
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT, false)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	panel.custom_minimum_size = size
	panel.size = size
	update_panel_position(terminal, terminal_focus)


func update_panel_position(active_terminal: Control, terminal_focus: BaseHubInteractable2D) -> void:
	if active_terminal == null or terminal_focus == null or not is_instance_valid(terminal_focus):
		return
	var panel := active_terminal.get_node_or_null("Panel") as Control
	if panel == null:
		return
	if use_split_layout():
		panel.position = Vector2.ZERO
		if _transition_tween == null or not _transition_tween.is_valid():
			_layout_active_split_terminal(active_terminal)
		return
	if _resource_bool(config, &"dock_terminal_panels", false):
		panel.position = _docked_terminal_panel_position(panel.size)
		return
	panel.position = _clamped_panel_position(_screen_position(terminal_focus.global_position) + terminal_focus.panel_screen_offset(), panel.size)


func terminal_panel_size(terminal_focus: BaseHubInteractable2D) -> Vector2:
	if use_split_layout():
		return get_viewport().get_visible_rect().size
	if not _resource_bool(config, &"dock_terminal_panels", false):
		return terminal_focus.panel_size()
	var viewport_size := get_viewport().get_visible_rect().size
	var margin := maxf(0.0, _resource_float(config, &"terminal_panel_horizontal_margin", 0.0))
	var max_width := maxf(320.0, _resource_float(config, &"terminal_panel_max_width", viewport_size.x))
	var width := minf(max_width, maxf(320.0, viewport_size.x - margin * 2.0))
	var height := maxf(240.0, _resource_float(config, &"terminal_panel_height", 420.0))
	return Vector2(width, height)


func play_open_animation(terminal: Control) -> void:
	if terminal == null or not is_instance_valid(terminal):
		return
	var panels := _split_terminal_slide_panels(terminal)
	if panels.is_empty():
		return
	kill_transition()
	var duration := maxf(0.01, _resource_float(config, &"local_terminal_slide_seconds", 0.24))
	var offset := maxf(0.0, _resource_float(config, &"local_terminal_slide_offset", 104.0))
	_transition_tween = create_tween()
	_transition_tween.set_parallel(true)
	for i in range(panels.size()):
		var panel := panels[i] as Control
		if panel == null:
			continue
		var target_position := panel.position
		var direction := -1.0 if i == 0 else 1.0
		panel.position = target_position + Vector2(direction * offset, 0.0)
		panel.modulate.a = 0.0
		_transition_tween.tween_property(panel, "position", target_position, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_transition_tween.tween_property(panel, "modulate:a", 1.0, duration * 0.72)
	_transition_tween.set_parallel(false)
	_transition_tween.tween_callback(_clear_transition)


func play_close_animation(terminal: Control, finished: Callable) -> void:
	var panels := _split_terminal_slide_panels(terminal)
	if panels.is_empty():
		finished.call()
		return
	kill_transition()
	var duration := maxf(0.01, _resource_float(config, &"local_terminal_slide_seconds", 0.24))
	var offset := maxf(0.0, _resource_float(config, &"local_terminal_slide_offset", 104.0))
	_transition_tween = create_tween()
	_transition_tween.set_parallel(true)
	for i in range(panels.size()):
		var panel := panels[i] as Control
		if panel == null:
			continue
		var direction := -1.0 if i == 0 else 1.0
		_transition_tween.tween_property(panel, "position", panel.position + Vector2(direction * offset, 0.0), duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_transition_tween.tween_property(panel, "modulate:a", 0.0, duration * 0.8)
	_transition_tween.set_parallel(false)
	_transition_tween.tween_callback(finished)


func kill_transition() -> void:
	if _transition_tween != null and _transition_tween.is_valid():
		_transition_tween.kill()
	_transition_tween = null


func _prepare_split_terminal_layout(terminal: Control) -> void:
	var panel := terminal.get_node_or_null("Panel") as Control
	var body := terminal.get_node_or_null("Panel/Margin/VBox/Body") as HBoxContainer
	if panel == null or body == null:
		return
	panel.clip_contents = true
	var overlay_style := _resource_property(config, &"local_terminal_overlay_panel_style", null) as StyleBox
	if overlay_style != null:
		panel.add_theme_stylebox_override("panel", overlay_style)
	var viewport_size := get_viewport().get_visible_rect().size
	var top_margin := maxf(0.0, _resource_float(config, &"local_terminal_top_margin", 72.0))
	var bottom_margin := maxf(0.0, _resource_float(config, &"local_terminal_bottom_margin", 56.0))
	var margin := terminal.get_node_or_null("Panel/Margin") as MarginContainer
	if margin != null:
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var side_margin_value := int(round(_resource_float(config, &"local_terminal_side_margin", 56.0)))
		margin.add_theme_constant_override("margin_left", side_margin_value)
		margin.add_theme_constant_override("margin_top", int(round(top_margin)))
		margin.add_theme_constant_override("margin_right", side_margin_value)
		margin.add_theme_constant_override("margin_bottom", int(round(bottom_margin)))
	var sizes := _split_layout_sizes(viewport_size)
	var left_width := float(sizes.get("left_width", 420.0))
	var right_width := float(sizes.get("right_width", 430.0))
	body.visible = false
	body.custom_minimum_size = Vector2.ZERO
	var header_height := maxf(0.0, _resource_float(config, &"local_terminal_header_reserved_height", 96.0))
	var body_height := maxf(180.0, viewport_size.y - top_margin - bottom_margin - header_height)
	var side_margin := maxf(0.0, _resource_float(config, &"local_terminal_side_margin", 56.0))
	var overlay := panel.get_node_or_null("SplitOverlay") as Control
	if overlay == null:
		push_warning("BaseHubTerminalOverlay2D: missing Panel/SplitOverlay in %s." % terminal.scene_file_path)
		return
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT, false)
	overlay.offset_left = 0.0
	overlay.offset_top = 0.0
	overlay.offset_right = 0.0
	overlay.offset_bottom = 0.0
	overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	overlay.move_to_front()
	var list_panel := terminal.get_node_or_null("Panel/Margin/VBox/Body/ListPanel") as Control
	if list_panel != null:
		list_panel.custom_minimum_size = Vector2(left_width, 0.0)
		list_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		list_panel.clip_contents = true
		if list_panel.get_parent() != overlay:
			list_panel.reparent(overlay, false)
		list_panel.position = Vector2(side_margin, top_margin + header_height)
		list_panel.size = Vector2(left_width, body_height)
		_configure_split_scroll_area(list_panel, left_width, body_height)
	var detail_panel := terminal.get_node_or_null("Panel/Margin/VBox/Body/DetailPanel") as Control
	if detail_panel != null:
		detail_panel.custom_minimum_size = Vector2(right_width, maxf(140.0, _resource_float(config, &"local_terminal_detail_height", 230.0)))
		detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var info_panel := terminal.get_node_or_null("Panel/Margin/VBox/Body/InfoPanel") as Control
	if info_panel != null:
		info_panel.visible = true
		info_panel.custom_minimum_size = Vector2(right_width, 0.0)
		info_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var right_scroll := overlay.get_node_or_null("RightScroll") as ScrollContainer
	if right_scroll == null:
		push_warning("BaseHubTerminalOverlay2D: missing Panel/SplitOverlay/RightScroll in %s." % terminal.scene_file_path)
		return
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	right_scroll.custom_minimum_size = Vector2(right_width, 0.0)
	right_scroll.clip_contents = true
	right_scroll.position = Vector2(viewport_size.x - side_margin - right_width, top_margin + header_height)
	right_scroll.size = Vector2(right_width, body_height)
	var right_stack := _right_stack_for_terminal(terminal, body, right_scroll)
	if right_stack == null:
		return
	right_stack.custom_minimum_size = Vector2(right_width, 0.0)
	right_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_stack.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	right_stack.add_theme_constant_override("separation", 12)
	if detail_panel != null and detail_panel.get_parent() != right_stack:
		detail_panel.reparent(right_stack, false)
	if info_panel != null and info_panel.get_parent() != right_stack:
		info_panel.reparent(right_stack, false)
	var action_row := terminal.get_node_or_null("Panel/Margin/VBox/ActionRow") as Control
	if action_row != null and action_row.get_parent() != right_stack:
		action_row.reparent(right_stack, false)
	if action_row != null:
		action_row.custom_minimum_size = Vector2(right_width, 0.0)
		action_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_configure_button_strip(action_row)
	var footer := terminal.get_node_or_null("Panel/Margin/VBox/Footer") as Control
	if footer != null and footer.get_parent() != right_stack:
		footer.reparent(right_stack, false)
	if footer != null:
		footer.custom_minimum_size = Vector2(right_width, 0.0)
		footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var spacer := footer.get_node_or_null("Spacer") as Control
		if spacer != null:
			spacer.visible = false
		_configure_button_strip(footer)


func _right_stack_for_terminal(terminal: Control, body: HBoxContainer, right_scroll: ScrollContainer) -> VBoxContainer:
	var right_stack := body.get_node_or_null("RightStack") as VBoxContainer
	if right_stack == null:
		right_stack = terminal.get_node_or_null("Panel/SplitOverlay/RightStack") as VBoxContainer
	if right_stack == null:
		right_stack = right_scroll.get_node_or_null("RightStack") as VBoxContainer
	if right_stack == null:
		push_warning("BaseHubTerminalOverlay2D: missing Panel/SplitOverlay/RightScroll/RightStack in %s." % terminal.scene_file_path)
		return null
	elif right_stack.get_parent() != right_scroll:
		right_stack.reparent(right_scroll, false)
	return right_stack


func _configure_split_scroll_area(list_panel: Control, left_width: float, body_height: float) -> void:
	var scroll := list_panel.get_node_or_null("Margin/VBox/Scroll") as ScrollContainer
	if scroll == null:
		return
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(maxf(0.0, left_width - 32.0), maxf(120.0, body_height * 0.58))
	var list := scroll.get_node_or_null("List") as Control
	if list != null:
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.size_flags_vertical = Control.SIZE_EXPAND_FILL


func _configure_button_strip(strip: Control) -> void:
	for child in strip.get_children():
		var control := child as Control
		if control == null or not control.visible:
			continue
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.custom_minimum_size = Vector2(0.0, control.custom_minimum_size.y)


func _layout_active_split_terminal(active_terminal: Control) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var top_margin := maxf(0.0, _resource_float(config, &"local_terminal_top_margin", 72.0))
	var bottom_margin := maxf(0.0, _resource_float(config, &"local_terminal_bottom_margin", 56.0))
	var header_height := maxf(0.0, _resource_float(config, &"local_terminal_header_reserved_height", 96.0))
	var side_margin := maxf(0.0, _resource_float(config, &"local_terminal_side_margin", 56.0))
	var sizes := _split_layout_sizes(viewport_size)
	var left_width := float(sizes.get("left_width", 420.0))
	var right_width := float(sizes.get("right_width", 430.0))
	var body_height := maxf(180.0, viewport_size.y - top_margin - bottom_margin - header_height)
	var list_panel := active_terminal.get_node_or_null("Panel/SplitOverlay/ListPanel") as Control
	if list_panel != null:
		list_panel.position = Vector2(side_margin, top_margin + header_height)
		list_panel.size = Vector2(left_width, body_height)
		_configure_split_scroll_area(list_panel, left_width, body_height)
	var right_scroll := active_terminal.get_node_or_null("Panel/SplitOverlay/RightScroll") as ScrollContainer
	if right_scroll != null:
		right_scroll.position = Vector2(viewport_size.x - side_margin - right_width, top_margin + header_height)
		right_scroll.size = Vector2(right_width, body_height)
		right_scroll.custom_minimum_size = Vector2(right_width, 0.0)
		var right_stack := right_scroll.get_node_or_null("RightStack") as Control
		if right_stack != null:
			right_stack.custom_minimum_size = Vector2(right_width, 0.0)


func _split_layout_sizes(viewport_size: Vector2) -> Dictionary:
	var left_width := maxf(260.0, _resource_float(config, &"local_terminal_list_width", 420.0))
	var right_width := maxf(280.0, _resource_float(config, &"local_terminal_right_width", 430.0))
	var side_margin := maxf(0.0, _resource_float(config, &"local_terminal_side_margin", 56.0))
	var available_width := maxf(0.0, viewport_size.x - side_margin * 2.0)
	var min_gap := maxf(0.0, _resource_float(config, &"local_terminal_min_center_gap", 120.0))
	if left_width + right_width + min_gap > available_width:
		var fit_scale := maxf(0.72, (available_width - min_gap) / maxf(1.0, left_width + right_width))
		left_width = maxf(260.0, floorf(left_width * fit_scale))
		right_width = maxf(300.0, floorf(right_width * fit_scale))
	return {
		"left_width": left_width,
		"right_width": right_width,
	}


func _split_terminal_slide_panels(terminal: Control) -> Array:
	var panels: Array = []
	var left := terminal.get_node_or_null("Panel/SplitOverlay/ListPanel") as Control
	if left == null:
		left = terminal.get_node_or_null("Panel/Margin/VBox/Body/ListPanel") as Control
	var right := terminal.get_node_or_null("Panel/SplitOverlay/RightScroll") as Control
	if right == null:
		right = terminal.get_node_or_null("Panel/SplitOverlay/RightStack") as Control
	if right == null:
		right = terminal.get_node_or_null("Panel/Margin/VBox/Body/RightStack") as Control
	if left != null:
		panels.append(left)
	if right != null:
		panels.append(right)
	return panels


func _docked_terminal_panel_position(size: Vector2) -> Vector2:
	var viewport_size := get_viewport().get_visible_rect().size
	var bottom := maxf(0.0, _resource_float(config, &"terminal_panel_bottom_margin", 0.0))
	return Vector2(
		roundf((viewport_size.x - size.x) * 0.5),
		roundf(viewport_size.y - size.y - bottom)
	)


func _clamped_panel_position(position: Vector2, size: Vector2) -> Vector2:
	var viewport_size := get_viewport().get_visible_rect().size
	return Vector2(
		clampf(position.x, 24.0, maxf(24.0, viewport_size.x - size.x - 24.0)),
		clampf(position.y, 24.0, maxf(24.0, viewport_size.y - size.y - 24.0))
	)


func _screen_position(world_position: Vector2) -> Vector2:
	if get_viewport() == null:
		return world_position
	return get_viewport().get_canvas_transform() * world_position


func _clear_transition() -> void:
	_transition_tween = null


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_bool(resource: Resource, property: StringName, fallback: bool) -> bool:
	return bool(_resource_property(resource, property, fallback))


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(resource, property, fallback))
