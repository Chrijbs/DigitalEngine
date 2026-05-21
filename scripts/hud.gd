extends CanvasLayer
class_name HUD

@onready var time_label: Label = $TimeLabel
@onready var score_label: Label = $ScoreLabel
@onready var best_label: Label = $BestLabel
@onready var mode_label: Label = $ModeLabel
@onready var hint_label: Label = $HintLabel
@onready var pattern_label: Label = $PatternLabel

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

@onready var heart_labels: Array[Label] = [
	$Hearts/Heart01,
	$Hearts/Heart02,
	$Hearts/Heart03,
]

@export var normal_mode_color := Color(0.86, 0.9, 0.96)
@export var slow_mode_color := Color(0.5, 0.75, 1.0)
@export var fast_mode_color := Color(1.0, 0.68, 0.26)
@export var heart_full_color := Color(1.0, 0.24, 0.22)
@export var heart_empty_color := Color(0.22, 0.08, 0.1)

func _ready() -> void:
	if near_death_overlay != null:
		move_child(near_death_overlay, 0)
		near_death_overlay.hide()
	
	# Hide extra hearts if there are any
	for i in range(4, 11):
		var path = "Hearts/Heart%02d" % i
		if has_node(path):
			get_node(path).hide()
			
	clear_overlay()

func update_time(time_left: float) -> void:
	time_label.text = "时间  %05.2f" % maxf(time_left, 0.0)

func update_score(score: float, best_score: int) -> void:
	score_label.text = "得分  %07d" % int(score)
	best_label.text = "最高  %07d" % best_score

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

func update_combo(combo_stacks: int, max_combo_stacks: int, combo_timer: float, combo_window_seconds: float, combo_multiplier: float, delta: float) -> void:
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
		
		combo_ui_label.add_theme_color_override("font_color", combo_color)
		if combo_ui_fill_style != null:
			combo_ui_fill_style.bg_color = combo_color
	else:
		combo_ui_container.hide()

func update_hearts(lives: int) -> void:
	for i in range(heart_labels.size()):
		var label := heart_labels[i]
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
	clear_overlay()
	if tutorial_screen != null:
		tutorial_screen.show()

func show_evolution_ui(choices: Array) -> void:
	clear_overlay()
	if evolution_screen != null:
		evolution_screen.set_choices(choices)
		evolution_screen.show()

func show_game_over_ui(score: float, best_score: int) -> void:
	clear_overlay()
	if game_over_screen != null:
		game_over_screen.set_scores(score, best_score)
		game_over_screen.show()

func show_paused_ui() -> void:
	clear_overlay()
	if pause_screen != null:
		pause_screen.show()

func clear_overlay() -> void:
	if tutorial_screen != null:
		tutorial_screen.hide()
	if pause_screen != null:
		pause_screen.hide()
	if game_over_screen != null:
		game_over_screen.hide()
	if evolution_screen != null:
		evolution_screen.hide()

func update_pattern_label(text: String, alpha: float) -> void:
	if pattern_label != null:
		pattern_label.text = text
		pattern_label.modulate.a = alpha
