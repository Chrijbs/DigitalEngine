extends CanvasLayer
class_name HUD

@onready var time_label: Label = $TimeLabel
@onready var score_label: Label = $ScoreLabel
@onready var best_label: Label = $BestLabel
@onready var mode_label: Label = $ModeLabel
@onready var hint_label: Label = $HintLabel
@onready var pattern_label: Label = $PatternLabel
@onready var overlay_label: Label = $OverlayLabel

@onready var combo_ui_container: VBoxContainer = $ComboUI
@onready var combo_ui_label: Label = $ComboUI/ComboLabel
@onready var combo_ui_bar: ProgressBar = $ComboUI/ComboProgressBar
@onready var combo_ui_fill_style: StyleBoxFlat = combo_ui_bar.get_theme_stylebox("fill") as StyleBoxFlat

@onready var near_death_overlay: ColorRect = $NearDeathOverlay
@onready var near_death_material: ShaderMaterial = near_death_overlay.material as ShaderMaterial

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

@export_multiline var tutorial_text := "时间油门\n\n目标：在不断推进的敌人阵列中坚持更久，并尽可能获得高分。\n\n控制：\nW / S：上下移动\n鼠标左键：加速，获得更高得分并拉开身后的崩塌墙\n鼠标右键：减速，更容易擦边和吸收蓝色时间碎片\nE：能量满后释放时间爆发，清理前方危险\n\n规则：\n红色单位是敌人，撞上会损失时间。\n蓝色碎片可以恢复时间，但需要减速吸收。\n贴近敌人擦边可以充能并获得奖励。\n高速擦过发光敌人会触发连锁爆炸。\n\n按 Space 开始"
@export var hint_text := "W/S：上下移动  |  鼠标左键：起跑加速  |  鼠标右键：急停减速  |  E：时间爆发  |  R：重开  |  Esc：暂停"
@export var tutorial_color := Color(0.88, 0.96, 1.0)
@export var game_over_color := Color(1.0, 0.86, 0.55)
@export var pause_color := Color(0.86, 0.94, 1.0)

func _ready() -> void:
	if near_death_overlay != null:
		move_child(near_death_overlay, 0)
		near_death_overlay.hide()
	
	# Hide extra hearts if there are any
	for i in range(4, 11):
		var path = "Hearts/Heart%02d" % i
		if has_node(path):
			get_node(path).hide()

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
	overlay_label.text = tutorial_text
	overlay_label.add_theme_color_override("font_color", tutorial_color)

func show_evolution_ui(choices: Array) -> void:
	overlay_label.text = "选择进化\n\n%s：%s\n%s：%s\n%s：%s" % [
		String(choices[0]["name"]), String(choices[0]["desc"]),
		String(choices[1]["name"]), String(choices[1]["desc"]),
		String(choices[2]["name"]), String(choices[2]["desc"]),
	]
	overlay_label.add_theme_color_override("font_color", game_over_color)

func show_game_over_ui(score: float) -> void:
	overlay_label.text = "时间耗尽\n得分 %d\n按 R 重开" % int(score)
	overlay_label.add_theme_color_override("font_color", game_over_color)

func show_paused_ui() -> void:
	overlay_label.text = "已暂停\n按 Esc 继续"
	overlay_label.add_theme_color_override("font_color", pause_color)

func clear_overlay() -> void:
	overlay_label.text = ""

func update_pattern_label(text: String, alpha: float) -> void:
	if pattern_label != null:
		pattern_label.text = text
		pattern_label.modulate.a = alpha
