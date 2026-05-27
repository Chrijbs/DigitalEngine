extends CanvasLayer
class_name HUD

signal meta_start_requested
signal summary_restart_requested
signal summary_meta_requested

const PREPARATION_SCREEN_SCENE := preload("res://scenes/ui/meta/preparation_screen.tscn")
const RUN_SUMMARY_SCREEN_SCENE := preload("res://scenes/ui/meta/run_summary_screen.tscn")
const MODULE_TREE_SCREEN_SCENE := preload("res://scenes/ui/meta/module_tree_screen.tscn")

@onready var bottom_hud_bar: Control = get_node_or_null("BottomHudBar") as Control
@onready var time_ring_progress: TextureProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/RingFrame/TimeRingProgress") as TextureProgressBar
@onready var time_value_label: Label = get_node_or_null("BottomHudBar/Layout/ChronoNexus/TimeValue") as Label
@onready var time_label: Label = get_node_or_null("BottomHudBar/Layout/ChronoNexus/TimeValue") as Label
@onready var snap_ring: TextureProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/RingFrame/SnapRing") as TextureProgressBar
@onready var burst_ring: TextureProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/RingFrame/BurstRing") as TextureProgressBar
@onready var slow_throttle: ProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/SlowThrottle") as ProgressBar
@onready var fast_throttle: ProgressBar = get_node_or_null("BottomHudBar/Layout/ChronoNexus/FastThrottle") as ProgressBar
@onready var combo_value_label: Label = get_node_or_null("BottomHudBar/Layout/RightWing/ComboBlock/ComboValue") as Label
@onready var combo_progress: ProgressBar = get_node_or_null("BottomHudBar/Layout/RightWing/ComboBlock/ComboProgress") as ProgressBar
@onready var combo_particle_node: CPUParticles2D = get_node_or_null("BottomHudBar/Layout/RightWing/ComboBlock/FeverSparks") as CPUParticles2D
@onready var energy_progress: ProgressBar = get_node_or_null("BottomHudBar/Layout/LeftWing/EnergyBlock/EnergyProgress") as ProgressBar
@onready var coin_icon: TextureRect = get_node_or_null("BottomHudBar/Layout/RightWing/CoinBlock/CoinIcon") as TextureRect
@onready var coin_value_label: Label = get_node_or_null("BottomHudBar/Layout/RightWing/CoinBlock/CoinValue") as Label
@onready var hearts_block: HBoxContainer = get_node_or_null("BottomHudBar/Layout/LeftWing/HeartsBlock") as HBoxContainer
@onready var score_label: Label = get_node_or_null("ScoreLabel") as Label

@onready var near_death_overlay: ColorRect = get_node_or_null("NearDeathOverlay") as ColorRect
@onready var backlash_overlay: ColorRect = get_node_or_null("BacklashOverlay") as ColorRect
@onready var tutorial_screen: TutorialScreen = get_node_or_null("TutorialScreen") as TutorialScreen
@onready var pause_screen: PauseScreen = get_node_or_null("PauseScreen") as PauseScreen
@onready var game_over_screen: GameOverScreen = get_node_or_null("GameOverScreen") as GameOverScreen
@onready var evolution_screen: EvolutionScreen = get_node_or_null("EvolutionScreen") as EvolutionScreen
@onready var boss_hearts_container: HBoxContainer = get_node_or_null("BossHeartsContainer") as HBoxContainer
@onready var boss_label: Label = get_node_or_null("BossLabel") as Label

var preparation_screen: Control
var module_tree_screen: Control
var run_summary_screen: Control
var active_overlay := ""

var _time_controller: TimeController
var _collision_reward_resolver: CollisionRewardResolver
var _hud_time_left := 60.0
var _hud_lives := 3
var _hud_max_lives := 3
var _hud_energy := 0.0
var _hud_max_energy := 60.0
var _hud_coins := 0
var _hud_mode := 1
var _hud_throttle := 0.0
var _hud_combo := 0.0
var _hud_max_combo := 12
var _hud_fever := false
var _snap_cooldown_frac := 0.0
var _burst_cooldown_frac := 0.0
var _hud_time_pulse := 0.0
var _last_coin_count := 0
var _energy_fill_style: StyleBoxFlat
var _combo_fill_style: StyleBoxFlat

var _heart_full_rects: Array[TextureRect] = []
var _heart_empty_rects: Array[TextureRect] = []
var _heart_break_rects: Array[TextureRect] = []
var _heart_control_nodes: Array[Control] = []  # parent Control nodes, for animation
var boss_heart_nodes: Array[Control] = []

@export var normal_mode_color := Color(0.86, 0.9, 0.96)
@export var slow_mode_color := Color(0.5, 0.75, 1.0)
@export var fast_mode_color := Color(1.0, 0.68, 0.26)
@export var heart_full_color := Color(1.0, 0.24, 0.22)
@export var heart_empty_color := Color(0.22, 0.08, 0.1)
@export var coin_color := Color(1.0, 0.86, 0.24)
@export var fever_combo_color := Color(1.0, 0.72, 0.18)
@export var time_color_green := Color(0.25, 0.85, 0.35)
@export var time_color_yellow := Color(0.95, 0.85, 0.20)
@export var time_color_red := Color(0.95, 0.20, 0.15)
@export var time_color_blink := Color(1.00, 0.10, 0.05)
@export var energy_color_low := Color(0.28, 0.30, 0.34)
@export var energy_color_mid := Color(0.42, 0.82, 1.00)
@export var energy_color_full := Color(1.00, 0.72, 0.18)
@export var combo_color_gray := Color(0.45, 0.48, 0.54)
@export var combo_color_blue := Color(0.22, 0.54, 1.00)
@export var combo_color_purple := Color(0.62, 0.24, 0.88)
@export var combo_color_gold := Color(0.98, 0.74, 0.18)
@export var overload_color_warning := Color(1.0, 0.1, 0.1)
@export var overload_color_danger := Color(1.0, 0.8, 0.2)
@export var combo_text_color := Color(0.95, 0.9, 0.72)
@export var coin_bounce_scale := 1.25
@export var coin_bounce_duration := 0.08
@export var coin_bounce_return_duration := 0.14
@export var heart_break_scale := 1.25
@export var heart_break_duration := 0.08
@export var heart_break_fade_duration := 0.32
@export var time_blink_rate := 8.0
@export var combo_pulse_rate := 6.0
@export var energy_pulse_rate := 7.0
@export var fever_pulse_rate := 10.0
@export var overload_blink_rate := 15.0
@export var time_ring_max := 60.0
@export var combo_anim_speed := 12.0
@export var overdrive_warning_threshold := 0.8
@export var mode_inactive_alpha := 0.2

func _ready() -> void:
	_init_meta_screens()
	_init_real_hud_nodes()
	if bottom_hud_bar != null:
		move_child(bottom_hud_bar, 0)
	if near_death_overlay != null:
		near_death_overlay.hide()
	clear_overlay()
	if pause_screen != null:
		pause_screen.menu_requested.connect(func() -> void:
			clear_overlay()
			summary_meta_requested.emit()
		)

func update_time(time_left: float) -> void:
	_hud_time_left = time_left
	var time_color := _get_time_color(time_left)
	if time_ring_progress != null:
		time_ring_progress.max_value = time_ring_max
		time_ring_progress.value = clampf(time_left, 0.0, time_ring_max)
		time_ring_progress.tint_progress = time_color
	if time_value_label != null:
		time_value_label.text = "%02d" % int(ceil(maxf(time_left, 0.0)))
		time_value_label.add_theme_color_override("font_color", time_color)

func update_score(score_val: float, _best_score_val: float) -> void:
	if score_label != null:
		score_label.text = "%d" % int(score_val)

func update_coins(coins: int) -> void:
	if coins != _last_coin_count:
		_last_coin_count = coins
		_play_coin_bounce()
	_hud_coins = coins
	if coin_value_label != null:
		coin_value_label.text = "%05d" % coins

func update_mode(active_mode: TimeController.SpeedMode, time_throttle: float, timer_rate: float, overdrive_pressure: float, score_multiplier: float) -> void:
	var _unused := [timer_rate, overdrive_pressure, score_multiplier]
	_hud_mode = active_mode
	_hud_throttle = time_throttle
	
	if slow_throttle != null:
		slow_throttle.value = clampf(-time_throttle, 0.0, 1.0) * 100.0
		slow_throttle.self_modulate = slow_mode_color
		
	if fast_throttle != null:
		fast_throttle.value = clampf(time_throttle, 0.0, 1.0) * 100.0
		
		var grace := 1.25
		if _time_controller != null and _time_controller.run_balance != null:
			grace = _time_controller.run_balance.fast_overdrive_grace
		
		var overdrive_time := 0.0
		if _time_controller != null:
			overdrive_time = _time_controller.fast_overdrive_time
			
		if overdrive_time >= grace * overdrive_warning_threshold:
			var t := sin(_hud_time_pulse * overload_blink_rate) * 0.5 + 0.5
			fast_throttle.self_modulate = overload_color_warning.lerp(overload_color_danger, t)
		else:
			fast_throttle.self_modulate = fast_mode_color

func update_combo(combo_stacks: int, max_combo_stacks: int, combo_timer: float, combo_window_seconds: float, combo_multiplier: float, delta: float, fever_active := false) -> void:
	var _unused := [delta, combo_multiplier]
	if combo_stacks > 0:
		_hud_combo = float(combo_stacks) - 1.0 + (combo_timer / maxf(0.01, combo_window_seconds))
	else:
		_hud_combo = 0.0
	_hud_max_combo = max_combo_stacks
	_hud_fever = fever_active
	if combo_value_label != null:
		combo_value_label.text = "%d/%d" % [combo_stacks, max_combo_stacks]
		combo_value_label.add_theme_color_override("font_color", fever_combo_color if fever_active else combo_text_color)
	if combo_progress != null:
		combo_progress.max_value = max_combo_stacks
	if combo_particle_node != null:
		combo_particle_node.emitting = fever_active

func _cache_static_hearts() -> void:
	# Use the static heart nodes already in the HUD scene (Heart01, Heart02, Heart03).
	# No dynamic instantiation — relies on the HUD .tscn layout.
	_heart_full_rects.clear()
	_heart_empty_rects.clear()
	_heart_break_rects.clear()
	_heart_control_nodes.clear()
	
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


func update_hearts(lives: int, max_lives: int = 3) -> void:
	var previous_lives := _hud_lives
	_hud_lives = lives
	_hud_max_lives = max_lives
	
	for i in range(_heart_full_rects.size()):
		if i < lives:
			_heart_full_rects[i].visible = true
			_heart_empty_rects[i].visible = false
			_heart_break_rects[i].visible = false
		else:
			_heart_full_rects[i].visible = false
			_heart_empty_rects[i].visible = true
			_heart_break_rects[i].visible = false
	
	if lives < previous_lives:
		for i in range(lives, previous_lives):
			_play_heart_break(i)

func update_energy(energy: float, max_energy: float) -> void:
	_hud_energy = energy
	_hud_max_energy = max_energy
	if energy_progress != null:
		energy_progress.max_value = max_energy
		energy_progress.value = energy
		_update_energy_color()

func update_near_death(near_death_grace_timer: float) -> void:
	if near_death_overlay == null:
		return
	if near_death_grace_timer > 0.0:
		near_death_overlay.show()
		var material := near_death_overlay.material as ShaderMaterial
		if material != null:
			var ratio := (3.0 - near_death_grace_timer) / 3.0
			material.set_shader_parameter("desaturation", ratio)
	else:
		near_death_overlay.hide()

func update_backlash(intensity: float) -> void:
	if backlash_overlay == null:
		return
	if intensity > 0.0:
		backlash_overlay.show()
		var mat := backlash_overlay.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("intensity", intensity)
	else:
		backlash_overlay.hide()

func update_state(state: HUDState) -> void:
	update_time(state.time_left)
	update_score(state.score, state.best_score)
	update_coins(state.coins)
	update_mode(state.active_mode, state.time_throttle, state.timer_rate, state.overdrive_pressure, state.score_multiplier)
	update_combo(state.combo_stacks, state.max_combo_stacks, state.combo_timer, state.combo_window, state.combo_multiplier, state.process_delta, state.fever_active)
	update_hearts(state.lives, state.max_lives)
	update_energy(state.energy, state.max_energy)
	update_near_death(state.near_death_timer)

func show_tutorial_ui() -> void:
	if active_overlay != "tutorial":
		clear_overlay()
		active_overlay = "tutorial"
	_set_gameplay_hud_visible(false)
	if tutorial_screen != null:
		tutorial_screen.show()
		# Restore tutorial screen elements if they were hidden by show_tutorial_hint
		var bg := tutorial_screen.get_node_or_null("Background")
		if bg != null:
			bg.show()
		for label_name in ["TitleLabel", "DescLabel", "ContentColumns"]:
			var node := tutorial_screen.get_node_or_null("CenterContainer/VBoxContainer/" + label_name)
			if node != null:
				node.show()
		var spacer := tutorial_screen.get_node_or_null("CenterContainer/VBoxContainer/Spacer")
		if spacer != null:
			spacer.show()
		if tutorial_screen.prompt_label != null:
			tutorial_screen.prompt_label.show()
			tutorial_screen.prompt_label.text = "游戏已暂停\n\n按 ESC 键继续  |  按 空格键 跳过教程"

func show_tutorial_hint(hint_text: String, _stage: int) -> void:
	if tutorial_screen == null:
		return
	if active_overlay != "tutorial_hint":
		clear_overlay()
		active_overlay = "tutorial_hint"
	_set_gameplay_hud_visible(true)
	if pause_screen != null:
		pause_screen.hide()
	if preparation_screen != null:
		preparation_screen.hide()
	if module_tree_screen != null:
		module_tree_screen.hide()
	if run_summary_screen != null:
		run_summary_screen.hide()
	
	tutorial_screen.show()
	# Simplify the tutorial screen: always hide background, title, desc, and columns
	var bg := tutorial_screen.get_node_or_null("Background")
	if bg != null:
		bg.hide()
	for label_name in ["TitleLabel", "DescLabel", "ContentColumns"]:
		var node := tutorial_screen.get_node_or_null("CenterContainer/VBoxContainer/" + label_name)
		if node != null:
			node.hide()
	var spacer := tutorial_screen.get_node_or_null("CenterContainer/VBoxContainer/Spacer")
	if spacer != null:
		spacer.hide()
	
	if tutorial_screen.prompt_label != null:
		tutorial_screen.prompt_label.show()
		tutorial_screen.prompt_label.text = hint_text

func show_evolution_ui(choices: Array) -> void:
	if active_overlay != "evolution":
		clear_overlay()
		active_overlay = "evolution"
	_set_gameplay_hud_visible(true)
	if evolution_screen != null:
		evolution_screen.set_choices(choices)
		evolution_screen.show()

func show_game_over_ui(score: float, best_score: int) -> void:
	if active_overlay != "game_over":
		clear_overlay()
		active_overlay = "game_over"
	_set_gameplay_hud_visible(false)
	show_boss_health(false)
	if game_over_screen != null:
		game_over_screen.set_scores(score, best_score)
		game_over_screen.show()

func show_run_summary_ui(score: float, best_score: int, earned_currency: int, total_currency: int) -> void:
	if active_overlay != "run_summary":
		clear_overlay()
		active_overlay = "run_summary"
		if run_summary_screen != null:
			run_summary_screen.set_result(int(score), best_score, earned_currency, total_currency)
	_set_gameplay_hud_visible(false)
	show_boss_health(false)
	if run_summary_screen != null:
		run_summary_screen.fit_to_viewport()

func show_preparation_ui() -> void:
	_set_gameplay_hud_visible(false)
	show_boss_health(false)
	if preparation_screen != null and active_overlay != "preparation":
		clear_overlay()
		active_overlay = "preparation"
		preparation_screen.open()

func show_module_tree_ui() -> void:
	_set_gameplay_hud_visible(false)
	show_boss_health(false)
	if module_tree_screen != null and active_overlay != "module_tree":
		clear_overlay()
		active_overlay = "module_tree"
		module_tree_screen.call("open")

func show_paused_ui() -> void:
	if active_overlay != "paused":
		clear_overlay()
		active_overlay = "paused"
	_set_gameplay_hud_visible(true)
	if pause_screen != null:
		pause_screen.show()

func clear_overlay() -> void:
	active_overlay = ""
	_set_gameplay_hud_visible(true)
	if tutorial_screen != null:
		tutorial_screen.hide()
	if pause_screen != null:
		pause_screen.hide()
	if game_over_screen != null:
		game_over_screen.hide()
	if evolution_screen != null:
		evolution_screen.hide()
	if preparation_screen != null:
		preparation_screen.hide()
	if module_tree_screen != null:
		module_tree_screen.hide()
	if run_summary_screen != null:
		run_summary_screen.hide()

func update_pattern_label(_text: String, _alpha: float) -> void:
	pass  # Formation name display is not used in current HUD layout

func _set_gameplay_hud_visible(p_visible: bool) -> void:
	if bottom_hud_bar != null and is_instance_valid(bottom_hud_bar):
		bottom_hud_bar.visible = p_visible

func _init_meta_screens() -> void:
	if preparation_screen == null:
		preparation_screen = PREPARATION_SCREEN_SCENE.instantiate() as Control
		add_child(preparation_screen)
		preparation_screen.hide()
		preparation_screen.start_requested.connect(func() -> void: meta_start_requested.emit())
		preparation_screen.connect("module_tree_requested", Callable(self, "show_module_tree_ui"))
	if module_tree_screen == null:
		module_tree_screen = MODULE_TREE_SCREEN_SCENE.instantiate() as Control
		add_child(module_tree_screen)
		module_tree_screen.hide()
		module_tree_screen.connect("back_requested", Callable(self, "show_preparation_ui"))
	if run_summary_screen == null:
		run_summary_screen = RUN_SUMMARY_SCREEN_SCENE.instantiate() as Control
		add_child(run_summary_screen)
		run_summary_screen.hide()
		run_summary_screen.connect("restart_requested", _emit_summary_restart_requested)
		run_summary_screen.connect("meta_requested", _emit_summary_meta_requested)

func _emit_summary_restart_requested() -> void:
	summary_restart_requested.emit()

func _emit_summary_meta_requested() -> void:
	summary_meta_requested.emit()

func show_boss_health(p_show: bool, max_hp: float = 8.0) -> void:
	if boss_label == null or boss_hearts_container == null:
		return
	if p_show:
		for heart in boss_heart_nodes:
			if is_instance_valid(heart):
				heart.queue_free()
		boss_heart_nodes.clear()
		boss_label.visible = true
		boss_hearts_container.visible = true
		var heart_count := int(ceil(max_hp))
		const BossHeartScene := preload("res://scenes/ui/boss_heart.tscn")
		for i in range(heart_count):
			var heart: BossHeart = BossHeartScene.instantiate()
			boss_hearts_container.add_child(heart)
			boss_heart_nodes.append(heart)
	else:
		for heart in boss_heart_nodes:
			if is_instance_valid(heart):
				heart.queue_free()
		boss_heart_nodes.clear()
		boss_label.visible = false
		boss_hearts_container.visible = false

func update_boss_health(current_hp: float) -> void:
	for i in range(boss_heart_nodes.size()):
		var heart := boss_heart_nodes[i]
		if heart != null and is_instance_valid(heart):
			heart.fill_ratio = clampf(current_hp - float(i), 0.0, 1.0)

func setup_graphical_hud(tc: TimeController, crr: CollisionRewardResolver) -> void:
	_time_controller = tc
	_collision_reward_resolver = crr
	if _time_controller != null:
		_time_controller.time_snap_cooldown_changed.connect(_on_snap_cooldown)
	if _collision_reward_resolver != null:
		_collision_reward_resolver.time_burst_cooldown_changed.connect(_on_burst_cooldown)
	_on_snap_cooldown(0.0, 1.0)
	_on_burst_cooldown(0.0, 1.0)

func _on_snap_cooldown(remaining: float, total: float) -> void:
	_snap_cooldown_frac = 0.0 if total <= 0.0 else clampf(remaining / total, 0.0, 1.0)
	if snap_ring != null:
		snap_ring.value = (1.0 - _snap_cooldown_frac) * 100.0
		snap_ring.modulate.a = 1.0 if _snap_cooldown_frac <= 0.0 else 0.45

func _on_burst_cooldown(remaining: float, total: float) -> void:
	_burst_cooldown_frac = 0.0 if total <= 0.0 else clampf(remaining / total, 0.0, 1.0)
	if burst_ring != null:
		burst_ring.value = (1.0 - _burst_cooldown_frac) * 100.0
		burst_ring.modulate.a = 1.0 if _burst_cooldown_frac <= 0.0 else 0.45
	_update_energy_color()

func _process(delta: float) -> void:
	_hud_time_pulse += delta
	if _hud_time_left < 5.0:
		update_time(_hud_time_left)
	
	if combo_progress != null:
		var target := float(_hud_combo)
		if active_overlay == "preparation" or active_overlay == "tutorial" or active_overlay == "run_summary":
			combo_progress.value = target
		else:
			var anim_speed := combo_anim_speed
			combo_progress.value = move_toward(combo_progress.value, target, delta * anim_speed)
	
	_update_combo_color()

func _init_real_hud_nodes() -> void:
	_cache_static_hearts()

	if combo_progress != null:
		var fill_style := combo_progress.get_theme_stylebox("fill") as StyleBoxFlat
		if fill_style != null:
			_combo_fill_style = fill_style.duplicate() as StyleBoxFlat
			combo_progress.add_theme_stylebox_override("fill", _combo_fill_style)

	if energy_progress != null:
		var fill_style := energy_progress.get_theme_stylebox("fill") as StyleBoxFlat
		if fill_style != null:
			_energy_fill_style = fill_style.duplicate() as StyleBoxFlat
			energy_progress.add_theme_stylebox_override("fill", _energy_fill_style)
	update_hearts(_hud_lives, _hud_max_lives)
	update_time(_hud_time_left)
	update_coins(_hud_coins)
	update_combo(int(_hud_combo), _hud_max_combo, 0.0, 1.0, 1.0, 0.0, false)
	update_energy(_hud_energy, _hud_max_energy)

func _get_time_color(time_left: float) -> Color:
	if time_left > 40.0:
		return time_color_green
	if time_left > 15.0:
		return time_color_yellow
	if time_left > 5.0:
		return time_color_red
	var blink := sin(_hud_time_pulse * time_blink_rate) * 0.5 + 0.5
	return Color(time_color_blink, 0.5 + blink * 0.5)

func _set_mode_icon_state(label: Label, active: bool, color: Color) -> void:
	if label == null:
		return
	var target := color
	target.a = 1.0 if active else mode_inactive_alpha
	label.add_theme_color_override("font_color", target)

func _update_combo_color() -> void:
	if _combo_fill_style == null or combo_progress == null:
		return
	
	if _hud_fever:
		var pulse := 0.72 + (sin(_hud_time_pulse * fever_pulse_rate) + 1.0) * 0.14
		_combo_fill_style.bg_color = Color(combo_color_gold.r * pulse, combo_color_gold.g * pulse, combo_color_gold.b, 1.0)
		return

	var ratio := clampf(combo_progress.value / maxf(1.0, float(_hud_max_combo)), 0.0, 1.0)
	
	var final_color: Color
	if ratio < 0.25:
		var t := ratio / 0.25
		final_color = combo_color_gray.lerp(combo_color_blue, t)
	elif ratio < 0.50:
		var t := (ratio - 0.25) / 0.25
		final_color = combo_color_blue.lerp(combo_color_purple, t)
	else:
		var t := (ratio - 0.50) / 0.50
		final_color = combo_color_purple.lerp(combo_color_gold, t)
		
	if _hud_combo >= _hud_max_combo:
		var blink := 0.8 + (sin(_hud_time_pulse * combo_pulse_rate) + 1.0) * 0.1
		final_color.r *= blink
		final_color.g *= blink
		final_color.b *= blink
		
	_combo_fill_style.bg_color = final_color

func _update_energy_color() -> void:
	if _energy_fill_style == null:
		return
	var ratio := clampf(_hud_energy / maxf(1.0, _hud_max_energy), 0.0, 1.0)
	if ratio >= 1.0:
		var pulse := 1.0
		if _burst_cooldown_frac <= 0.0:
			pulse = 0.72 + (sin(_hud_time_pulse * energy_pulse_rate) + 1.0) * 0.14
		_energy_fill_style.bg_color = Color(energy_color_full.r, energy_color_full.g * pulse, energy_color_full.b, 1.0)
	elif ratio >= 0.5:
		_energy_fill_style.bg_color = energy_color_mid
	else:
		_energy_fill_style.bg_color = energy_color_low

func _play_coin_bounce() -> void:
	if coin_icon == null:
		return
	coin_icon.pivot_offset = coin_icon.size * 0.5
	var tween := create_tween()
	tween.tween_property(coin_icon, "scale", Vector2(coin_bounce_scale, coin_bounce_scale), coin_bounce_duration)
	tween.tween_property(coin_icon, "scale", Vector2.ONE, coin_bounce_return_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _play_heart_break(index: int) -> void:
	if index < 0 or index >= _heart_control_nodes.size():
		return
	var heart_node: Control = _heart_control_nodes[index]
	# Show broken texture, hide others
	_heart_break_rects[index].visible = true
	_heart_full_rects[index].visible = false
	_heart_empty_rects[index].visible = false
	
	heart_node.modulate.a = 1.0
	heart_node.scale = Vector2.ONE
	var tween := create_tween()
	tween.tween_property(heart_node, "scale", Vector2(heart_break_scale, heart_break_scale), heart_break_duration)
	tween.parallel().tween_property(heart_node, "modulate:a", 0.0, heart_break_fade_duration)
	tween.tween_callback(func() -> void:
		if is_instance_valid(heart_node):
			heart_node.modulate.a = 1.0
			heart_node.scale = Vector2.ONE
			_heart_break_rects[index].visible = false
			_heart_empty_rects[index].visible = true
	)
