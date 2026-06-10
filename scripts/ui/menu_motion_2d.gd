class_name MenuMotion2D
extends RefCounted

const DEFAULT_CONFIG := preload("res://data/ui/menu_motion_default.tres")
const META_TWEEN := &"_menu_motion_tween"
const META_WIRED := &"_menu_motion_wired"
const META_HOVERED := &"_menu_motion_hovered"
const META_BASE_POSITION := &"_menu_motion_base_position"


static func panel_in(owner: Node, control: Control, config: Resource = null) -> void:
	_play_in(owner, control, config, &"panel_in_seconds", 0.18, &"panel_scale_from", 0.985)


static func panel_out(owner: Node, control: Control, config: Resource = null, finished := Callable()) -> void:
	if not _enabled(config) or control == null:
		if control != null:
			control.visible = false
		if finished.is_valid():
			finished.call()
		return
	var duration_value := _duration(config, &"panel_out_seconds", 0.14)
	if duration_value <= 0.0:
		control.visible = false
		if finished.is_valid():
			finished.call()
		return
	_prepare_pivot(control)
	var tween := _start_tween(owner, control)
	tween.set_parallel(true)
	tween.tween_property(control, "modulate:a", 0.0, duration_value)
	tween.tween_property(control, "scale", Vector2.ONE * _float(config, &"panel_scale_from", 0.985), duration_value).set_trans(_transition(config)).set_ease(Tween.EASE_IN)
	tween.set_parallel(false)
	tween.tween_callback(_hide_after_panel_out.bind(control, finished))


static func side_panel_in(owner: Node, control: Control, config: Resource = null) -> void:
	if not _enabled(config) or control == null:
		return
	var duration_value := _duration(config, &"side_panel_in_seconds", 0.22)
	if duration_value <= 0.0:
		control.visible = true
		control.position.x = 0.0
		control.modulate.a = 1.0
		return
	control.visible = true
	control.modulate.a = 0.0
	control.position.x = -_control_width(control) - _float(config, &"side_panel_offset_pixels", 36.0)
	var tween := _start_tween(owner, control)
	tween.set_parallel(true)
	tween.tween_property(control, "position:x", 0.0, duration_value).set_trans(_transition(config)).set_ease(_ease(config))
	tween.tween_property(control, "modulate:a", 1.0, duration_value * 0.75)


static func side_panel_out(owner: Node, control: Control, config: Resource = null, finished := Callable()) -> void:
	if not _enabled(config) or control == null:
		if control != null:
			control.visible = false
		if finished.is_valid():
			finished.call()
		return
	var duration_value := _duration(config, &"side_panel_out_seconds", 0.16)
	if duration_value <= 0.0:
		control.visible = false
		control.position.x = 0.0
		control.modulate.a = 1.0
		if finished.is_valid():
			finished.call()
		return
	var target_x := -_control_width(control) - _float(config, &"side_panel_offset_pixels", 36.0)
	var tween := _start_tween(owner, control)
	tween.set_parallel(true)
	tween.tween_property(control, "position:x", target_x, duration_value).set_trans(_transition(config)).set_ease(Tween.EASE_IN)
	tween.tween_property(control, "modulate:a", 0.0, duration_value * 0.9)
	tween.set_parallel(false)
	tween.tween_callback(_restore_side_panel_after_out.bind(control, finished))


static func backdrop_in(owner: Node, control: Control, config: Resource = null) -> void:
	_fade_control(owner, control, 1.0, config, true)


static func backdrop_out(owner: Node, control: Control, config: Resource = null, finished := Callable()) -> void:
	_fade_control(owner, control, 0.0, config, false, finished)


static func bottom_overlay_in(owner: Node, overlay: Control, panel: Control, rest_position: Vector2, offscreen_position: Vector2, duration_value: float, _motion_config: Resource = null) -> Tween:
	if owner == null or overlay == null or duration_value <= 0.0:
		return null
	overlay.modulate.a = 0.0
	if panel != null:
		panel.modulate.a = 0.0
		panel.position = offscreen_position
	var tween := owner.create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_parallel(true)
	tween.tween_property(overlay, "modulate:a", 1.0, duration_value).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if panel != null:
		tween.tween_property(panel, "modulate:a", 1.0, duration_value).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(panel, "position", rest_position, duration_value).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tween


static func bottom_overlay_out(owner: Node, overlay: Control, panel: Control, offscreen_position: Vector2, duration_value: float, _motion_config: Resource = null, finished := Callable()) -> Tween:
	if owner == null or overlay == null or duration_value <= 0.0:
		if finished.is_valid():
			finished.call()
		return null
	var tween := owner.create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_parallel(true)
	tween.tween_property(overlay, "modulate:a", 0.0, duration_value).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if panel != null:
		tween.tween_property(panel, "modulate:a", 0.0, duration_value).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tween.tween_property(panel, "position", offscreen_position, duration_value).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if finished.is_valid():
		tween.finished.connect(finished)
	return tween


static func secondary_panel_in(owner: Node, control: Control, config: Resource = null, delay := -1.0) -> void:
	if not _enabled(config) or control == null:
		return
	var duration_value := _duration(config, &"secondary_panel_in_seconds", 0.18)
	if duration_value <= 0.0:
		control.visible = true
		control.position = _base_position(control)
		control.modulate.a = 1.0
		return
	var start_delay := _float(config, &"secondary_panel_delay_seconds", 0.11) if delay < 0.0 else delay
	var base_position := _base_position(control)
	control.visible = true
	control.modulate.a = 0.0
	control.position = base_position + Vector2(-_float(config, &"secondary_panel_offset_pixels", 120.0), 0.0)
	var tween := _start_tween(owner, control)
	tween.set_parallel(true)
	tween.tween_property(control, "position", base_position, duration_value).set_delay(start_delay).set_trans(_transition(config)).set_ease(_ease(config))
	tween.tween_property(control, "modulate:a", 1.0, duration_value * 0.8).set_delay(start_delay)


static func secondary_panel_out(owner: Node, control: Control, config: Resource = null, finished := Callable()) -> void:
	if not _enabled(config) or control == null:
		if control != null:
			control.visible = false
		if finished.is_valid():
			finished.call()
		return
	var duration_value := _duration(config, &"secondary_panel_out_seconds", 0.14)
	var base_position := _base_position(control)
	if duration_value <= 0.0:
		control.visible = false
		control.position = base_position
		control.modulate.a = 1.0
		if finished.is_valid():
			finished.call()
		return
	var target_position := base_position + Vector2(-_float(config, &"secondary_panel_offset_pixels", 120.0), 0.0)
	var tween := _start_tween(owner, control)
	tween.set_parallel(true)
	tween.tween_property(control, "position", target_position, duration_value).set_trans(_transition(config)).set_ease(Tween.EASE_IN)
	tween.tween_property(control, "modulate:a", 0.0, duration_value * 0.9)
	tween.set_parallel(false)
	tween.tween_callback(_restore_secondary_panel_after_out.bind(control, base_position, finished))


static func content_switch(owner: Node, control: Control, config: Resource = null) -> void:
	_play_in(owner, control, config, &"content_switch_seconds", 0.14, &"content_switch_scale_from", 0.99)


static func row_enter(owner: Node, control: Control, config: Resource = null, index := 0) -> void:
	_row_enter(owner, control, config, index, &"row_enter_seconds", 0.12)


static func loot_row_enter(owner: Node, control: Control, config: Resource = null, index := 0) -> void:
	_row_enter(owner, control, config, index, &"loot_row_enter_seconds", 0.12)


static func _row_enter(owner: Node, control: Control, config: Resource, index: int, duration_property: StringName, fallback_duration: float) -> void:
	if not _enabled(config):
		return
	var duration_value := _duration(config, duration_property, fallback_duration)
	if duration_value <= 0.0:
		return
	_prepare_pivot(control)
	control.visible = true
	control.modulate.a = 0.0
	control.scale = Vector2.ONE * _float(config, &"row_enter_scale_from", 0.985)
	var tween := _start_tween(owner, control)
	tween.set_parallel(true)
	var delay := maxf(0.0, _float(config, &"row_enter_stagger_seconds", 0.018)) * float(maxi(0, index))
	tween.tween_property(control, "modulate:a", 1.0, duration_value).set_delay(delay)
	tween.tween_property(control, "scale", Vector2.ONE, duration_value).set_delay(delay).set_trans(_transition(config)).set_ease(_ease(config))


static func row_focus(owner: Node, control: Control, focused: bool, config: Resource = null) -> void:
	if not _enabled(config) or control == null:
		return
	if control is BaseButton and control.disabled:
		focused = false
	var duration_value := _duration(config, &"row_focus_seconds", 0.09)
	if duration_value <= 0.0:
		control.scale = Vector2.ONE
		return
	_prepare_pivot(control)
	control.modulate.a = 1.0
	var target := Vector2.ONE * (_float(config, &"row_focus_scale", 1.012) if focused else 1.0)
	var tween := _start_tween(owner, control)
	tween.tween_property(control, "scale", target, duration_value).set_trans(_transition(config)).set_ease(_ease(config))


static func button_press(owner: Node, control: Control, config: Resource = null) -> void:
	_pulse(owner, control, config, &"button_press_seconds", 0.1, &"button_press_scale", 0.985)


static func success_pulse(owner: Node, control: Control, config: Resource = null) -> void:
	_pulse(owner, control, config, &"success_pulse_seconds", 0.18, &"success_pulse_scale", 1.035)


static func invalid_pulse(owner: Node, control: Control, config: Resource = null) -> void:
	_pulse(owner, control, config, &"invalid_pulse_seconds", 0.14, &"invalid_pulse_scale", 1.025)


static func count_label(owner: Node, label: Label, from_value: int, to_value: int, format := "%d", config: Resource = null) -> void:
	if label == null:
		return
	var duration_value := _duration(config, &"number_count_seconds", 0.45)
	if not _enabled(config) or duration_value <= 0.0:
		_set_count_label(label, to_value, format)
		return
	var tween := _start_tween(owner, label)
	tween.tween_method(func(value: float) -> void:
		_set_count_label(label, int(round(value)), format),
		float(from_value),
		float(to_value),
		duration_value
	).set_trans(_transition(config)).set_ease(_ease(config))


static func wire_button(owner: Node, button: BaseButton, config: Resource = null) -> void:
	if owner == null or button == null or bool(button.get_meta(META_WIRED, false)):
		return
	button.set_meta(META_WIRED, true)
	button.mouse_entered.connect(func() -> void:
		button.set_meta(META_HOVERED, true)
		row_focus(owner, button, true, config)
	)
	button.mouse_exited.connect(func() -> void:
		button.set_meta(META_HOVERED, false)
		row_focus(owner, button, button.has_focus(), config)
	)
	button.focus_entered.connect(func() -> void:
		row_focus(owner, button, true, config)
	)
	button.focus_exited.connect(func() -> void:
		row_focus(owner, button, bool(button.get_meta(META_HOVERED, false)), config)
	)
	button.pressed.connect(func() -> void:
		button_press(owner, button, config)
	)


static func duration(config: Resource, property: StringName, fallback: float) -> float:
	return _duration(config, property, fallback)


static func _play_in(owner: Node, control: Control, config: Resource, duration_property: StringName, fallback_duration: float, scale_property: StringName, fallback_scale: float) -> void:
	if not _enabled(config) or control == null:
		return
	var duration_value := _duration(config, duration_property, fallback_duration)
	if duration_value <= 0.0:
		control.visible = true
		control.modulate.a = 1.0
		control.scale = Vector2.ONE
		return
	_prepare_pivot(control)
	control.visible = true
	control.modulate.a = 0.0
	control.scale = Vector2.ONE * _float(config, scale_property, fallback_scale)
	var tween := _start_tween(owner, control)
	tween.set_parallel(true)
	tween.tween_property(control, "modulate:a", 1.0, duration_value)
	tween.tween_property(control, "scale", Vector2.ONE, duration_value).set_trans(_transition(config)).set_ease(_ease(config))


static func _pulse(owner: Node, control: Control, config: Resource, duration_property: StringName, fallback_duration: float, scale_property: StringName, fallback_scale: float) -> void:
	if not _enabled(config) or control == null:
		return
	var duration_value := _duration(config, duration_property, fallback_duration)
	if duration_value <= 0.0:
		return
	_prepare_pivot(control)
	control.modulate.a = 1.0
	var tween := _start_tween(owner, control)
	tween.tween_property(control, "scale", Vector2.ONE * _float(config, scale_property, fallback_scale), duration_value * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "scale", Vector2.ONE, duration_value * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


static func _hide_after_panel_out(control: Control, finished: Callable) -> void:
	if control != null:
		control.visible = false
		control.modulate.a = 1.0
		control.scale = Vector2.ONE
	if finished.is_valid():
		finished.call()


static func _restore_side_panel_after_out(control: Control, finished: Callable) -> void:
	if control != null:
		control.visible = false
		control.position.x = 0.0
		control.modulate.a = 1.0
	if finished.is_valid():
		finished.call()


static func _restore_secondary_panel_after_out(control: Control, base_position: Vector2, finished: Callable) -> void:
	if control != null:
		control.visible = false
		control.position = base_position
		control.modulate.a = 1.0
	if finished.is_valid():
		finished.call()


static func _fade_control(owner: Node, control: Control, target_alpha: float, config: Resource, show_before := true, finished := Callable()) -> void:
	if control == null:
		if finished.is_valid():
			finished.call()
		return
	if not _enabled(config):
		control.visible = target_alpha > 0.0
		control.modulate.a = 1.0
		if finished.is_valid():
			finished.call()
		return
	var duration_value := _duration(config, &"backdrop_fade_seconds", 0.16)
	if show_before:
		control.visible = true
		control.modulate.a = 0.0
	if duration_value <= 0.0:
		control.modulate.a = target_alpha
		control.visible = target_alpha > 0.0
		if finished.is_valid():
			finished.call()
		return
	var tween := _start_tween(owner, control)
	tween.tween_property(control, "modulate:a", target_alpha, duration_value).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if target_alpha <= 0.0 or finished.is_valid():
		tween.tween_callback(_finish_fade_control.bind(control, target_alpha, finished))


static func _finish_fade_control(control: Control, target_alpha: float, finished: Callable) -> void:
	if control != null and target_alpha <= 0.0:
		control.visible = false
		control.modulate.a = 1.0
	if finished.is_valid():
		finished.call()


static func _set_count_label(label: Label, value: int, format: String) -> void:
	if format == "":
		label.text = str(value)
		return
	label.text = format % value


static func _start_tween(owner: Node, control: Control) -> Tween:
	if control.has_meta(META_TWEEN):
		var previous = control.get_meta(META_TWEEN)
		if previous is Tween and previous.is_valid():
			previous.kill()
	var tween := owner.create_tween()
	control.set_meta(META_TWEEN, tween)
	return tween


static func _prepare_pivot(control: Control) -> void:
	if control == null:
		return
	control.pivot_offset = control.size * 0.5


static func _control_width(control: Control) -> float:
	if control == null:
		return 0.0
	return maxf(control.size.x, control.custom_minimum_size.x)


static func _base_position(control: Control) -> Vector2:
	if control == null:
		return Vector2.ZERO
	if not control.has_meta(META_BASE_POSITION):
		control.set_meta(META_BASE_POSITION, control.position)
	var value = control.get_meta(META_BASE_POSITION)
	return value if value is Vector2 else control.position


static func _enabled(config: Resource) -> bool:
	var resolved := _resolved_config(config)
	return bool(resolved.get(&"enabled")) if resolved != null and resolved.get(&"enabled") != null else true


static func _duration(config: Resource, property: StringName, fallback: float) -> float:
	return maxf(0.0, _float(config, property, fallback) * maxf(0.0, _float(config, &"reduced_motion_multiplier", 1.0)))


static func _float(config: Resource, property: StringName, fallback: float) -> float:
	var resolved := _resolved_config(config)
	if resolved == null:
		return fallback
	var value = resolved.get(property)
	return float(value) if value != null else fallback


static func _transition(config: Resource) -> Tween.TransitionType:
	var value := String(_resolved_config(config).get(&"default_transition") if _resolved_config(config) != null else "cubic")
	match value:
		"linear":
			return Tween.TRANS_LINEAR
		"sine":
			return Tween.TRANS_SINE
		"quad":
			return Tween.TRANS_QUAD
		"quart":
			return Tween.TRANS_QUART
		"quint":
			return Tween.TRANS_QUINT
		"expo":
			return Tween.TRANS_EXPO
		"back":
			return Tween.TRANS_BACK
	return Tween.TRANS_CUBIC


static func _ease(config: Resource) -> Tween.EaseType:
	var value := String(_resolved_config(config).get(&"default_ease") if _resolved_config(config) != null else "out")
	match value:
		"in":
			return Tween.EASE_IN
		"in_out":
			return Tween.EASE_IN_OUT
	return Tween.EASE_OUT


static func _resolved_config(config: Resource) -> Resource:
	return config if config != null else DEFAULT_CONFIG
