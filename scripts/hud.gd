extends CanvasLayer
class_name HUD

signal meta_start_requested
signal summary_restart_requested
signal summary_meta_requested

const PREPARATION_SCREEN_SCENE := preload("res://scenes/ui/meta/preparation_screen.tscn")
const RUN_SUMMARY_SCREEN_SCENE := preload("res://scenes/ui/meta/run_summary_screen.tscn")
const MODULE_TREE_SCREEN_SCENE := preload("res://scenes/ui/meta/module_tree_screen.tscn")

@onready var time_label: Label = $TimeLabel
@onready var score_label: Label = $ScoreLabel
@onready var best_label: Label = $BestLabel
@onready var coin_label: Label = get_node_or_null("CoinLabel") as Label
@onready var mode_label: Label = $ModeLabel
@onready var hint_label: Label = $HintLabel
@onready var pattern_label: Label = $PatternLabel
@onready var hearts_container: HBoxContainer = $Hearts

@onready var combo_ui_container: VBoxContainer = $ComboUI
@onready var combo_ui_label: Label = $ComboUI/ComboLabel
@onready var combo_ui_bar: ProgressBar = $ComboUI/ComboProgressBar
@onready var combo_ui_fill_style: StyleBoxFlat = combo_ui_bar.get_theme_stylebox("fill") as StyleBoxFlat

@onready var energy_bar: EnergyBar = $EnergyBar
@onready var near_death_overlay: ColorRect = $NearDeathOverlay
@onready var near_death_material: ShaderMaterial = near_death_overlay.material as ShaderMaterial

@onready var tutorial_screen: TutorialScreen = $TutorialScreen
@onready var pause_screen: PauseScreen = $PauseScreen
@onready var game_over_screen: GameOverScreen = $GameOverScreen
@onready var evolution_screen: EvolutionScreen = $EvolutionScreen

var preparation_screen: Control
var module_tree_screen: Control
var run_summary_screen: Control
var active_overlay := ""

var heart_labels: Array[Label] = []

@export var normal_mode_color := Color(0.86, 0.9, 0.96)
@export var slow_mode_color := Color(0.5, 0.75, 1.0)
@export var fast_mode_color := Color(1.0, 0.68, 0.26)
@export var heart_full_color := Color(1.0, 0.24, 0.22)
@export var heart_empty_color := Color(0.22, 0.08, 0.1)
@export var coin_color := Color(1.0, 0.86, 0.24)
@export var fever_combo_color := Color(1.0, 0.72, 0.18)

func _ready() -> void:
	_init_meta_screens()
	_init_heart_labels()
	if near_death_overlay != null:
		move_child(near_death_overlay, 0)
		near_death_overlay.hide()
			
	clear_overlay()
	if pause_screen != null:
		pause_screen.menu_requested.connect(func() -> void:
			clear_overlay()
			summary_meta_requested.emit()
		)

func update_time(time_left: float) -> void:
	time_label.text = "时间  %05.2f" % maxf(time_left, 0.0)

func update_score(score: float, best_score: int) -> void:
	score_label.text = "得分  %07d" % int(score)
	best_label.text = "最高  %07d" % best_score

func update_coins(coins: int) -> void:
	if coin_label != null:
		coin_label.text = "金币  %05d" % coins
		coin_label.add_theme_color_override("font_color", coin_color)

func update_mode(active_mode: int, time_throttle: float, timer_rate: float, overdrive_pressure: float, score_multiplier: float) -> void:
	var mode_text := "常速  油门 %.0f%%" % (time_throttle * 100.0)
	var mode_color := normal_mode_color
	if active_mode == 0: # SpeedMode.SLOW
		mode_text = "急停 %.0f%%：吸收碎片 / 计时 x%.2f / 向前漂移" % [-time_throttle * 100.0, timer_rate]
		mode_color = slow_mode_color
	elif active_mode == 2: # SpeedMode.FAST
		mode_text = "起跑 %.0f%%：得分 x%.2f / 引擎压力 %.0f%%" % [time_throttle * 100.0, score_multiplier, overdrive_pressure * 100.0]
		mode_color = fast_mode_color
	
	mode_label.text = mode_text
	mode_label.add_theme_color_override("font_color", mode_color)

func update_combo(combo_stacks: int, max_combo_stacks: int, combo_timer: float, combo_window_seconds: float, combo_multiplier: float, delta: float, fever_active := false) -> void:
	if combo_ui_container == null:
		return
	
	var target_alpha := 1.0 if combo_stacks > 0 else 0.0
	combo_ui_container.modulate.a = lerpf(combo_ui_container.modulate.a, target_alpha, delta * 8.0)
	
	if combo_ui_container.modulate.a > 0.01:
		combo_ui_container.show()
		combo_ui_bar.max_value = combo_window_seconds
		combo_ui_bar.value = combo_timer
		
		# Multiplier text above progress bar
		combo_ui_label.text = "分数倍率: x%.2f  [%d/%d]" % [combo_multiplier, combo_stacks, max_combo_stacks]
		
		# Dynamic color based on stack count
		var ratio := float(combo_stacks) / float(max_combo_stacks)
		var combo_color := Color(0.2, 0.7, 1.0).lerp(Color(1.0, 0.45, 0.1), ratio)
		
		# Special pulse effect at max combo stacks
		if combo_stacks == max_combo_stacks:
			var pulse := (sin(Time.get_ticks_msec() * 0.015) + 1.0) * 0.5
			combo_color = Color(1.0, 0.3, 0.1).lerp(Color(1.0, 0.85, 0.2), pulse)
		if fever_active:
			combo_color = fever_combo_color
			combo_ui_label.text = "FEVER  x%.2f  [%d/%d]" % [combo_multiplier, combo_stacks, max_combo_stacks]
		
		combo_ui_label.add_theme_color_override("font_color", combo_color)
		if combo_ui_fill_style != null:
			combo_ui_fill_style.bg_color = combo_color
	else:
		combo_ui_container.hide()

func update_hearts(lives: int, max_lives: int = 3) -> void:
	for i in range(heart_labels.size()):
		var label := heart_labels[i]
		label.visible = i < max_lives
		if i < lives:
			label.text = "♥"
			label.add_theme_color_override("font_color", heart_full_color)
		else:
			label.text = "♡"
			label.add_theme_color_override("font_color", heart_empty_color)

func update_energy(energy: float, max_energy: float) -> void:
	if energy_bar != null:
		energy_bar.update_energy(energy, max_energy)

func update_near_death(near_death_grace_timer: float) -> void:
	if near_death_grace_timer > 0.0:
		if near_death_overlay != null:
			near_death_overlay.show()
			var ratio := (3.0 - near_death_grace_timer) / 3.0
			if near_death_material != null:
				near_death_material.set_shader_parameter("desaturation", ratio)
	else:
		if near_death_overlay != null:
			near_death_overlay.hide()

func show_tutorial_ui() -> void:
	if active_overlay != "tutorial":
		clear_overlay()
		active_overlay = "tutorial"
	_set_gameplay_hud_visible(true)
	if tutorial_screen != null:
		tutorial_screen.show()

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
	if preparation_screen != null:
		if active_overlay != "preparation":
			clear_overlay()
			active_overlay = "preparation"
			preparation_screen.open()

func show_module_tree_ui() -> void:
	_set_gameplay_hud_visible(false)
	show_boss_health(false)
	if module_tree_screen != null:
		if active_overlay != "module_tree":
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

func update_pattern_label(text: String, alpha: float) -> void:
	if pattern_label != null:
		pattern_label.text = text
		pattern_label.modulate.a = alpha

func _set_gameplay_hud_visible(p_visible: bool) -> void:
	for node in [
		time_label,
		score_label,
		best_label,
		coin_label,
		mode_label,
		hint_label,
		pattern_label,
		combo_ui_container,
		energy_bar,
		hearts_container,
		boss_hearts_container,
		boss_label,
	]:
		if node != null and is_instance_valid(node):
			node.visible = p_visible

func _init_heart_labels() -> void:
	heart_labels.clear()
	if hearts_container == null:
		return
	for child in hearts_container.get_children():
		if child is Label:
			heart_labels.append(child as Label)
	heart_labels.sort_custom(func(a: Label, b: Label) -> bool: return String(a.name).naturalnocasecmp_to(String(b.name)) < 0)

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


var boss_hearts_container: HBoxContainer = null
var boss_label: Label = null
var boss_heart_nodes: Array[Control] = []

func show_boss_health(p_show: bool, max_hp: float = 8.0) -> void:
	if p_show:
		if boss_hearts_container != null and is_instance_valid(boss_hearts_container):
			boss_hearts_container.queue_free()
		if boss_label != null and is_instance_valid(boss_label):
			boss_label.queue_free()
		boss_heart_nodes.clear()

		# Setup Name Label above the hearts
		boss_label = Label.new()
		boss_label.name = "BossLabel"
		boss_label.text = "BOSS - TIME ANOMALY OUTPOST"
		boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		boss_label.custom_minimum_size = Vector2(800.0, 30.0)
		boss_label.position = Vector2((1920.0 - 800.0) * 0.5, 14.0)
		
		var label_settings := LabelSettings.new()
		label_settings.font_color = Color(1.0, 0.25, 0.2)
		label_settings.font_size = 18
		label_settings.outline_color = Color(1.0, 0.1, 0.0, 0.3)
		label_settings.outline_size = 4
		boss_label.label_settings = label_settings
		add_child(boss_label)

		# Setup HBoxContainer for hearts
		boss_hearts_container = HBoxContainer.new()
		boss_hearts_container.name = "BossHeartsContainer"
		boss_hearts_container.alignment = BoxContainer.ALIGNMENT_CENTER
		var heart_count := int(ceil(max_hp))
		var heart_size := Vector2(36.0, 36.0)
		var spacing := 6.0
		boss_hearts_container.add_theme_constant_override("separation", int(spacing))
		var total_width := float(heart_count) * heart_size.x + float(heart_count - 1) * spacing
		boss_hearts_container.custom_minimum_size = Vector2(total_width, heart_size.y)
		boss_hearts_container.position = Vector2((1920.0 - total_width) * 0.5, 48.0)
		add_child(boss_hearts_container)

		# Add hearts
		for i in range(heart_count):
			var heart := BossHeart.new(heart_size)
			boss_hearts_container.add_child(heart)
			boss_heart_nodes.append(heart)

	else:
		if boss_hearts_container != null and is_instance_valid(boss_hearts_container):
			boss_hearts_container.queue_free()
			boss_hearts_container = null
		if boss_label != null and is_instance_valid(boss_label):
			boss_label.queue_free()
			boss_label = null
		boss_heart_nodes.clear()

func update_boss_health(current_hp: float) -> void:
	for i in range(boss_heart_nodes.size()):
		var heart := boss_heart_nodes[i]
		if heart != null and is_instance_valid(heart):
			var fill_ratio := clampf(current_hp - float(i), 0.0, 1.0)
			heart.fill_ratio = fill_ratio


class BossHeart extends Control:
	var fill_ratio: float = 1.0:
		set(val):
			fill_ratio = clampf(val, 0.0, 1.0)
			if fill_clip != null:
				fill_clip.size = Vector2(heart_size.x * fill_ratio, heart_size.y)
				fill_clip.queue_redraw()
			queue_redraw()

	var fill_clip: Control
	var fill_graphic: Control
	var heart_size: Vector2

	func _init(p_size: Vector2) -> void:
		heart_size = p_size
		custom_minimum_size = heart_size
		
		# Create the clipping child
		fill_clip = Control.new()
		fill_clip.name = "FillClip"
		fill_clip.clip_contents = true
		fill_clip.custom_minimum_size = heart_size
		fill_clip.size = heart_size
		add_child(fill_clip)
		
		# Create the grandchild to prevent clipping of draw() relative coordinates
		fill_graphic = Control.new()
		fill_graphic.name = "FillGraphic"
		fill_graphic.custom_minimum_size = heart_size
		fill_graphic.size = heart_size
		fill_clip.add_child(fill_graphic)
		
		# Connect the draw signal of fill_graphic to draw the foreground heart
		fill_graphic.draw.connect(_draw_foreground)

	func _draw() -> void:
		# Draw the background/empty heart
		var dark_color := Color(0.22, 0.06, 0.08, 0.85)
		var outline_color := Color(1.0, 0.25, 0.2, 0.35)
		_draw_heart_shape(self, dark_color)
		_draw_heart_outline(self, outline_color, 2.0)

	func _draw_foreground() -> void:
		# Draw the foreground/filled heart
		var fill_color := Color(1.0, 0.24, 0.15)
		_draw_heart_shape(fill_graphic, fill_color)
		_draw_heart_outline(fill_graphic, Color(1.0, 0.65, 0.2, 0.8), 1.5)

	func _draw_heart_shape(canvas: CanvasItem, color: Color) -> void:
		var center := heart_size * 0.5
		var heart_scale := minf(heart_size.x, heart_size.y)
		var points := PackedVector2Array()
		var steps := 28
		for i in range(steps):
			var t := float(i) / float(steps) * TAU
			var x := 16.0 * pow(sin(t), 3.0)
			var y := -(13.0 * cos(t) - 5.0 * cos(2.0*t) - 2.0 * cos(3.0*t) - cos(4.0*t))
			var px := center.x + x * (heart_scale * 0.026)
			var py := center.y + (y + 2.5) * (heart_scale * 0.026)
			points.append(Vector2(px, py))
		canvas.draw_polygon(points, PackedColorArray([color]))

	func _draw_heart_outline(canvas: CanvasItem, color: Color, width: float) -> void:
		var center := heart_size * 0.5
		var heart_scale := minf(heart_size.x, heart_size.y)
		var points := PackedVector2Array()
		var steps := 28
		for i in range(steps + 1):
			var t := float(i % steps) / float(steps) * TAU
			var x := 16.0 * pow(sin(t), 3.0)
			var y := -(13.0 * cos(t) - 5.0 * cos(2.0*t) - 2.0 * cos(3.0*t) - cos(4.0*t))
			var px := center.x + x * (heart_scale * 0.026)
			var py := center.y + (y + 2.5) * (heart_scale * 0.026)
			points.append(Vector2(px, py))
		canvas.draw_polyline(points, color, width)
