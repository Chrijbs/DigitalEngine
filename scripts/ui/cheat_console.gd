extends CanvasLayer

var main_ref: Node2D = null

var panel: PanelContainer
var layout: VBoxContainer
var title_label: Label
var god_mode_btn: Button
var full_health_btn: Button
var full_energy_btn: Button
var add_time_btn: Button
var trigger_ult_btn: Button
var skip_wave_btn: Button
var trigger_boss_btn: Button
var diff_up_btn: Button
var diff_down_btn: Button
var diff_label: Label
var close_btn: Button

func _ready() -> void:
	layer = 128 # High layer to render on top of HUD and overlays

	# Create a dark semi-transparent panel with a bright cyan border (frosted glass/neon sci-fi look)
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = Color(0.04, 0.08, 0.15, 0.85) # semi-transparent navy dark blue
	style_box.border_color = Color(0.0, 0.8, 1.0, 0.8) # neon cyan border
	style_box.border_width_left = 2
	style_box.border_width_top = 2
	style_box.border_width_right = 2
	style_box.border_width_bottom = 2
	style_box.corner_radius_top_left = 12
	style_box.corner_radius_top_right = 12
	style_box.corner_radius_bottom_left = 12
	style_box.corner_radius_bottom_right = 12
	style_box.content_margin_left = 16
	style_box.content_margin_top = 16
	style_box.content_margin_right = 16
	style_box.content_margin_bottom = 16
	style_box.shadow_color = Color(0, 0.5, 0.7, 0.15)
	style_box.shadow_size = 12

	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_box)
	panel.custom_minimum_size = Vector2(300, 560)
	# Position at the right side of the screen
	panel.position = Vector2(1580, 80)
	add_child(panel)

	# VBoxContainer for controls layout
	layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	# Title Label
	title_label = Label.new()
	title_label.text = "DEBUG CHEAT CONSOLE"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title_settings := LabelSettings.new()
	title_settings.font_color = Color(0.0, 0.9, 1.0)
	title_settings.font_size = 18
	title_label.label_settings = title_settings
	layout.add_child(title_label)

	# Add a separator
	var sep := HSeparator.new()
	layout.add_child(sep)

	# 1. God Mode Toggle Button
	god_mode_btn = _create_styled_button("Toggle God Mode (无敌: OFF)", Color(1.0, 0.3, 0.3))
	god_mode_btn.pressed.connect(_on_god_mode_pressed)
	layout.add_child(god_mode_btn)
	_update_god_mode_button_text()

	# 2. Heal Player Button
	full_health_btn = _create_styled_button("Full Health (回满生命)", Color(0.2, 0.9, 0.4))
	full_health_btn.pressed.connect(_on_full_health_pressed)
	layout.add_child(full_health_btn)

	# 3. Add Energy Button
	full_energy_btn = _create_styled_button("Full Energy (加满能量)", Color(0.9, 0.9, 0.2))
	full_energy_btn.pressed.connect(_on_full_energy_pressed)
	layout.add_child(full_energy_btn)

	# 4. Trigger Time Burst Button
	trigger_ult_btn = _create_styled_button("Trigger Ultimate (释放大招)", Color(0.8, 0.2, 1.0))
	trigger_ult_btn.pressed.connect(_on_trigger_ult_pressed)
	layout.add_child(trigger_ult_btn)

	# 5. Add Time Button
	add_time_btn = _create_styled_button("Add Time +10s (增加时间)", Color(0.2, 0.8, 1.0))
	add_time_btn.pressed.connect(_on_add_time_pressed)
	layout.add_child(add_time_btn)

	# 6. Skip Wave Button
	skip_wave_btn = _create_styled_button("Skip Wave (跳过波次)", Color(0.9, 0.5, 0.1))
	skip_wave_btn.pressed.connect(_on_skip_wave_pressed)
	layout.add_child(skip_wave_btn)

	# 6.5. Trigger Boss Fight Button
	trigger_boss_btn = _create_styled_button("Trigger Boss (开启Boss战)", Color(1.0, 0.35, 0.35))
	trigger_boss_btn.pressed.connect(_on_trigger_boss_pressed)
	layout.add_child(trigger_boss_btn)

	# 7. Difficulty adjustments container
	var diff_box := HBoxContainer.new()
	diff_box.add_theme_constant_override("separation", 8)
	
	diff_down_btn = _create_styled_button("-", Color(0.5, 0.8, 1.0))
	diff_down_btn.custom_minimum_size = Vector2(40, 0)
	diff_down_btn.pressed.connect(_on_diff_down_pressed)
	diff_box.add_child(diff_down_btn)

	diff_label = Label.new()
	diff_label.text = "Level: 0"
	diff_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diff_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var diff_label_settings := LabelSettings.new()
	diff_label_settings.font_color = Color(1.0, 1.0, 1.0)
	diff_label_settings.font_size = 14
	diff_label.label_settings = diff_label_settings
	diff_box.add_child(diff_label)

	diff_up_btn = _create_styled_button("+", Color(0.5, 0.8, 1.0))
	diff_up_btn.custom_minimum_size = Vector2(40, 0)
	diff_up_btn.pressed.connect(_on_diff_up_pressed)
	diff_box.add_child(diff_up_btn)

	layout.add_child(diff_box)
	_update_diff_label()

	# Add a separator
	var sep2 := HSeparator.new()
	layout.add_child(sep2)

	# Close Button
	close_btn = _create_styled_button("Close Console [F3]", Color(0.6, 0.6, 0.6))
	close_btn.pressed.connect(func(): visible = false)
	layout.add_child(close_btn)

func _process(_delta: float) -> void:
	# Keep display in sync with main state
	_update_diff_label()
	_update_god_mode_button_text()

func _create_styled_button(btn_text: String, text_color: Color) -> Button:
	var btn := Button.new()
	btn.text = btn_text
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.custom_minimum_size.y = 36

	# Normal style
	var style_normal := StyleBoxFlat.new()
	style_normal.bg_color = Color(0.1, 0.16, 0.26, 0.6)
	style_normal.border_color = text_color * 0.7
	style_normal.border_width_left = 1
	style_normal.border_width_top = 1
	style_normal.border_width_right = 1
	style_normal.border_width_bottom = 1
	style_normal.corner_radius_top_left = 6
	style_normal.corner_radius_top_right = 6
	style_normal.corner_radius_bottom_left = 6
	style_normal.corner_radius_bottom_right = 6
	btn.add_theme_stylebox_override("normal", style_normal)

	# Hover style
	var style_hover := StyleBoxFlat.new()
	style_hover.bg_color = Color(0.15, 0.22, 0.35, 0.8)
	style_hover.border_color = text_color
	style_hover.border_width_left = 1
	style_hover.border_width_top = 1
	style_hover.border_width_right = 1
	style_hover.border_width_bottom = 1
	style_hover.corner_radius_top_left = 6
	style_hover.corner_radius_top_right = 6
	style_hover.corner_radius_bottom_left = 6
	style_hover.corner_radius_bottom_right = 6
	btn.add_theme_stylebox_override("hover", style_hover)

	# Pressed style
	var style_pressed := StyleBoxFlat.new()
	style_pressed.bg_color = Color(0.05, 0.1, 0.18, 0.9)
	style_pressed.border_color = text_color * 1.2
	style_pressed.border_width_left = 2
	style_pressed.border_width_top = 2
	style_pressed.border_width_right = 2
	style_pressed.border_width_bottom = 2
	style_pressed.corner_radius_top_left = 6
	style_pressed.corner_radius_top_right = 6
	style_pressed.corner_radius_bottom_left = 6
	style_pressed.corner_radius_bottom_right = 6
	btn.add_theme_stylebox_override("pressed", style_pressed)

	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color * 1.1)
	btn.add_theme_color_override("font_pressed_color", text_color * 1.2)
	btn.add_theme_font_size_override("font_size", 13)

	return btn

func _update_god_mode_button_text() -> void:
	if main_ref == null or god_mode_btn == null:
		return
	if main_ref.god_mode:
		god_mode_btn.text = "Toggle God Mode (无敌: ON)"
		god_mode_btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	else:
		god_mode_btn.text = "Toggle God Mode (无敌: OFF)"
		god_mode_btn.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))

func _update_diff_label() -> void:
	if main_ref == null or diff_label == null:
		return
	diff_label.text = "Level: %d" % main_ref.skill_difficulty_level

func _on_god_mode_pressed() -> void:
	if main_ref != null:
		main_ref.god_mode = not main_ref.god_mode
		_update_god_mode_button_text()
		if main_ref.god_mode:
			main_ref.call("_add_floaty_text", "无敌开启", main_ref.player_position, Color(1.0, 0.9, 0.3))
		else:
			main_ref.call("_add_floaty_text", "无敌关闭", main_ref.player_position, Color(1.0, 0.3, 0.3))

func _on_full_health_pressed() -> void:
	if main_ref != null:
		main_ref.lives = main_ref.max_lives
		main_ref.call("_add_floaty_text", "生命回满", main_ref.player_position, Color(0.2, 0.9, 0.4))

func _on_full_energy_pressed() -> void:
	if main_ref != null:
		main_ref.energy = main_ref.max_energy
		main_ref.call("_add_floaty_text", "能量全满", main_ref.player_position, Color(0.9, 0.9, 0.2))

func _on_trigger_ult_pressed() -> void:
	if main_ref != null:
		if main_ref.energy >= main_ref.max_energy:
			main_ref.call("_trigger_time_burst")
		else:
			main_ref.energy = main_ref.max_energy
			main_ref.call("_trigger_time_burst")

func _on_add_time_pressed() -> void:
	if main_ref != null:
		main_ref.time_left = minf(main_ref.time_left + 10.0, main_ref.max_time_seconds)
		main_ref.call("_add_floaty_text", "时间 +10s", main_ref.player_position, Color(0.2, 0.8, 1.0))

func _on_skip_wave_pressed() -> void:
	if main_ref != null:
		main_ref.call("_select_next_formation")
		main_ref.call("_add_floaty_text", "跳过波次", main_ref.player_position, Color(0.9, 0.5, 0.1))

func _on_trigger_boss_pressed() -> void:
	if main_ref != null:
		main_ref.call("_trigger_boss_fight")
		main_ref.call("_add_floaty_text", "BOSS战开启!", main_ref.player_position, Color(1.0, 0.35, 0.35))

func _on_diff_down_pressed() -> void:
	if main_ref != null:
		main_ref.skill_difficulty_level = maxi(0, main_ref.skill_difficulty_level - 1)
		_update_diff_label()
		main_ref.call("_add_floaty_text", "等级 -1", main_ref.player_position, Color(0.5, 0.8, 1.0))

func _on_diff_up_pressed() -> void:
	if main_ref != null:
		main_ref.skill_difficulty_level = main_ref.skill_difficulty_level + 1
		_update_diff_label()
		main_ref.call("_add_floaty_text", "等级 +1", main_ref.player_position, Color(0.5, 0.8, 1.0))
