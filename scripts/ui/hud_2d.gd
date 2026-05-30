class_name Hud2D
extends CanvasLayer

@onready var bottom_hud_bar: Control = get_node_or_null("BottomHudBar") as Control
@onready var time_ring_progress: TextureProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/RingFrame/TimeRingProgress") as TextureProgressBar
@onready var time_value_label: Label = get_node_or_null("BottomHudBar/Layout/ChronoNexus/TimeValue") as Label
@onready var snap_ring: TextureProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/RingFrame/SnapRing") as TextureProgressBar
@onready var burst_ring: TextureProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/RingFrame/BurstRing") as TextureProgressBar
@onready var slow_throttle: ProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/SlowThrottle") as ProgressBar
@onready var fast_throttle: ProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/FastThrottle") as ProgressBar
@onready var combo_value_label: Label = get_node_or_null("BottomHudBar/Layout/RightWing/ComboBlock/ComboValue") as Label
@onready var combo_progress: ProgressBar = get_node_or_null("BottomHudBar/Layout/RightWing/ComboBlock/ComboProgress") as ProgressBar
@onready var combo_particle_node: CPUParticles2D = get_node_or_null("BottomHudBar/Layout/RightWing/ComboBlock/FeverSparks") as CPUParticles2D
@onready var energy_progress: ProgressBar = get_node_or_null("BottomHudBar/Layout/LeftWing/EnergyBlock/EnergyProgress") as ProgressBar
@onready var coin_value_label: Label = get_node_or_null("BottomHudBar/Layout/RightWing/CoinBlock/CoinValue") as Label
@onready var hearts_block: HBoxContainer = get_node_or_null("BottomHudBar/Layout/LeftWing/HeartsBlock") as HBoxContainer
@onready var score_label: Label = get_node_or_null("ScoreLabel") as Label
@onready var near_death_overlay: ColorRect = get_node_or_null("NearDeathOverlay") as ColorRect
@onready var backlash_overlay: ColorRect = get_node_or_null("BacklashOverlay") as ColorRect
@onready var pause_screen: Control = get_node_or_null("PauseScreen") as Control
@onready var game_over_screen: Control = get_node_or_null("GameOverScreen") as Control
@onready var boss_hearts_container: HBoxContainer = get_node_or_null("BossHeartsContainer") as HBoxContainer
@onready var boss_label: Label = get_node_or_null("BossLabel") as Label
@onready var upgrade_block: Control = get_node_or_null("UpgradeBlock") as Control
@onready var upgrade_level_label: Label = get_node_or_null("UpgradeBlock/Margin/VBox/UpgradeLevel") as Label
@onready var upgrade_progress: ProgressBar = get_node_or_null("UpgradeBlock/Margin/VBox/UpgradeProgress") as ProgressBar
@onready var brake_pressure_block: Control = get_node_or_null("UpgradeBlock/Margin/VBox/BrakePressureBlock") as Control
@onready var brake_pressure_progress: ProgressBar = get_node_or_null("UpgradeBlock/Margin/VBox/BrakePressureBlock/BrakePressure") as ProgressBar

var _heart_full_rects: Array[TextureRect] = []
var _heart_empty_rects: Array[TextureRect] = []
var _heart_break_rects: Array[TextureRect] = []
var _heart_control_nodes: Array[Control] = []
var _hud_time_pulse := 0.0
var _hud_combo := 0.0
var _hud_max_combo := 12
var _hud_fever := false
var _last_coin_count := 0
var _energy_fill_style: StyleBoxFlat
var _combo_fill_style: StyleBoxFlat

var normal_mode_color := Color(0.86, 0.9, 0.96)
var slow_mode_color := Color(0.5, 0.75, 1.0)
var fast_mode_color := Color(1.0, 0.68, 0.26)
var heart_full_color := Color(1.0, 0.24, 0.22)
var heart_empty_color := Color(0.22, 0.08, 0.1)
var fever_combo_color := Color(1.0, 0.72, 0.18)
var combo_text_color := Color(0.95, 0.9, 0.72)
var time_color_green := Color(0.25, 0.85, 0.35)
var time_color_yellow := Color(0.95, 0.85, 0.20)
var time_color_red := Color(0.95, 0.20, 0.15)
var time_color_blink := Color(1.00, 0.10, 0.05)
var energy_color_low := Color(0.28, 0.30, 0.34)
var energy_color_mid := Color(0.42, 0.82, 1.00)
var energy_color_full := Color(1.00, 0.72, 0.18)
var combo_color_gray := Color(0.45, 0.48, 0.54)
var combo_color_blue := Color(0.22, 0.54, 1.00)
var combo_color_purple := Color(0.62, 0.24, 0.88)
var combo_color_gold := Color(0.98, 0.74, 0.18)
var overload_color_warning := Color(1.0, 0.1, 0.1)
var overload_color_danger := Color(1.0, 0.8, 0.2)


func _ready() -> void:
	_cache_static_hearts()
	_clone_progress_styles()
	update_hearts(3, 3)
	update_energy(0.0, 60.0)
	update_cooldowns(0.0, 1.0, 0.0, 1.0)
	if near_death_overlay != null:
		near_death_overlay.hide()
	if backlash_overlay != null:
		backlash_overlay.hide()
	if pause_screen != null:
		pause_screen.hide()
	if game_over_screen != null:
		game_over_screen.hide()
	if boss_label != null:
		boss_label.hide()
	if boss_hearts_container != null:
		boss_hearts_container.hide()


func _process(delta: float) -> void:
	_hud_time_pulse += delta
	if combo_progress != null:
		combo_progress.value = move_toward(combo_progress.value, _hud_combo, delta * 12.0)
	_update_combo_color()


func update_state(state: Dictionary) -> void:
	update_time(float(state.get("time_left", 0.0)))
	update_score(float(state.get("score", 0.0)))
	update_coins(int(state.get("coins", 0)))
	update_mode(int(state.get("speed_mode", 1)), float(state.get("time_throttle", 0.0)), float(state.get("overdrive_pressure", 0.0)))
	update_combo(int(state.get("combo", 0)), int(state.get("max_combo", 12)), float(state.get("combo_timer", 0.0)), float(state.get("combo_window", 1.0)), bool(state.get("fever", false)))
	update_hearts(int(state.get("lives", 0)), int(state.get("max_lives", 0)))
	update_energy(float(state.get("energy", 0.0)), float(state.get("max_energy", 60.0)))
	update_cooldowns(float(state.get("snap_cd", 0.0)), float(state.get("snap_total", 1.0)), float(state.get("burst_cd", 0.0)), float(state.get("burst_total", 1.0)))
	update_upgrade(state.get("upgrade", {}))
	update_brake_pressure(state.get("brake_pressure", {}))
	show_message(String(state.get("message", "")))


func update_time(time_left: float) -> void:
	var time_color := _get_time_color(time_left)
	if time_ring_progress != null:
		time_ring_progress.max_value = 60.0
		time_ring_progress.value = clampf(time_left, 0.0, 60.0)
		time_ring_progress.tint_progress = time_color
	if time_value_label != null:
		time_value_label.text = "%02d" % int(ceil(maxf(time_left, 0.0)))
		time_value_label.add_theme_color_override("font_color", time_color)


func update_score(score: float) -> void:
	if score_label != null:
		score_label.text = "%d" % int(score)


func update_coins(coins: int) -> void:
	if coin_value_label != null:
		coin_value_label.text = "%05d" % coins
	if coins != _last_coin_count:
		_last_coin_count = coins


func update_mode(_speed_mode: int, time_throttle: float, overdrive_pressure: float) -> void:
	if slow_throttle != null:
		slow_throttle.value = clampf(-time_throttle, 0.0, 1.0) * 100.0
		slow_throttle.self_modulate = slow_mode_color
	if fast_throttle != null:
		fast_throttle.value = clampf(time_throttle, 0.0, 1.0) * 100.0
		if overdrive_pressure > 0.0:
			var blink := sin(_hud_time_pulse * 15.0) * 0.5 + 0.5
			fast_throttle.self_modulate = overload_color_warning.lerp(overload_color_danger, blink)
		else:
			fast_throttle.self_modulate = fast_mode_color


func update_combo(combo_stacks: int, max_combo_stacks: int, combo_timer: float, combo_window_seconds: float, fever_active: bool) -> void:
	_hud_combo = float(combo_stacks) - 1.0 + (combo_timer / maxf(0.01, combo_window_seconds)) if combo_stacks > 0 else 0.0
	_hud_max_combo = max_combo_stacks
	_hud_fever = fever_active
	if combo_value_label != null:
		combo_value_label.text = "%d/%d" % [combo_stacks, max_combo_stacks]
		combo_value_label.add_theme_color_override("font_color", fever_combo_color if fever_active else combo_text_color)
	if combo_progress != null:
		combo_progress.max_value = max_combo_stacks
	if combo_particle_node != null:
		combo_particle_node.emitting = fever_active


func update_hearts(lives: int, _max_lives: int = 3) -> void:
	for i in range(_heart_full_rects.size()):
		_heart_full_rects[i].visible = i < lives
		_heart_empty_rects[i].visible = i >= lives
		_heart_break_rects[i].visible = false


func update_energy(energy: float, max_energy: float) -> void:
	if energy_progress != null:
		energy_progress.max_value = maxf(1.0, max_energy)
		energy_progress.value = energy
	_update_energy_color()


func update_cooldowns(snap_remaining: float, snap_total: float, burst_remaining: float, burst_total: float) -> void:
	if snap_ring != null:
		var snap_frac := 0.0 if snap_total <= 0.0 else clampf(snap_remaining / snap_total, 0.0, 1.0)
		snap_ring.value = (1.0 - snap_frac) * 100.0
		snap_ring.modulate.a = 1.0 if snap_frac <= 0.0 else 0.45
	if burst_ring != null:
		var burst_frac := 0.0 if burst_total <= 0.0 else clampf(burst_remaining / burst_total, 0.0, 1.0)
		burst_ring.value = (1.0 - burst_frac) * 100.0
		burst_ring.modulate.a = 1.0 if burst_frac <= 0.0 else 0.45


func update_upgrade(state: Dictionary) -> void:
	if upgrade_level_label != null:
		var level := int(state.get("level", 0))
		upgrade_level_label.text = "LV %02d" % level
	if upgrade_progress != null:
		upgrade_progress.max_value = 100.0
		upgrade_progress.value = clampf(float(state.get("progress", 0.0)), 0.0, 1.0) * 100.0


func update_brake_pressure(state: Dictionary) -> void:
	var enabled := bool(state.get("enabled", false))
	if brake_pressure_block != null:
		brake_pressure_block.visible = enabled
	if brake_pressure_progress != null:
		var max_pressure := maxf(1.0, float(state.get("max", 100.0)))
		brake_pressure_progress.max_value = max_pressure
		brake_pressure_progress.value = clampf(float(state.get("current", 0.0)), 0.0, max_pressure)


func update_backlash(intensity: float) -> void:
	if backlash_overlay == null:
		return
	if intensity > 0.0:
		backlash_overlay.show()
		var mat := backlash_overlay.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("intensity", intensity)
		else:
			backlash_overlay.color.a = clampf(intensity, 0.0, 1.0) * 0.35
	else:
		backlash_overlay.hide()


func show_message(text: String) -> void:
	var is_paused := text == "PAUSED"
	var is_game_over := text == "GAME OVER"
	if pause_screen != null:
		pause_screen.visible = is_paused
	if game_over_screen != null:
		game_over_screen.visible = is_game_over
	_set_gameplay_hud_visible(not is_paused and not is_game_over)


func _cache_static_hearts() -> void:
	if hearts_block == null:
		return
	for child in hearts_block.get_children():
		if not (child is Control):
			continue
		var full := child.get_node_or_null("Full") as TextureRect
		var empty := child.get_node_or_null("Empty") as TextureRect
		var brk := child.get_node_or_null("Break") as TextureRect
		if full != null and empty != null:
			full.modulate = heart_full_color
			empty.modulate = heart_empty_color
			_heart_full_rects.append(full)
			_heart_empty_rects.append(empty)
			_heart_break_rects.append(brk if brk != null else empty)
			_heart_control_nodes.append(child as Control)


func _clone_progress_styles() -> void:
	if combo_progress != null:
		var combo_fill := combo_progress.get_theme_stylebox("fill") as StyleBoxFlat
		if combo_fill != null:
			_combo_fill_style = combo_fill.duplicate() as StyleBoxFlat
			combo_progress.add_theme_stylebox_override("fill", _combo_fill_style)
	if energy_progress != null:
		var energy_fill := energy_progress.get_theme_stylebox("fill") as StyleBoxFlat
		if energy_fill != null:
			_energy_fill_style = energy_fill.duplicate() as StyleBoxFlat
			energy_progress.add_theme_stylebox_override("fill", _energy_fill_style)


func _get_time_color(time_left: float) -> Color:
	if time_left > 40.0:
		return time_color_green
	if time_left > 15.0:
		return time_color_yellow
	if time_left > 5.0:
		return time_color_red
	var blink := sin(_hud_time_pulse * 8.0) * 0.5 + 0.5
	return Color(time_color_blink, 0.5 + blink * 0.5)


func _update_combo_color() -> void:
	if _combo_fill_style == null or combo_progress == null:
		return
	if _hud_fever:
		var pulse := 0.72 + (sin(_hud_time_pulse * 10.0) + 1.0) * 0.14
		_combo_fill_style.bg_color = Color(combo_color_gold.r * pulse, combo_color_gold.g * pulse, combo_color_gold.b, 1.0)
		return
	var ratio := clampf(combo_progress.value / maxf(1.0, float(_hud_max_combo)), 0.0, 1.0)
	if ratio < 0.25:
		_combo_fill_style.bg_color = combo_color_gray.lerp(combo_color_blue, ratio / 0.25)
	elif ratio < 0.5:
		_combo_fill_style.bg_color = combo_color_blue.lerp(combo_color_purple, (ratio - 0.25) / 0.25)
	else:
		_combo_fill_style.bg_color = combo_color_purple.lerp(combo_color_gold, (ratio - 0.5) / 0.5)


func _update_energy_color() -> void:
	if _energy_fill_style == null or energy_progress == null:
		return
	var ratio := clampf(energy_progress.value / maxf(1.0, energy_progress.max_value), 0.0, 1.0)
	if ratio < 0.5:
		_energy_fill_style.bg_color = energy_color_low.lerp(energy_color_mid, ratio / 0.5)
	else:
		_energy_fill_style.bg_color = energy_color_mid.lerp(energy_color_full, (ratio - 0.5) / 0.5)


func _set_gameplay_hud_visible(visible: bool) -> void:
	if bottom_hud_bar != null:
		bottom_hud_bar.visible = visible
	if score_label != null:
		score_label.visible = visible
	if upgrade_block != null:
		upgrade_block.visible = visible
	if boss_label != null:
		boss_label.visible = visible and boss_label.text != ""
	if boss_hearts_container != null:
		boss_hearts_container.visible = visible and boss_hearts_container.get_child_count() > 0
