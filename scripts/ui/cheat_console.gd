extends CanvasLayer

var main_ref: Node2D = null

# ── Exported style colors (artist-tunable) ──
@export_group("Panel Style")
@export var panel_bg_color := Color(0.04, 0.08, 0.15, 0.85)
@export var panel_border_color := Color(0.0, 0.8, 1.0, 0.8)
@export var panel_corner_radius := 12
@export var panel_shadow_color := Color(0, 0.5, 0.7, 0.15)
@export var panel_shadow_size := 12

@export_group("Button Base Style")
@export var btn_bg_color := Color(0.1, 0.16, 0.26, 0.6)
@export var btn_bg_hover_color := Color(0.15, 0.22, 0.35, 0.8)
@export var btn_bg_pressed_color := Color(0.05, 0.1, 0.18, 0.9)
@export var btn_corner_radius := 6
@export var btn_font_size := 13

@export_group("Title Style")
@export var title_font_color := Color(0.0, 0.9, 1.0)
@export var title_font_size := 18

@export_group("Diff Label Style")
@export var diff_font_color := Color(1.0, 1.0, 1.0)
@export var diff_font_size := 14

@export_group("Button Accent Colors (per-button emphasis)")
@export var accent_god_mode := Color(1.0, 0.3, 0.3)
@export var accent_full_health := Color(0.2, 0.9, 0.4)
@export var accent_full_energy := Color(0.9, 0.9, 0.2)
@export var accent_trigger_ultimate := Color(0.8, 0.2, 1.0)
@export var accent_add_time := Color(0.2, 0.8, 1.0)
@export var accent_skip_wave := Color(0.9, 0.5, 0.1)
@export var accent_trigger_boss := Color(1.0, 0.35, 0.35)
@export var accent_diff_control := Color(0.5, 0.8, 1.0)
@export var accent_close := Color(0.6, 0.6, 0.6)

# ── Scene node references ──
@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/VBox/Title
@onready var god_mode_btn: Button = $Panel/VBox/GodModeBtn
@onready var full_health_btn: Button = $Panel/VBox/FullHealthBtn
@onready var full_energy_btn: Button = $Panel/VBox/FullEnergyBtn
@onready var trigger_ult_btn: Button = $Panel/VBox/TriggerUltBtn
@onready var add_time_btn: Button = $Panel/VBox/AddTimeBtn
@onready var skip_wave_btn: Button = $Panel/VBox/SkipWaveBtn
@onready var trigger_boss_btn: Button = $Panel/VBox/TriggerBossBtn
@onready var diff_down_btn: Button = $Panel/VBox/DiffBox/DiffDownBtn
@onready var diff_up_btn: Button = $Panel/VBox/DiffBox/DiffUpBtn
@onready var diff_label: Label = $Panel/VBox/DiffBox/DiffLabel
@onready var close_btn: Button = $Panel/VBox/CloseBtn


func _ready() -> void:
	layer = 128

	_apply_panel_style()
	_apply_title_style()
	_apply_diff_label_style()

	# Assign button texts and connections
	god_mode_btn.text = "Toggle God Mode (无敌: OFF)"
	god_mode_btn.pressed.connect(_on_god_mode_pressed)
	_setup_button_style(god_mode_btn, accent_god_mode)

	full_health_btn.text = "Full Health (回满生命)"
	full_health_btn.pressed.connect(_on_full_health_pressed)
	_setup_button_style(full_health_btn, accent_full_health)

	full_energy_btn.text = "Full Energy (加满能量)"
	full_energy_btn.pressed.connect(_on_full_energy_pressed)
	_setup_button_style(full_energy_btn, accent_full_energy)

	trigger_ult_btn.text = "Trigger Ultimate (释放大招)"
	trigger_ult_btn.pressed.connect(_on_trigger_ult_pressed)
	_setup_button_style(trigger_ult_btn, accent_trigger_ultimate)

	add_time_btn.text = "Add Time +10s (增加时间)"
	add_time_btn.pressed.connect(_on_add_time_pressed)
	_setup_button_style(add_time_btn, accent_add_time)

	skip_wave_btn.text = "Skip Wave (跳过波次)"
	skip_wave_btn.pressed.connect(_on_skip_wave_pressed)
	_setup_button_style(skip_wave_btn, accent_skip_wave)

	trigger_boss_btn.text = "Trigger Boss (开启Boss战)"
	trigger_boss_btn.pressed.connect(_on_trigger_boss_pressed)
	_setup_button_style(trigger_boss_btn, accent_trigger_boss)

	# Diff buttons
	_setup_button_style(diff_down_btn, accent_diff_control)
	diff_down_btn.pressed.connect(_on_diff_down_pressed)
	_setup_button_style(diff_up_btn, accent_diff_control)
	diff_up_btn.pressed.connect(_on_diff_up_pressed)

	close_btn.text = "Close Console [F3]"
	close_btn.pressed.connect(func(): visible = false)
	_setup_button_style(close_btn, accent_close)

	_update_god_mode_button_text()
	_update_diff_label()


func _process(_delta: float) -> void:
	_update_diff_label()
	_update_god_mode_button_text()


# ── Style application helpers ──

func _apply_panel_style() -> void:
	var style_box := StyleBoxFlat.new()
	style_box.bg_color = panel_bg_color
	style_box.border_color = panel_border_color
	style_box.border_width_left = 2
	style_box.border_width_top = 2
	style_box.border_width_right = 2
	style_box.border_width_bottom = 2
	style_box.corner_radius_top_left = panel_corner_radius
	style_box.corner_radius_top_right = panel_corner_radius
	style_box.corner_radius_bottom_left = panel_corner_radius
	style_box.corner_radius_bottom_right = panel_corner_radius
	style_box.content_margin_left = 16
	style_box.content_margin_top = 16
	style_box.content_margin_right = 16
	style_box.content_margin_bottom = 16
	style_box.shadow_color = panel_shadow_color
	style_box.shadow_size = panel_shadow_size
	panel.add_theme_stylebox_override("panel", style_box)


func _apply_title_style() -> void:
	var title_settings := LabelSettings.new()
	title_settings.font_color = title_font_color
	title_settings.font_size = title_font_size
	title_label.label_settings = title_settings


func _apply_diff_label_style() -> void:
	var diff_settings := LabelSettings.new()
	diff_settings.font_color = diff_font_color
	diff_settings.font_size = diff_font_size
	diff_label.label_settings = diff_settings


func _setup_button_style(btn: Button, text_color: Color) -> void:
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var style_normal := StyleBoxFlat.new()
	style_normal.bg_color = btn_bg_color
	style_normal.border_color = text_color * 0.7
	style_normal.border_width_left = 1
	style_normal.border_width_top = 1
	style_normal.border_width_right = 1
	style_normal.border_width_bottom = 1
	style_normal.set_corner_radius_all(btn_corner_radius)
	btn.add_theme_stylebox_override("normal", style_normal)

	var style_hover := StyleBoxFlat.new()
	style_hover.bg_color = btn_bg_hover_color
	style_hover.border_color = text_color
	style_hover.border_width_left = 1
	style_hover.border_width_top = 1
	style_hover.border_width_right = 1
	style_hover.border_width_bottom = 1
	style_hover.set_corner_radius_all(btn_corner_radius)
	btn.add_theme_stylebox_override("hover", style_hover)

	var style_pressed := StyleBoxFlat.new()
	style_pressed.bg_color = btn_bg_pressed_color
	style_pressed.border_color = text_color * 1.2
	style_pressed.border_width_left = 2
	style_pressed.border_width_top = 2
	style_pressed.border_width_right = 2
	style_pressed.border_width_bottom = 2
	style_pressed.set_corner_radius_all(btn_corner_radius)
	btn.add_theme_stylebox_override("pressed", style_pressed)

	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color * 1.1)
	btn.add_theme_color_override("font_pressed_color", text_color * 1.2)
	btn.add_theme_font_size_override("font_size", btn_font_size)


# ── Dynamic state updates ──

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


# ── Button callbacks ──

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
