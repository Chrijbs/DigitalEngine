extends Node2D

enum SpeedMode { SLOW, NORMAL, FAST }

const HAZARD := &"hazard"
const TIME_SHARD := &"time_shard"
const BOOST_GATE := &"boost_gate"
const SAVE_PATH := "user://time_throttle_traverse.cfg"
const VERTICAL_SLOTS := 6
const EquipmentLibraryScript := preload("res://scripts/equipment_library.gd")

@export_group("时间")
@export var start_time_seconds := 60.0
@export var slow_timer_rate := 1.35
@export var fast_timer_rate := 0.45
@export var max_time_seconds := 120.0
@export var time_throttle_acceleration := 2.8
@export var time_throttle_return_speed := 2.2
@export var fast_launch_acceleration := 2.4
@export var fast_launch_max_speed := 1.75
@export var brake_force := 5.6
@export var throttle_coast_drag := 2.4
@export var brake_forward_drift_speed := 280.0
@export var brake_forward_drift_decay := 600.0

@export_group("玩家手感")
@export var player_move_speed := 600.0
@export var player_acceleration := 2000.0
@export var player_drag := 900.0
@export var slow_player_speed_scale := 0.5
@export var fast_player_speed_scale := 2

@export_group("速度模式")
@export var base_scroll_speed := 360.0
@export var slow_world_scale := 0.52
@export var fast_world_scale := 3
@export var slow_score_multiplier := 0.45
@export var fast_score_multiplier := 3.0

@export_group("碰撞与奖励")
@export var collision_penalty_seconds := 12.0
@export var time_shard_bonus_seconds := 3.6
@export var boost_gate_bonus_seconds := 0.5
@export var fast_collision_penalty_multiplier := 1.85
@export var slow_collision_penalty_multiplier := 0.9
@export var near_miss_gap := 22.0
@export var normal_graze_distance := 38.0
@export var slow_graze_distance := 64.0
@export var near_miss_score := 90.0
@export var near_miss_fast_time_bonus := 0.1
@export var time_shard_spawn_min := 3.2
@export var time_shard_spawn_max := 4.8
@export var time_shard_edge_bias := 0.7
@export var slow_graze_time_bonus := 0.46
@export var fast_combo_time_refund_per_stack := 0.045
@export var perfect_column_time_bonus := 0.22

@export_group("得分")
@export var base_score_per_second := 28.0

@export_group("连锁")
@export var combo_window_seconds := 2.2
@export var combo_bonus_per_stack := 0.16
@export var max_combo_stacks := 12
@export var unstable_explosion_radius := 190.0
@export var unstable_explosion_score := 650.0

@export_group("生成与难度")
@export var difficulty_speed_growth := 0.024
@export var hazard_width_range := Vector2(70.0, 118.0)
@export var hazard_height_range := Vector2(34.0, 62.0)
@export var hazard_speed_factor_range := Vector2(0.88, 1.18)
@export var formation_spawn_gap_min := 2.15
@export var formation_spawn_gap_max := 3.25
@export var formation_gap_difficulty_reduction := 0.009
@export var formation_lane_jitter := 0.0
@export var formation_column_jitter := 0.0

@export_group("激光墙")
@export var death_wall_slow_advance_speed := 72.0
@export var death_wall_normal_advance_speed := 10.0
@export var death_wall_fast_retreat_speed := 175.0
@export var death_wall_contact_grace := 0.85
@export var death_wall_damage_per_second := 3.0
@export var death_wall_start_offset := 110.0

@export_group("高速过载")
@export var fast_overdrive_threshold := 0.72
@export var fast_overdrive_grace := 1.25
@export var fast_overdrive_damage_per_second := 4.5
@export var fast_overdrive_hitbox_scale := 0.22
@export var boost_burst_threshold := 0.68

@export_group("局内进化")
@export var evolution_score_step := 100000.0
@export var evolution_max_stages := 3

@export_group("游戏区域")
@export var play_area_margin_left := 96.0
@export var play_area_margin_right := 96.0
@export var play_area_top := 180.0
@export var play_area_bottom_margin := 110.0

@export_group("视觉尺寸")
@export var player_collision_size := Vector2(52.0, 42.0)
@export var player_visual_size := Vector2(64.0, 52.0)
@export var hazard_texture_scale := 1.15
@export var time_shard_visual_size := Vector2(42.0, 42.0)
@export var boost_gate_visual_size := Vector2(54.0, 54.0)
@export var speed_effect_visual_size := Vector2(42.0, 42.0)

@export_group("UI 文本")
@export_multiline var tutorial_text := "时间油门\n\n目标：在不断推进的敌人阵列中坚持更久，并尽可能获得高分。\n\n控制：\nW / S：上下移动\n鼠标左键：加速，获得更高得分并拉开身后的崩塌墙\n鼠标右键：减速，更容易擦边和吸收蓝色时间碎片\nE：能量满后释放时间爆发，清理前方危险\n\n规则：\n红色单位是敌人，撞上会损失时间。\n蓝色碎片可以恢复时间，但需要减速吸收。\n贴近敌人擦边可以充能并获得奖励。\n高速擦过发光敌人会触发连锁爆炸。\n\n按 Space 开始"
@export var hint_text := "W/S：上下移动  |  鼠标左键：起跑加速  |  鼠标右键：急停减速  |  E：时间爆发  |  R：重开  |  Esc：暂停"

@export_group("UI 颜色")
@export var normal_mode_color := Color(0.86, 0.9, 0.96)
@export var slow_mode_color := Color(0.5, 0.75, 1.0)
@export var fast_mode_color := Color(1.0, 0.68, 0.26)
@export var combo_active_color := Color(1.0, 0.72, 0.24)
@export var combo_inactive_color := Color(0.64, 0.72, 0.82)
@export var heart_full_color := Color(1.0, 0.24, 0.22)
@export var heart_empty_color := Color(0.22, 0.08, 0.1)
@export var tutorial_color := Color(0.88, 0.96, 1.0)
@export var game_over_color := Color(1.0, 0.86, 0.55)
@export var pause_color := Color(0.86, 0.94, 1.0)

@export_group("素材")
@export var background_texture: Texture2D
@export var player_texture: Texture2D
@export var hazard_texture: Texture2D
@export var time_shard_texture: Texture2D
@export var boost_gate_texture: Texture2D
@export var speed_effect_texture: Texture2D

var rng := RandomNumberGenerator.new()
var entities: Array = []
var particles: Array = []
var floaty_texts: Array = []
var formations: Array = []
var pending_ships: Array = []

var time_left := start_time_seconds
var score := 0.0
var best_score := 0
var survival_time := 0.0
var player_position := Vector2.ZERO
var player_velocity := Vector2.ZERO
var combo_stacks := 0
var combo_timer := 0.0
var active_mode := SpeedMode.NORMAL
var time_throttle := 0.0
var throttle_velocity := 0.0
var brake_drift_velocity := 0.0
var fast_overdrive_time := 0.0
var invulnerable_time := 0.0
var shake_time := 0.0
var shake_strength := 0.0
var tutorial_active := true
var game_over := false
var paused := false
var lives := 3

var current_formation_name := ""
var formation_cooldown := 1.5
var time_shard_spawn_timer := 3.4
var pattern_announcement_timer := 0.0

var energy := 0.0
var max_energy := 80.0
var shockwave_active := false
var shockwave_radius := 0.0
var shockwave_center := Vector2.ZERO
var death_wall_x := -100.0
var death_wall_contact_time := 0.0

var evolution_pending := false
var evolution_stage := 0
var next_evolution_score := 100000.0
var evolution_choices: Array = []
var available_equipment: Array = []
var selected_equipment: Array = []
var time_shard_magnet_range := 220.0
var graze_gain_scale := 1.0
var unstable_radius_scale := 1.0
var unstable_score_scale := 1.0
var death_wall_fast_retreat_bonus := 0.0
var boost_catapult_time := 0.0
var boost_catapult_velocity := 0.0
var hit_flash_time := 0.0

@onready var time_label: Label = $HUD/TimeLabel
@onready var score_label: Label = $HUD/ScoreLabel
@onready var best_label: Label = $HUD/BestLabel
@onready var combo_label: Label = $HUD/ComboLabel
@onready var mode_label: Label = $HUD/ModeLabel
@onready var hint_label: Label = $HUD/HintLabel
@onready var pattern_label: Label = $HUD/PatternLabel
@onready var overlay_label: Label = $HUD/OverlayLabel
@onready var collect_sound: AudioStreamPlayer = $CollectSound
@onready var hit_sound: AudioStreamPlayer = $HitSound
@onready var heart_labels: Array[Label] = [
	$HUD/Hearts/Heart01,
	$HUD/Hearts/Heart02,
	$HUD/Hearts/Heart03,
]
@onready var default_font: Font = overlay_label.get_theme_font(&"font")

var combo_ui_container: VBoxContainer
var combo_ui_label: Label
var combo_ui_bar: ProgressBar
var combo_ui_fill_style: StyleBoxFlat

var near_death_grace_timer := 0.0
var near_death_overlay: ColorRect
var near_death_material: ShaderMaterial
var rescue_flash_time := 0.0
var rescue_slowmo_timer := 0.0


func _ready() -> void:
	rng.randomize()
	_load_best_score()
	_init_formations()

	# Hide extra hearts since player only has 3 lives
	if has_node("HUD/Hearts/Heart04"):
		get_node("HUD/Hearts/Heart04").hide()
		get_node("HUD/Hearts/Heart05").hide()
		get_node("HUD/Hearts/Heart06").hide()
		get_node("HUD/Hearts/Heart07").hide()
		get_node("HUD/Hearts/Heart08").hide()
		get_node("HUD/Hearts/Heart09").hide()
		get_node("HUD/Hearts/Heart10").hide()

	_setup_combo_ui()
	_setup_near_death_ui()
	_reset_run(true)


func _setup_combo_ui() -> void:
	# Hide original combo label
	if has_node("HUD/ComboLabel"):
		$HUD/ComboLabel.hide()

	# Create a VBoxContainer to hold the label and the progress bar
	combo_ui_container = VBoxContainer.new()
	combo_ui_container.name = "ComboUI"
	
	# Position it at the top center of the screen
	combo_ui_container.anchor_left = 0.5
	combo_ui_container.anchor_right = 0.5
	combo_ui_container.anchor_top = 0.0
	combo_ui_container.anchor_bottom = 0.0
	combo_ui_container.offset_left = -200
	combo_ui_container.offset_right = 200
	combo_ui_container.offset_top = 20
	combo_ui_container.offset_bottom = 75
	combo_ui_container.custom_minimum_size = Vector2(400, 55)
	
	combo_ui_container.grow_horizontal = Control.GROW_DIRECTION_BOTH
	combo_ui_container.grow_vertical = Control.GROW_DIRECTION_END
	
	combo_ui_container.add_theme_constant_override("separation", 4)
	
	# Create Label
	combo_ui_label = Label.new()
	combo_ui_label.name = "ComboLabel"
	combo_ui_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_ui_label.add_theme_font_size_override("font_size", 22)
	combo_ui_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	combo_ui_label.add_theme_constant_override("shadow_offset_x", 1)
	combo_ui_label.add_theme_constant_override("shadow_offset_y", 1)
	combo_ui_label.add_theme_constant_override("shadow_outline_size", 2)
	combo_ui_container.add_child(combo_ui_label)
	
	# Create ProgressBar
	combo_ui_bar = ProgressBar.new()
	combo_ui_bar.name = "ComboProgressBar"
	combo_ui_bar.custom_minimum_size = Vector2(400, 10)
	combo_ui_bar.show_percentage = false
	combo_ui_bar.min_value = 0.0
	combo_ui_bar.max_value = combo_window_seconds
	combo_ui_bar.value = 0.0
	
	# Create StyleBoxFlat for background
	var style_bg := StyleBoxFlat.new()
	style_bg.bg_color = Color(0.06, 0.06, 0.12, 0.5)
	style_bg.border_width_left = 1
	style_bg.border_width_top = 1
	style_bg.border_width_right = 1
	style_bg.border_width_bottom = 1
	style_bg.border_color = Color(0.25, 0.35, 0.45, 0.4)
	style_bg.set_corner_radius_all(5)
	combo_ui_bar.add_theme_stylebox_override("background", style_bg)
	
	# Create StyleBoxFlat for fill
	combo_ui_fill_style = StyleBoxFlat.new()
	combo_ui_fill_style.bg_color = combo_active_color
	combo_ui_fill_style.set_corner_radius_all(5)
	combo_ui_bar.add_theme_stylebox_override("fill", combo_ui_fill_style)
	
	combo_ui_container.add_child(combo_ui_bar)
	$HUD.add_child(combo_ui_container)
	
	# Start hidden
	combo_ui_container.modulate.a = 0.0
	combo_ui_container.hide()


func _setup_near_death_ui() -> void:
	near_death_overlay = ColorRect.new()
	near_death_overlay.name = "NearDeathOverlay"
	near_death_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	near_death_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Create custom desaturation screen shader
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\n" + \
	              "uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;\n" + \
	              "uniform float desaturation : hint_range(0.0, 1.0) = 0.0;\n" + \
	              "void fragment() {\n" + \
	              "    vec4 color = texture(screen_texture, SCREEN_UV);\n" + \
	              "    float luma = dot(color.rgb, vec3(0.299, 0.587, 0.114));\n" + \
	              "    COLOR.rgb = mix(color.rgb, vec3(luma), desaturation);\n" + \
	              "    COLOR.a = 1.0;\n" + \
	              "}"
	
	near_death_material = ShaderMaterial.new()
	near_death_material.shader = shader
	near_death_material.set_shader_parameter("desaturation", 0.0)
	near_death_overlay.material = near_death_material
	
	$HUD.add_child(near_death_overlay)
	# Move child to 0 so it's rendered behind HUD text/labels
	$HUD.move_child(near_death_overlay, 0)
	near_death_overlay.hide()


func _process(delta: float) -> void:
	if tutorial_active or paused or game_over or evolution_pending:
		_update_ui()
		queue_redraw()
		return

	# Decrement screen flash timer using real delta
	rescue_flash_time = maxf(rescue_flash_time - delta, 0.0)

	# Handle Near-Death Grace desaturation overlay and countdown
	var gameplay_delta := delta
	if near_death_grace_timer > 0.0:
		near_death_grace_timer = maxf(near_death_grace_timer - delta, 0.0)
		if near_death_grace_timer <= 0.0:
			# Player failed to rescue themselves, die!
			time_left = 0.0
			_end_run()
			_update_ui()
			queue_redraw()
			return
		
		# Drive desaturation shader parameter: screen gets grayer
		if near_death_overlay != null and near_death_material != null:
			near_death_overlay.show()
			var ratio := (3.0 - near_death_grace_timer) / 3.0
			near_death_material.set_shader_parameter("desaturation", ratio)
	else:
		if near_death_overlay != null:
			near_death_overlay.hide()

	# Handle resurrection brief slow-motion
	if rescue_slowmo_timer > 0.0:
		rescue_slowmo_timer = maxf(rescue_slowmo_timer - delta, 0.0)
		gameplay_delta = delta * 0.15 # 15% speed slow-mo for recovery satisfaction

	_update_time_throttle(gameplay_delta)
	active_mode = _get_speed_mode()

	var world_scale := _get_world_scale()
	var timer_rate := _get_timer_rate()
	var score_multiplier := _get_total_score_multiplier()
	var difficulty := minf(1.6, 1.0 + survival_time * difficulty_speed_growth)
	var scroll_speed := base_scroll_speed * world_scale * difficulty
	var normal_scroll_speed := base_scroll_speed * difficulty

	survival_time += gameplay_delta
	time_left -= gameplay_delta * timer_rate
	if active_mode == SpeedMode.FAST and combo_stacks > 0:
		var flow_refund := minf(0.55, float(combo_stacks) * fast_combo_time_refund_per_stack)
		time_left = minf(time_left + gameplay_delta * flow_refund, max_time_seconds)
	score += gameplay_delta * base_score_per_second * score_multiplier * world_scale
	if fast_overdrive_time > fast_overdrive_grace:
		var overdrive_pressure := minf(2.0, fast_overdrive_time - fast_overdrive_grace)
		time_left -= fast_overdrive_damage_per_second * overdrive_pressure * gameplay_delta

	_update_player(gameplay_delta)
	_update_combo(gameplay_delta)
	_update_death_wall(gameplay_delta)
	_update_fx(gameplay_delta)
	_update_formation_spawner(gameplay_delta)
	_update_time_shard_spawner(gameplay_delta)
	_update_entities(gameplay_delta, scroll_speed, normal_scroll_speed, score_multiplier)
	invulnerable_time = maxf(invulnerable_time - gameplay_delta, 0.0)
	hit_flash_time = maxf(hit_flash_time - gameplay_delta, 0.0)
	_update_screen_shake(gameplay_delta)
	_check_evolution()

	if time_left <= 0.0:
		_end_run()

	_update_ui()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.keycode
		var physical_key: int = event.physical_keycode

		if tutorial_active and key == KEY_SPACE:
			_reset_run(false)
			return

		if evolution_pending:
			if key == KEY_1:
				_apply_evolution_choice(0)
			elif key == KEY_2:
				_apply_evolution_choice(1)
			elif key == KEY_3:
				_apply_evolution_choice(2)
			return

		if physical_key == KEY_R:
			_reset_run()
		elif key == KEY_ESCAPE:
			if not game_over and not tutorial_active:
				paused = not paused
		elif key == KEY_E:
			if not game_over and not tutorial_active and not paused and energy >= max_energy:
				_trigger_time_burst()


func _draw() -> void:
	_draw_background()
	_draw_time_overlay()
	_draw_play_area()
	_draw_formation_preview()
	_draw_death_wall()
	_draw_entities()
	_draw_particles()
	_draw_shockwave()
	_draw_player()
	_draw_floaty_texts()
	_draw_energy_bar()

	if hit_flash_time > 0.0:
		var play := _play_rect()
		var flash_alpha := 0.45 * (hit_flash_time / 0.25)
		draw_rect(play, Color(1.0, 0.1, 0.1, flash_alpha))

	if rescue_flash_time > 0.0:
		var play := _play_rect()
		var flash_alpha := 0.55 * (rescue_flash_time / 0.45)
		draw_rect(play, Color(0.2, 1.0, 0.4, flash_alpha))


func _reset_run(show_tutorial := false) -> void:
	entities.clear()
	pending_ships.clear()
	particles.clear()
	floaty_texts.clear()
	time_left = start_time_seconds
	score = 0.0
	survival_time = 0.0
	player_position = Vector2(_play_rect().position.x + 180.0, _play_rect().get_center().y)
	player_velocity = Vector2.ZERO
	combo_stacks = 0
	combo_timer = 0.0
	active_mode = SpeedMode.NORMAL
	time_throttle = 0.0
	throttle_velocity = 0.0
	brake_drift_velocity = 0.0
	fast_overdrive_time = 0.0
	invulnerable_time = 0.0
	shake_time = 0.0
	shake_strength = 0.0
	tutorial_active = show_tutorial
	game_over = false
	paused = false
	lives = 3
	current_formation_name = ""
	formation_cooldown = 1.5
	time_shard_spawn_timer = 3.4
	pattern_announcement_timer = 0.0
	energy = 0.0
	max_energy = 60.0
	shockwave_active = false
	shockwave_radius = 0.0
	death_wall_x = -100.0
	death_wall_contact_time = 0.0
	evolution_pending = false
	evolution_stage = 0
	next_evolution_score = evolution_score_step
	available_equipment = EquipmentLibraryScript.all_items()
	selected_equipment.clear()
	time_shard_magnet_range = 220.0
	graze_gain_scale = 1.0
	unstable_radius_scale = 1.0
	unstable_score_scale = 1.0
	death_wall_fast_retreat_bonus = 0.0
	boost_catapult_time = 0.0
	boost_catapult_velocity = 0.0
	hit_flash_time = 0.0
	near_death_grace_timer = 0.0
	rescue_flash_time = 0.0
	rescue_slowmo_timer = 0.0
	if near_death_overlay != null:
		near_death_overlay.hide()
	if near_death_material != null:
		near_death_material.set_shader_parameter("desaturation", 0.0)

	if pattern_label != null:
		pattern_label.text = ""
		pattern_label.modulate.a = 0.0

	if not show_tutorial:
		_select_next_formation()

	_update_ui()
	queue_redraw()


func _end_run() -> void:
	game_over = true
	time_left = 0.0
	if int(score) > best_score:
		best_score = int(score)
		_save_best_score()


func _update_time_throttle(delta: float) -> void:
	var fast_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var slow_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

	if fast_pressed and not slow_pressed:
		throttle_velocity = minf(throttle_velocity + fast_launch_acceleration * delta, fast_launch_max_speed)
		time_throttle = minf(1.0, time_throttle + throttle_velocity * delta)
	elif slow_pressed and not fast_pressed:
		if time_throttle > 0.08:
			brake_drift_velocity = maxf(brake_drift_velocity, brake_forward_drift_speed * clampf(time_throttle, 0.0, 1.0))
		throttle_velocity = minf(throttle_velocity, 0.0)
		time_throttle = move_toward(time_throttle, -1.0, brake_force * delta)
	else:
		throttle_velocity = move_toward(throttle_velocity, 0.0, throttle_coast_drag * delta)
		time_throttle = move_toward(time_throttle, 0.0, time_throttle_return_speed * delta)

	time_throttle = clampf(time_throttle, -1.0, 1.0)

	if time_throttle > fast_overdrive_threshold:
		fast_overdrive_time += delta * ((time_throttle - fast_overdrive_threshold) / maxf(0.01, 1.0 - fast_overdrive_threshold))
	else:
		fast_overdrive_time = maxf(fast_overdrive_time - delta * 1.35, 0.0)


func _update_player(delta: float) -> void:
	var input := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input.y += 1.0

	if input.length_squared() > 1.0:
		input = input.normalized()

	# 弹射状态更新：减少剩余弹射时间，衰减弹射速度，降低上下控制灵敏度
	var is_catapulting := boost_catapult_time > 0.0
	if is_catapulting:
		boost_catapult_time = maxf(boost_catapult_time - delta, 0.0)
		boost_catapult_velocity = move_toward(boost_catapult_velocity, 0.0, 950.0 * delta)
		input.y *= 0.15 # 难以控制移动

	var mode_speed_scale := 1.0
	if time_throttle < 0.0:
		mode_speed_scale = lerpf(1.0, slow_player_speed_scale, -time_throttle)
	elif time_throttle > 0.0:
		mode_speed_scale = lerpf(1.0, fast_player_speed_scale, time_throttle)

	var home_x := _play_rect().position.x + 180.0
	# 弹射状态中，禁用 X 轴原点拉回力（避免阻碍向前推进），只有在非弹射状态才拉回
	var target_x_vel := 0.0 if is_catapulting else (home_x - player_position.x) * 4.0
	var target_velocity := Vector2(target_x_vel, input.y * player_move_speed * mode_speed_scale)
	if input.length_squared() > 0.0:
		player_velocity = player_velocity.move_toward(target_velocity, player_acceleration * delta)
	else:
		player_velocity = player_velocity.move_toward(Vector2.ZERO, player_drag * delta)

	player_position += player_velocity * delta
	if is_catapulting:
		player_position.x += boost_catapult_velocity * delta

	if brake_drift_velocity > 0.0:
		player_position.x += brake_drift_velocity * delta
		brake_drift_velocity = maxf(brake_drift_velocity - brake_forward_drift_decay * delta, 0.0)
	var bounds := _play_rect().grow(-18.0)
	player_position.x = clampf(player_position.x, bounds.position.x, bounds.end.x)
	player_position.y = clampf(player_position.y, bounds.position.y, bounds.end.y)
	if is_equal_approx(player_position.x, bounds.position.x) or is_equal_approx(player_position.x, bounds.end.x):
		player_velocity.x = 0.0
	if is_equal_approx(player_position.y, bounds.position.y) or is_equal_approx(player_position.y, bounds.end.y):
		player_velocity.y = 0.0


func _get_speed_mode() -> int:
	if time_throttle > 0.25:
		return SpeedMode.FAST
	if time_throttle < -0.25:
		return SpeedMode.SLOW
	return SpeedMode.NORMAL


func _get_world_scale() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, fast_world_scale, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_world_scale, -time_throttle)
	return 1.0


func _get_timer_rate() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, fast_timer_rate, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_timer_rate, -time_throttle)
	return 1.0


func _get_score_multiplier() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, fast_score_multiplier, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_score_multiplier, -time_throttle)
	return 1.0


func _get_total_score_multiplier() -> float:
	return _get_score_multiplier() * _get_combo_multiplier()


func _get_combo_multiplier() -> float:
	return 1.0 + float(combo_stacks) * combo_bonus_per_stack


func _update_combo(delta: float) -> void:
	if combo_stacks <= 0:
		combo_timer = 0.0
		return

	var drain := delta
	if active_mode == SpeedMode.SLOW:
		drain *= 1.9
	elif active_mode == SpeedMode.FAST:
		drain *= 0.65

	combo_timer -= drain
	if combo_timer <= 0.0:
		combo_stacks = maxi(0, combo_stacks - 1)
		combo_timer = combo_window_seconds if combo_stacks > 0 else 0.0


func _add_combo(amount: int) -> void:
	combo_stacks = mini(max_combo_stacks, combo_stacks + amount)
	combo_timer = combo_window_seconds


func _break_combo() -> void:
	combo_stacks = 0
	combo_timer = 0.0


func _update_death_wall(delta: float) -> void:
	var play := _play_rect()
	if death_wall_x == -100.0:
		death_wall_x = play.position.x - death_wall_start_offset

	if active_mode == SpeedMode.SLOW:
		death_wall_x += lerpf(death_wall_normal_advance_speed, death_wall_slow_advance_speed, -time_throttle) * delta
	elif active_mode == SpeedMode.FAST:
		death_wall_x = maxf(play.position.x - death_wall_start_offset, death_wall_x - (death_wall_fast_retreat_speed + death_wall_fast_retreat_bonus) * time_throttle * delta)
	else:
		death_wall_x += death_wall_normal_advance_speed * delta

	death_wall_x = clampf(death_wall_x, play.position.x - death_wall_start_offset, play.end.x)
	var player_left_edge := player_position.x - _player_size().x * 0.5
	if player_left_edge <= death_wall_x:
		death_wall_contact_time += delta
		var pressure := clampf(death_wall_contact_time / death_wall_contact_grace, 0.0, 1.0)
		_pulse(0.12, lerpf(3.0, 10.0, pressure))
		if death_wall_contact_time >= death_wall_contact_grace:
			time_left -= death_wall_damage_per_second * delta
		if rng.randf() < 0.35:
			_spawn_particle(player_position + Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0)), Vector2(-rng.randf_range(80.0, 200.0), rng.randf_range(-60.0, 60.0)), Color(1.0, 0.2, 0.2, 0.9), 0.35)
	else:
		death_wall_contact_time = maxf(death_wall_contact_time - delta * 2.0, 0.0)


func _update_fx(delta: float) -> void:
	for p in particles:
		p["life"] = float(p["life"]) - delta
		p["pos"] = Vector2(p["pos"]) + Vector2(p["vel"]) * delta
	particles = particles.filter(func(p: Dictionary) -> bool: return float(p["life"]) > 0.0)

	for ft in floaty_texts:
		ft["life"] = float(ft["life"]) - delta
		ft["pos"] = Vector2(ft["pos"]) + Vector2(0.0, -45.0 * delta)
	floaty_texts = floaty_texts.filter(func(ft: Dictionary) -> bool: return float(ft["life"]) > 0.0)

	if shockwave_active:
		shockwave_radius += 2400.0 * delta
		if shockwave_radius >= 1200.0:
			shockwave_active = false

	if pattern_announcement_timer > 0.0:
		pattern_announcement_timer -= delta
		pattern_label.modulate.a = minf(pattern_announcement_timer, 1.0)
	else:
		pattern_label.text = ""


func _update_formation_spawner(delta: float) -> void:
	for i in range(pending_ships.size() - 1, -1, -1):
		pending_ships[i]["delay"] = float(pending_ships[i]["delay"]) - delta
		if float(pending_ships[i]["delay"]) <= 0.0:
			_spawn_formation_ship(pending_ships[i])
			pending_ships.remove_at(i)

	if pending_ships.is_empty():
		formation_cooldown -= delta
		if formation_cooldown <= 0.0:
			_select_next_formation()


func _update_time_shard_spawner(delta: float) -> void:
	time_shard_spawn_timer -= delta

	if time_shard_spawn_timer <= 0.0:
		_spawn_time_shard()
		time_shard_spawn_timer = rng.randf_range(time_shard_spawn_min, time_shard_spawn_max)


func _spawn_formation_ship(ship_data: Dictionary) -> void:
	var spawn_kind: StringName = StringName(String(ship_data.get("kind", "hazard")))
	if spawn_kind == TIME_SHARD or spawn_kind == BOOST_GATE:
		_spawn_formation_pickup(ship_data, spawn_kind)
		return

	var play := _play_rect()
	var subtype: String = String(ship_data.get("subtype", "grunt"))
	var slot: int = int(ship_data["slot"])
	var base_y := _slot_y(slot) + rng.randf_range(-formation_lane_jitter, formation_lane_jitter)
	var spawn_offset: float = float(ship_data.get("spawn_offset", 28.0))
	var spawn_x := play.end.x + spawn_offset + rng.randf_range(-formation_column_jitter, formation_column_jitter)
	var entity := {
		"kind": HAZARD,
		"subtype": subtype,
		"position": Vector2(spawn_x, base_y),
		"base_y": base_y,
		"size": Vector2(70.0, 40.0),
		"speed_factor": 1.0,
		"passed": false,
		"hit": false,
		"grazed": false,
		"tracking": false,
		"rush_timer": -1.0,
		"rushing": false,
		"time_locked": false,
	}

	match subtype:
		"grunt":
			entity["size"] = Vector2(66.0, 36.0)
			entity["speed_factor"] = 1.0
		"blocker":
			entity["size"] = Vector2(104.0, 62.0)
			entity["speed_factor"] = 1.12
			entity["tracking"] = true
		"rusher":
			entity["size"] = Vector2(122.0, 22.0)
			entity["speed_factor"] = 0.0
			entity["rush_timer"] = 0.42
		"anchor":
			entity["size"] = Vector2(82.0, 48.0)
			entity["speed_factor"] = 1.0
			entity["time_locked"] = true
		"unstable":
			entity["size"] = Vector2(54.0, 54.0)
			entity["speed_factor"] = 0.95

	entities.append(entity)


func _spawn_formation_pickup(spawn_data: Dictionary, spawn_kind: StringName) -> void:
	var play := _play_rect()
	var slot: int = int(spawn_data["slot"])
	var spawn_offset: float = float(spawn_data.get("spawn_offset", 28.0))
	var center := Vector2(play.end.x + spawn_offset, _slot_y(slot))
	var size := Vector2(34.0, 34.0)
	var speed_factor := 0.92
	if spawn_kind == BOOST_GATE:
		size = Vector2(54.0, 74.0)
		speed_factor = 1.0
	entities.append({
		"kind": spawn_kind,
		"position": center,
		"size": size,
		"speed_factor": speed_factor,
		"passed": false,
		"hit": false,
		"magnetized": spawn_kind == TIME_SHARD,
	})


func _spawn_time_shard() -> void:
	var play := _play_rect()
	var use_top := rng.randf() < 0.5
	var edge_y := lerpf(play.position.y, play.end.y, 1.0 - time_shard_edge_bias if use_top else time_shard_edge_bias)
	var y := clampf(edge_y + rng.randf_range(-42.0, 42.0), play.position.y + 28.0, play.end.y - 28.0)
	entities.append({
		"kind": TIME_SHARD,
		"position": Vector2(play.end.x + 44.0, y),
		"size": Vector2(34.0, 34.0),
		"speed_factor": 0.92,
		"passed": false,
		"hit": false,
		"magnetized": false,
	})


func _select_next_formation() -> void:
	if formations.is_empty():
		_init_formations()

	var eligible: Array = formations.filter(func(f: Dictionary) -> bool:
		return survival_time >= float(f.get("min_time", 0.0))
	)
	if eligible.is_empty():
		eligible = [formations[0]]

	var possible: Array = eligible.filter(func(f: Dictionary) -> bool:
		return String(f["name"]) != current_formation_name
	)
	if possible.is_empty():
		possible = eligible

	var chosen: Dictionary = possible[rng.randi() % possible.size()]
	current_formation_name = String(chosen["name"])
	pending_ships.clear()
	var delay_offsets: Dictionary = {}
	for ship in Array(chosen["ships"]):
		var delay: float = float(ship.get("delay", 0.0))
		var delay_key: String = "%.2f" % delay
		if not delay_offsets.has(delay_key):
			delay_offsets[delay_key] = 28.0
		pending_ships.append({
			"kind": String(ship.get("kind", "hazard")),
			"subtype": String(ship.get("subtype", "grunt")),
			"slot": int(ship["slot"]),
			"delay": delay,
			"spawn_offset": float(delay_offsets[delay_key]),
		})

	var base_gap := rng.randf_range(formation_spawn_gap_min, formation_spawn_gap_max)
	var difficulty_reduction := minf(0.7, survival_time * formation_gap_difficulty_reduction)
	formation_cooldown = maxf(1.55, base_gap - difficulty_reduction)
	pattern_label.text = current_formation_name
	pattern_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.55))
	pattern_announcement_timer = 2.2
	pattern_label.modulate.a = 1.0


func _init_formations() -> void:
	formations = [
		{
			"name": "双门阵",
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 1, "delay": 0.0},
				{"subtype": "grunt", "slot": 4, "delay": 0.0},
				{"kind": "boost_gate", "slot": 2, "delay": 0.34},
				{"kind": "time_shard", "slot": 3, "delay": 0.34},
				{"subtype": "grunt", "slot": 1, "delay": 0.72},
				{"subtype": "grunt", "slot": 4, "delay": 0.72},
			]
		},
		{
			"name": "上压墙",
			"min_time": 6.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 1, "delay": 0.0},
				{"subtype": "grunt", "slot": 2, "delay": 0.0},
				{"kind": "time_shard", "slot": 5, "delay": 0.36},
				{"subtype": "grunt", "slot": 3, "delay": 0.9},
				{"subtype": "grunt", "slot": 4, "delay": 0.9},
			]
		},
		{
			"name": "锚定柱",
			"min_time": 12.0,
			"ships": [
				{"subtype": "anchor", "slot": 2, "delay": 0.0},
				{"subtype": "anchor", "slot": 3, "delay": 0.0},
				{"kind": "time_shard", "slot": 1, "delay": 0.52},
				{"kind": "time_shard", "slot": 4, "delay": 0.52},
				{"subtype": "grunt", "slot": 0, "delay": 1.04},
				{"subtype": "grunt", "slot": 5, "delay": 1.04},
			]
		},
		{
			"name": "连锁路",
			"min_time": 18.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 5, "delay": 0.0},
				{"subtype": "unstable", "slot": 2, "delay": 0.72},
				{"subtype": "unstable", "slot": 3, "delay": 0.72},
				{"kind": "time_shard", "slot": 2, "delay": 1.18},
				{"kind": "time_shard", "slot": 3, "delay": 1.18},
			]
		},
		{
			"name": "冲刺排",
			"min_time": 28.0,
			"ships": [
				{"subtype": "rusher", "slot": 1, "delay": 0.0},
				{"subtype": "rusher", "slot": 4, "delay": 0.0},
				{"kind": "time_shard", "slot": 0, "delay": 0.3},
				{"kind": "time_shard", "slot": 5, "delay": 0.3},
				{"subtype": "rusher", "slot": 2, "delay": 0.5},
				{"subtype": "rusher", "slot": 3, "delay": 0.5},
			]
		},
		{
			"name": "外侧夹",
			"min_time": 45.0,
			"ships": [
				{"subtype": "blocker", "slot": 0, "delay": 0.0},
				{"subtype": "blocker", "slot": 5, "delay": 0.0},
				{"subtype": "anchor", "slot": 1, "delay": 0.95},
				{"subtype": "anchor", "slot": 4, "delay": 0.95},
				{"kind": "time_shard", "slot": 2, "delay": 1.25},
				{"kind": "time_shard", "slot": 3, "delay": 1.25},
			]
		},
		{
			"name": "弹射冲刺",
			"min_time": 8.0,
			"ships": [
				{"kind": "boost_gate", "slot": 2, "delay": 0.0},
				{"subtype": "grunt", "slot": 1, "delay": 0.30},
				{"subtype": "grunt", "slot": 3, "delay": 0.30},
				{"kind": "time_shard", "slot": 2, "delay": 0.60},
				{"kind": "time_shard", "slot": 2, "delay": 0.90},
			]
		},
	]


func _update_entities(delta: float, scroll_speed: float, normal_scroll_speed: float, score_multiplier: float) -> void:
	var player_rect := _player_rect()
	var is_slow_mode := active_mode == SpeedMode.SLOW
	var effective_player_rect := player_rect
	if is_slow_mode:
		effective_player_rect.size = Vector2(24.0, 18.0)
		effective_player_rect.position = player_position - effective_player_rect.size * 0.5

	var active_graze_distance := slow_graze_distance if is_slow_mode else normal_graze_distance

	for entity in entities:
		var position := _entity_position(entity)
		var speed_factor := float(entity["speed_factor"])
		var kind := StringName(entity["kind"])
		var movement_speed := scroll_speed

		if kind == HAZARD:
			var subtype: String = String(entity.get("subtype", "grunt"))
			if bool(entity.get("time_locked", false)):
				movement_speed = normal_scroll_speed

			if subtype == "rusher":
				var rush_t: float = float(entity.get("rush_timer", -1.0))
				if rush_t > 0.0:
					rush_t -= delta
					entity["rush_timer"] = rush_t
					if rush_t <= 0.0:
						entity["rushing"] = true
						entity["speed_factor"] = 2.8
						speed_factor = 2.8

			if subtype == "blocker" and bool(entity.get("tracking", false)):
				if position.x > player_position.x - 30.0:
					position.y = move_toward(position.y, player_position.y, 85.0 * delta)

		position.x -= movement_speed * speed_factor * delta

		if kind == TIME_SHARD and not bool(entity["hit"]):
			var magnet_range := 0.0
			if is_slow_mode:
				magnet_range = time_shard_magnet_range
			var is_ultimate := bool(entity.get("ultimate_shard", false))
			if magnet_range > 0.0 or is_ultimate:
				var to_player := player_position - position
				var dist := to_player.length()
				if is_ultimate or dist < magnet_range or bool(entity.get("magnetized", false)):
					var speed := maxf(620.0, (time_shard_magnet_range - dist) * 8.5) if is_ultimate else maxf(450.0, (magnet_range - dist) * 7.0)
					position += to_player.normalized() * speed * delta

		entity["position"] = position
		var entity_rect := _entity_rect(entity)
		if kind == HAZARD:
			if not bool(entity["hit"]) and invulnerable_time <= 0.0 and entity_rect.intersects(effective_player_rect):
				entity["hit"] = true
				entity["passed"] = true
				_hit_hazard()
			elif not bool(entity["passed"]) and position.x + entity_rect.size.x * 0.5 < player_position.x:
				entity["passed"] = true
				_score_hazard_pass(entity, score_multiplier)

			if not bool(entity["hit"]) and not bool(entity.get("grazed", false)):
				var size := _entity_size(entity)
				var player_size := Vector2(24.0, 18.0) if is_slow_mode else _player_size()
				var dist_x := maxf(0.0, absf(player_position.x - position.x) - (player_size.x + size.x) * 0.5)
				var dist_y := maxf(0.0, absf(player_position.y - position.y) - (player_size.y + size.y) * 0.5)
				var box_distance := Vector2(dist_x, dist_y).length()
				if box_distance <= active_graze_distance and box_distance > 0.0:
					entity["grazed"] = true
					_trigger_graze(entity, position)
		elif entity_rect.intersects(player_rect):
			if kind == TIME_SHARD and active_mode != SpeedMode.SLOW and not bool(entity.get("ultimate_shard", false)):
				if not bool(entity.get("locked_hint", false)):
					entity["locked_hint"] = true
					_add_floaty_text("减速吸收", _entity_position(entity), Color(0.45, 0.78, 1.0))
				continue
			entity["hit"] = true
			entity["passed"] = true
			_collect_entity(entity, score_multiplier)

	entities = entities.filter(func(entity: Dictionary) -> bool:
		return _entity_position(entity).x > _play_rect().position.x - 180.0 and not bool(entity["hit"])
	)


func _score_hazard_pass(entity: Dictionary, score_multiplier: float) -> void:
	var position := _entity_position(entity)
	var size := _entity_size(entity)
	var vertical_gap := absf(position.y - player_position.y) - (size.y + _player_size().y) * 0.5
	if not bool(entity.get("hit", false)):
		time_left = minf(time_left + perfect_column_time_bonus, max_time_seconds)
	if vertical_gap < near_miss_gap:
		score += near_miss_score * score_multiplier
		if active_mode == SpeedMode.FAST:
			time_left = minf(time_left + near_miss_fast_time_bonus, max_time_seconds)
			_add_combo(1)


func _collect_entity(entity: Dictionary, score_multiplier: float) -> void:
	var kind := StringName(entity["kind"])
	if kind == TIME_SHARD:
		time_left = minf(time_left + time_shard_bonus_seconds, max_time_seconds)
		score += 260.0 * score_multiplier
		_add_combo(1)
		_add_floaty_text("+TIME", _entity_position(entity), Color(0.25, 0.95, 1.0))
		_play_sound(collect_sound)
		_pulse(0.08, 2.0)
	elif kind == BOOST_GATE:
		time_left = minf(time_left + 1.8, max_time_seconds)
		score += 500.0 * score_multiplier
		_add_combo(2)
		boost_catapult_time = 0.7
		boost_catapult_velocity = 950.0
		_add_floaty_text("BOOST!", _entity_position(entity), Color(1.0, 0.72, 0.18))
		_play_sound(collect_sound)
		_pulse(0.15, 6.0)


func _hit_hazard() -> void:
	if near_death_grace_timer > 0.0:
		return

	lives -= 1
	if lives <= 0:
		lives = 0
		near_death_grace_timer = 3.0
		_add_floaty_text("濒死挣扎!", player_position, Color(1.0, 0.2, 0.2))
		_play_sound(hit_sound)
		_pulse(0.5, 30.0)
		hit_flash_time = 0.3
	else:
		score = maxf(score - 120.0, 0.0)
		_break_combo()
		invulnerable_time = 0.9
		hit_flash_time = 0.25
		_play_sound(hit_sound)
		_pulse(0.48, 28.0)


func _trigger_graze(entity: Dictionary, at_position: Vector2) -> void:
	if near_death_grace_timer > 0.0:
		near_death_grace_timer = 0.0
		lives = 1
		_add_floaty_text("极限生还!", player_position, Color(0.2, 1.0, 0.4))
		invulnerable_time = 1.2
		rescue_flash_time = 0.45
		rescue_slowmo_timer = 0.6

	var is_slow := active_mode == SpeedMode.SLOW
	var base_gain := 0.0
	match active_mode:
		SpeedMode.SLOW:
			base_gain = 8.0
		SpeedMode.NORMAL:
			base_gain = 16.0
		SpeedMode.FAST:
			base_gain = 24.0
	var gain := base_gain * graze_gain_scale
	if gain > 0.0:
		energy = minf(max_energy, energy + gain)
	if is_slow:
		time_left = minf(time_left + slow_graze_time_bonus, max_time_seconds)
		_add_combo(1)
	score += (300.0 if is_slow else 190.0) * _get_total_score_multiplier()
	var text := "充能 +%d" % int(gain) if gain > 0.0 else "擦边得分"
	_add_floaty_text(text, at_position, Color(0.2, 1.0, 0.4) if is_slow else Color(1.0, 0.78, 0.25))

	var subtype: String = String(entity.get("subtype", "grunt"))
	if subtype == "unstable" and active_mode == SpeedMode.FAST:
		entity["hit"] = true
		_trigger_unstable_explosion(at_position)

	var spark_count := 10 if is_slow else 6
	for i in range(spark_count):
		var angle := rng.randf_range(0.0, TAU)
		var speed := rng.randf_range(120.0, 280.0) if is_slow else rng.randf_range(90.0, 200.0)
		_spawn_particle(at_position, Vector2(cos(angle), sin(angle)) * speed, Color(0.1, 1.0, 0.45, 0.9), 0.45)

	if collect_sound != null:
		collect_sound.pitch_scale = 1.8 if is_slow else 1.5
		_play_sound(collect_sound)


func _trigger_unstable_explosion(center: Vector2) -> void:
	var radius := unstable_explosion_radius * unstable_radius_scale
	score += unstable_explosion_score * unstable_score_scale * _get_total_score_multiplier()
	_add_combo(3)
	_add_floaty_text("CHAIN!", center, Color(1.0, 0.55, 0.95))
	_pulse(0.22, 14.0)
	shockwave_active = true
	shockwave_radius = 0.0
	shockwave_center = center

	for entity in entities:
		if StringName(entity["kind"]) == HAZARD and not bool(entity["hit"]):
			var pos := _entity_position(entity)
			if pos.distance_to(center) <= radius:
				entity["kind"] = TIME_SHARD
				entity["size"] = Vector2(34.0, 34.0)
				entity["hit"] = false
				entity["passed"] = false
				entity["speed_factor"] = 0.18
				entity["magnetized"] = true
				for i in range(5):
					var angle := rng.randf_range(0.0, TAU)
					_spawn_particle(pos, Vector2(cos(angle), sin(angle)) * rng.randf_range(80.0, 180.0), Color(1.0, 0.45, 0.9, 0.85), 0.36)


func _trigger_time_burst() -> void:
	if near_death_grace_timer > 0.0:
		near_death_grace_timer = 0.0
		lives = 1
		_add_floaty_text("时空复苏!", player_position, Color(0.2, 1.0, 0.4))
		invulnerable_time = 1.5
		rescue_flash_time = 0.45
		rescue_slowmo_timer = 0.6

	energy = 0.0
	if hit_sound != null:
		hit_sound.pitch_scale = 0.55
		_play_sound(hit_sound)
	_pulse(0.75, 22.0)
	shockwave_active = true
	shockwave_radius = 0.0
	shockwave_center = player_position
	_add_floaty_text("TIME BURST!", player_position, Color(0.25, 0.95, 1.0))

	var play := _play_rect()
	for entity in entities:
		var kind := StringName(entity["kind"])
		var pos := _entity_position(entity)
		if kind == HAZARD:
			if pos.x > play.position.x - 50.0:
				entity["kind"] = TIME_SHARD
				entity["size"] = Vector2(34.0, 34.0)
				entity["hit"] = false
				entity["passed"] = false
				entity["speed_factor"] = 0.15
				entity["magnetized"] = true
				entity["ultimate_shard"] = true
		elif kind == TIME_SHARD and not bool(entity["hit"]):
			if pos.x > play.position.x - 50.0:
				entity["magnetized"] = true
				entity["ultimate_shard"] = true


func _check_evolution() -> void:
	if evolution_pending:
		return
	if evolution_stage >= evolution_max_stages:
		return
	if available_equipment.is_empty():
		return
	if score < next_evolution_score:
		return

	evolution_pending = true
	evolution_choices = _roll_evolution_choices()
	_pulse(0.28, 9.0)


func _roll_evolution_choices() -> Array:
	var pool := available_equipment.duplicate()
	pool.shuffle()
	var count := mini(3, pool.size())
	var choices: Array = []
	for i in range(count):
		var item: Dictionary = pool[i]
		var display_item := item.duplicate()
		display_item["name"] = "%d %s" % [i + 1, String(item["name"])]
		choices.append(display_item)
	return choices


func _apply_equipment_choice(index: int) -> void:
	var chosen: Dictionary = evolution_choices[index]
	var choice_id := String(chosen["id"])
	match choice_id:
		"engine":
			fast_score_multiplier += 0.45
			death_wall_fast_retreat_bonus += 34.0
		"phase":
			graze_gain_scale += 0.28
			near_miss_gap += 4.0
			slow_player_speed_scale = minf(0.9, slow_player_speed_scale + 0.04)

		"capacitor":
			time_shard_bonus_seconds += 0.9
			max_energy += 20.0
		"brake":
			brake_forward_drift_speed = maxf(120.0, brake_forward_drift_speed - 45.0)
			slow_timer_rate = maxf(1.25, slow_timer_rate - 0.18)
		"chain":
			unstable_radius_scale += 0.24
			unstable_score_scale += 0.35
		"armor":
			fast_overdrive_grace += 0.45
			collision_penalty_seconds = maxf(5.0, collision_penalty_seconds - 1.5)
		"collector":
			time_shard_magnet_range += 90.0
			slow_player_speed_scale = minf(0.92, slow_player_speed_scale + 0.05)

	for i in range(available_equipment.size() - 1, -1, -1):
		if String(available_equipment[i]["id"]) == choice_id:
			available_equipment.remove_at(i)
			break

	evolution_stage += 1
	next_evolution_score += evolution_score_step
	evolution_pending = false
	selected_equipment.append(choice_id)
	_add_floaty_text(String(chosen["name"]), player_position, Color(1.0, 0.86, 0.55))


func _apply_evolution_choice(index: int) -> void:
	if index < 0 or index >= evolution_choices.size():
		return
	_apply_equipment_choice(index)


func _update_ui() -> void:
	var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
	var mode_text := "常速  油门 %.0f%%" % (time_throttle * 100.0)
	var mode_color := normal_mode_color
	if active_mode == SpeedMode.SLOW:
		mode_text = "急停 %.0f%%：吸收碎片 / 计时 x%.2f / 向前漂移" % [-time_throttle * 100.0, _get_timer_rate()]
		mode_color = slow_mode_color
	elif active_mode == SpeedMode.FAST:
		mode_text = "起跑 %.0f%%：得分 x%.2f / 引擎压力 %.0f%%" % [time_throttle * 100.0, _get_score_multiplier(), overdrive_pressure * 100.0]
		mode_color = fast_mode_color

	time_label.text = "时间  %05.2f" % maxf(time_left, 0.0)
	score_label.text = "得分  %07d" % int(score)
	best_label.text = "最高  %07d" % best_score
	combo_label.text = "连锁 x%.2f  [%02d]" % [_get_combo_multiplier(), combo_stacks]
	combo_label.add_theme_color_override("font_color", combo_active_color if combo_stacks > 0 else combo_inactive_color)

	# Update custom combo UI
	if combo_ui_container != null:
		var d := get_process_delta_time()
		var target_alpha := 1.0 if combo_stacks > 0 else 0.0
		combo_ui_container.modulate.a = lerpf(combo_ui_container.modulate.a, target_alpha, d * 8.0)
		
		if combo_ui_container.modulate.a > 0.01:
			combo_ui_container.show()
			combo_ui_bar.max_value = combo_window_seconds
			combo_ui_bar.value = combo_timer
			
			# Multiplier text above progress bar
			combo_ui_label.text = "分数倍率: x%.2f  [%d/%d]" % [_get_combo_multiplier(), combo_stacks, max_combo_stacks]
			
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

	mode_label.text = mode_text
	mode_label.add_theme_color_override("font_color", mode_color)
	hint_label.text = hint_text
	_update_hearts()

	if tutorial_active:
		overlay_label.text = tutorial_text
		overlay_label.add_theme_color_override("font_color", tutorial_color)
	elif evolution_pending:
		overlay_label.text = "选择进化\n\n%s：%s\n%s：%s\n%s：%s" % [
			String(evolution_choices[0]["name"]), String(evolution_choices[0]["desc"]),
			String(evolution_choices[1]["name"]), String(evolution_choices[1]["desc"]),
			String(evolution_choices[2]["name"]), String(evolution_choices[2]["desc"]),
		]
		overlay_label.add_theme_color_override("font_color", game_over_color)
	elif game_over:
		overlay_label.text = "时间耗尽\n得分 %d\n按 R 重开" % int(score)
		overlay_label.add_theme_color_override("font_color", game_over_color)
	elif paused:
		overlay_label.text = "已暂停\n按 Esc 继续"
		overlay_label.add_theme_color_override("font_color", pause_color)
	else:
		overlay_label.text = ""


func _update_hearts() -> void:
	for i in range(heart_labels.size()):
		var label := heart_labels[i]
		if i < lives:
			label.text = "♥"
			label.add_theme_color_override("font_color", heart_full_color)
		else:
			label.text = "♡"
			label.add_theme_color_override("font_color", heart_empty_color)
	return


func _draw_background() -> void:
	var size := get_viewport_rect().size
	if background_texture != null:
		draw_texture_rect(background_texture, Rect2(Vector2.ZERO, size), true, Color(0.7, 0.75, 0.95, 1.0))
	else:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.022, 0.028, 0.043))

	var play := _play_rect()
	draw_rect(Rect2(0.0, play.position.y - 34.0, size.x, play.size.y + 68.0), Color(0.04, 0.048, 0.065))

	var speed_offset := fmod(survival_time * _get_world_scale() * 120.0, 180.0)
	for i in range(10):
		var x := size.x - fmod(speed_offset + float(i) * 180.0, size.x + 260.0)
		draw_line(Vector2(x, play.position.y - 22.0), Vector2(x - 90.0, play.position.y - 22.0), Color(0.18, 0.28, 0.38, 0.3), 2.0)
		draw_line(Vector2(x + 40.0, play.end.y + 22.0), Vector2(x - 50.0, play.end.y + 22.0), Color(0.18, 0.28, 0.38, 0.3), 2.0)

	for i in range(7):
		var y := lerpf(play.position.y, play.end.y, float(i) / 6.0)
		draw_line(Vector2(play.position.x, y), Vector2(play.end.x, y), Color(0.16, 0.2, 0.26, 0.32), 1.0)


func _draw_time_overlay() -> void:
	var size := get_viewport_rect().size
	if time_throttle > 0.02:
		var a := 0.12 * time_throttle
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.42, 0.08, a))
		for i in range(12):
			var y := fmod(float(i) * 70.0 + survival_time * 360.0 * time_throttle, size.y + 120.0) - 60.0
			draw_line(Vector2(size.x, y), Vector2(0.0, y + 80.0), Color(1.0, 0.66, 0.2, 0.18 * time_throttle), 2.0)
	elif time_throttle < -0.02:
		var slow := -time_throttle
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.42, 1.0, 0.13 * slow))
		var play := _play_rect()
		for i in range(4):
			var inset := float(i) * 8.0
			draw_rect(play.grow(inset), Color(0.28, 0.75, 1.0, 0.08 * slow), false, 1.0)


func _draw_play_area() -> void:
	var play := _play_rect()
	draw_rect(play, Color(0.08, 0.095, 0.12, 0.82))
	draw_rect(Rect2(play.position, Vector2(play.size.x, 3.0)), Color(0.28, 0.38, 0.48, 0.75))
	draw_rect(Rect2(Vector2(play.position.x, play.end.y - 3.0), Vector2(play.size.x, 3.0)), Color(0.28, 0.38, 0.48, 0.75))


func _draw_formation_preview() -> void:
	if pending_ships.is_empty():
		return
	var play := _play_rect()
	var min_y := play.end.y
	var max_y := play.position.y
	for ship in pending_ships:
		var sy := _slot_y(int(ship["slot"]))
		min_y = minf(min_y, sy)
		max_y = maxf(max_y, sy)
	var x := play.end.x - 5.0
	var col := Color(1.0, 0.7, 0.25, 0.35)
	draw_line(Vector2(x, min_y - 18.0), Vector2(x, max_y + 18.0), col, 3.0)
	draw_line(Vector2(x - 5.0, min_y - 18.0), Vector2(x + 2.0, min_y - 18.0), col, 2.0)
	draw_line(Vector2(x - 5.0, max_y + 18.0), Vector2(x + 2.0, max_y + 18.0), col, 2.0)


func _draw_entities() -> void:
	var ordered := entities.duplicate()
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _entity_position(a).x < _entity_position(b).x
	)
	for entity in ordered:
		var kind := StringName(entity["kind"])
		if kind == HAZARD:
			_draw_enemy_ship(entity)
		elif kind == TIME_SHARD:
			_draw_time_shard(entity)
		elif kind == BOOST_GATE:
			_draw_boost_gate(entity)



func _draw_enemy_ship(entity: Dictionary) -> void:
	var subtype: String = String(entity.get("subtype", "grunt"))
	match subtype:
		"blocker":
			_draw_blocker(entity)
		"rusher":
			_draw_rusher(entity)
		"anchor":
			_draw_anchor(entity)
		"unstable":
			_draw_unstable(entity)
		_:
			_draw_grunt(entity)


func _draw_grunt(entity: Dictionary) -> void:
	var rect := _entity_rect(entity)
	var c := Color(0.92, 0.22, 0.18)
	if hazard_texture != null:
		_draw_texture_centered(hazard_texture, rect.get_center(), rect.size * hazard_texture_scale, -PI / 2.0, c)
	else:
		draw_rect(rect, c)
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.16, rect.size.y * 0.18), Vector2(rect.size.x * 0.48, rect.size.y * 0.16)), Color(1.0, 0.58, 0.42))
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.14, rect.size.y * 0.72), Vector2(rect.size.x * 0.72, rect.size.y * 0.12)), Color(0.16, 0.035, 0.035))
	_draw_enemy_danger_frame(rect, Color(1.0, 0.12, 0.08))


func _draw_blocker(entity: Dictionary) -> void:
	var rect := _entity_rect(entity)
	draw_rect(rect, Color(0.62, 0.08, 0.1))
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.12, rect.size.y * 0.18), Vector2(rect.size.x * 0.76, rect.size.y * 0.64)), Color(0.16, 0.28, 0.82))
	draw_circle(rect.get_center() + Vector2(-rect.size.x * 0.38, 0.0), 5.0, Color(1.0, 0.12, 0.08, 0.95))
	_draw_enemy_danger_frame(rect, Color(1.0, 0.12, 0.08))


func _draw_rusher(entity: Dictionary) -> void:
	var rect := _entity_rect(entity)
	var rush_t: float = float(entity.get("rush_timer", -1.0))
	var c := Color(1.0, 0.46, 0.08)
	if rush_t > 0.0:
		c = Color(1.0, 0.95, 0.18) if sin(Time.get_ticks_msec() / 40.0) > 0.0 else Color(1.0, 0.22, 0.04)
	draw_rect(rect, c)
	draw_line(Vector2(rect.position.x, rect.get_center().y), Vector2(rect.position.x - 14.0, rect.get_center().y - 7.0), Color(1.0, 0.95, 0.65, 0.8), 2.0)
	draw_line(Vector2(rect.position.x, rect.get_center().y), Vector2(rect.position.x - 14.0, rect.get_center().y + 7.0), Color(1.0, 0.95, 0.65, 0.8), 2.0)
	_draw_enemy_danger_frame(rect, Color(1.0, 0.12, 0.08))


func _draw_anchor(entity: Dictionary) -> void:
	var rect := _entity_rect(entity)
	var center := rect.get_center()
	draw_rect(rect, Color(0.55, 0.07, 0.12))
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.18, rect.size.y * 0.16), Vector2(rect.size.x * 0.64, rect.size.y * 0.68)), Color(0.48, 0.22, 0.95))
	draw_arc(center, maxf(rect.size.x, rect.size.y) * 0.52, 0.0, TAU, 32, Color(0.95, 0.78, 1.0, 0.55), 2.0)
	draw_line(center + Vector2(-14.0, 0.0), center + Vector2(14.0, 0.0), Color.WHITE, 2.0)
	draw_line(center + Vector2(0.0, -14.0), center + Vector2(0.0, 14.0), Color.WHITE, 2.0)
	_draw_enemy_danger_frame(rect, Color(1.0, 0.12, 0.08))


func _draw_unstable(entity: Dictionary) -> void:
	var rect := _entity_rect(entity)
	var center := rect.get_center()
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 80.0)
	draw_rect(rect, Color(0.62, 0.05, 0.11))
	draw_circle(center, rect.size.x * 0.62, Color(1.0, 0.25, 0.9, 0.18 + 0.14 * pulse))
	draw_circle(center, rect.size.x * 0.42, Color(1.0, 0.45, 0.95, 0.9))
	draw_circle(center, rect.size.x * 0.18, Color(1.0, 1.0, 1.0, 0.95))
	draw_arc(center, unstable_explosion_radius * 0.28, 0.0, TAU, 32, Color(1.0, 0.58, 0.95, 0.4), 1.5)
	_draw_enemy_danger_frame(rect, Color(1.0, 0.12, 0.08))


func _draw_enemy_danger_frame(rect: Rect2, accent: Color) -> void:
	draw_rect(rect.grow(4.0), Color(accent.r, accent.g, accent.b, 0.22), false, 2.0)
	var left := rect.position.x
	var center_y := rect.get_center().y
	draw_line(Vector2(left - 8.0, center_y), Vector2(left - 18.0, center_y - 8.0), accent, 2.0)
	draw_line(Vector2(left - 8.0, center_y), Vector2(left - 18.0, center_y + 8.0), accent, 2.0)
	draw_line(rect.position + Vector2(7.0, 7.0), rect.position + rect.size - Vector2(7.0, 7.0), Color(accent.r, accent.g, accent.b, 0.78), 2.0)
	draw_line(rect.position + Vector2(7.0, rect.size.y - 7.0), rect.position + Vector2(rect.size.x - 7.0, 7.0), Color(accent.r, accent.g, accent.b, 0.78), 2.0)


func _draw_time_shard(entity: Dictionary) -> void:
	var center := _entity_position(entity)
	var is_slow_mode := active_mode == SpeedMode.SLOW
	var alpha := 1.0 if is_slow_mode else 0.4
	if time_shard_texture != null:
		_draw_texture_centered(time_shard_texture, center, time_shard_visual_size, 0.0, Color(1.0, 1.0, 1.0, alpha))
		return
	var shard_color := Color(0.25, 0.95, 1.0, alpha)
	var center_color := Color(0.9, 1.0, 1.0, alpha)
	draw_polygon(PackedVector2Array([center + Vector2(0.0, -17.0), center + Vector2(17.0, 0.0), center + Vector2(0.0, 17.0), center + Vector2(-17.0, 0.0)]), PackedColorArray([shard_color, shard_color, shard_color, shard_color]))
	draw_circle(center, 6.0, center_color)


func _draw_boost_gate(entity: Dictionary) -> void:
	var center := _entity_position(entity)
	var half := _entity_size(entity) * 0.5
	var color := Color(1.0, 0.72, 0.18, 0.9)
	if boost_gate_texture != null:
		_draw_texture_centered(boost_gate_texture, center, boost_gate_visual_size, 0.0, color)
	draw_line(center + Vector2(-half.x, -half.y), center + Vector2(half.x, -half.y), color, 4.0)
	draw_line(center + Vector2(-half.x, -half.y), center + Vector2(-half.x, half.y), color, 4.0)
	draw_line(center + Vector2(half.x, -half.y), center + Vector2(half.x, half.y), color, 4.0)





func _draw_player() -> void:
	var color := Color(0.9, 0.96, 1.0)
	if active_mode == SpeedMode.FAST:
		color = Color(1.0, 0.72, 0.3)
	elif active_mode == SpeedMode.SLOW:
		color = Color(0.45, 0.78, 1.0)
	if invulnerable_time > 0.0 and int(invulnerable_time * 16.0) % 2 == 0:
		color.a = 0.35

	if time_throttle > 0.08:
		_draw_boost_flame()

	if player_texture != null:
		_draw_texture_centered(player_texture, player_position, player_visual_size, PI / 2.0, color)
	else:
		draw_polygon(PackedVector2Array([player_position + Vector2(34.0, 0.0), player_position + Vector2(-26.0, -24.0), player_position + Vector2(-14.0, 0.0), player_position + Vector2(-26.0, 24.0)]), PackedColorArray([color, color, color, color]))
		draw_circle(player_position + Vector2(-8.0, 0.0), 6.0, Color(0.08, 0.12, 0.16))

	if active_mode == SpeedMode.SLOW:
		var slow := -time_throttle
		draw_circle(player_position, 40.0, Color(0.18, 0.95, 0.42, 0.1 + 0.08 * slow))
		draw_arc(player_position, 40.0, 0.0, TAU, 48, Color(0.18, 0.95, 0.42, 0.36 + 0.18 * slow), 1.5)
		draw_circle(player_position, 6.0, Color(0.2, 0.8, 1.0, 0.95))
		draw_circle(player_position, 2.5, Color(1.0, 1.0, 1.0, 1.0))

	_draw_engine_pressure_bar()


func _draw_boost_flame() -> void:
	var charge := clampf(time_throttle / boost_burst_threshold, 0.0, 1.0)
	var burst := clampf((time_throttle - boost_burst_threshold) / maxf(0.01, 1.0 - boost_burst_threshold), 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 45.0)

	if burst <= 0.0:
		var glow := Color(1.0, 0.58, 0.12, 0.16 + 0.14 * charge)
		draw_circle(player_position + Vector2(-36.0, 0.0), 14.0 + 10.0 * charge + 3.0 * pulse, glow)
		for i in range(3):
			var length := 20.0 + charge * 34.0 + float(i) * 8.0
			var y := -10.0 + float(i) * 10.0
			draw_line(player_position + Vector2(-28.0, y), player_position + Vector2(-28.0 - length, y * 0.6), Color(1.0, 0.48, 0.08, 0.16 + 0.22 * charge), 3.0 + 2.0 * charge)
	else:
		for i in range(7):
			var alpha := (0.34 - float(i) * 0.035) * (0.55 + burst * 0.75)
			var length := 58.0 + burst * 82.0 + float(i) * 18.0
			var spread := 8.0 + float(i % 3) * 8.0
			var y_top := -spread
			var y_bottom := spread
			var flame_color := Color(1.0, lerpf(0.42, 0.8, burst), 0.08, alpha)
			draw_line(player_position + Vector2(-30.0 - i * 5.0, y_top), player_position + Vector2(-30.0 - length, y_top * 0.2), flame_color, 5.0 + burst * 4.0)
			draw_line(player_position + Vector2(-30.0 - i * 5.0, y_bottom), player_position + Vector2(-30.0 - length, y_bottom * 0.2), flame_color, 5.0 + burst * 4.0)
		draw_circle(player_position + Vector2(-46.0, 0.0), 20.0 + 9.0 * pulse, Color(1.0, 0.74, 0.22, 0.28 + 0.24 * burst))


func _draw_engine_pressure_bar() -> void:
	var width := 76.0
	var height := 7.0
	var pos := player_position + Vector2(-width * 0.5, -player_visual_size.y * 0.65)
	var bg := Rect2(pos, Vector2(width, height))
	var pressure := clampf(fast_overdrive_time / maxf(0.01, fast_overdrive_grace + 2.0), 0.0, 1.0)
	var throttle_fill := clampf(time_throttle, 0.0, 1.0)
	var fill_color := Color(1.0, 0.68, 0.18)
	if pressure > 0.58:
		fill_color = Color(1.0, 0.18, 0.12)
	elif throttle_fill < boost_burst_threshold:
		fill_color = Color(1.0, 0.86, 0.32)
	draw_rect(bg, Color(0.04, 0.04, 0.05, 0.86))
	draw_rect(Rect2(pos, Vector2(width * throttle_fill, height)), fill_color)
	draw_rect(Rect2(pos, Vector2(width * pressure, height)), Color(1.0, 0.08, 0.04, 0.34))
	draw_rect(bg, Color(1.0, 0.95, 0.72, 0.75), false, 1.0)
	var marker_x := pos.x + width * boost_burst_threshold
	draw_line(Vector2(marker_x, pos.y - 2.0), Vector2(marker_x, pos.y + height + 2.0), Color(1.0, 1.0, 1.0, 0.45), 1.0)


func _draw_death_wall() -> void:
	var play := _play_rect()
	if death_wall_x <= play.position.x - death_wall_start_offset + 2.0:
		return
	var pulse := sin(Time.get_ticks_msec() / 150.0)
	draw_rect(Rect2(play.position.x, play.position.y, death_wall_x - play.position.x, play.size.y), Color(1.0, 0.15, 0.15, 0.14 + 0.04 * pulse))
	draw_line(Vector2(death_wall_x, play.position.y), Vector2(death_wall_x, play.end.y), Color(1.0, 0.2, 0.2, 0.8), 5.0)
	draw_line(Vector2(death_wall_x - 3.0, play.position.y), Vector2(death_wall_x - 3.0, play.end.y), Color(1.0, 0.4, 0.4, 0.35), 2.0)
	if death_wall_contact_time > 0.0:
		var pressure := clampf(death_wall_contact_time / death_wall_contact_grace, 0.0, 1.0)
		var warning_y := player_position.y - 42.0
		draw_rect(Rect2(player_position.x - 34.0, warning_y, 68.0 * pressure, 5.0), Color(1.0, 0.18, 0.12, 0.9))
		draw_rect(Rect2(player_position.x - 34.0, warning_y, 68.0, 5.0), Color(1.0, 0.55, 0.42, 0.45), false, 1.0)
	if player_position.x - death_wall_x < 180.0:
		draw_string(default_font, Vector2(death_wall_x + 12.0, play.get_center().y), "时间崩塌", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.25, 0.25, 0.9))


func _draw_particles() -> void:
	for p in particles:
		var alpha := clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
		var base_color: Color = p["color"]
		var c := Color(base_color.r, base_color.g, base_color.b, base_color.a * alpha)
		draw_circle(Vector2(p["pos"]), 3.0, c)


func _draw_shockwave() -> void:
	if not shockwave_active:
		return
	var pulse_color := Color(0.25, 0.95, 1.0, 0.8 * (1.0 - shockwave_radius / 1200.0))
	draw_arc(shockwave_center, shockwave_radius, 0.0, TAU, 64, pulse_color, 4.0)
	draw_arc(shockwave_center, maxf(0.0, shockwave_radius - 20.0), 0.0, TAU, 64, Color(pulse_color.r, pulse_color.g, pulse_color.b, pulse_color.a * 0.4), 2.0)


func _draw_floaty_texts() -> void:
	for ft in floaty_texts:
		var alpha := clampf(float(ft["life"]) / float(ft["max_life"]), 0.0, 1.0)
		var base_color: Color = ft["color"]
		var c := Color(base_color.r, base_color.g, base_color.b, base_color.a * alpha)
		draw_string(default_font, Vector2(ft["pos"]), String(ft["text"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 14, c)


func _draw_energy_bar() -> void:
	var play := _play_rect()
	var bar_rect := Rect2(play.position.x, play.end.y + 10.0, play.size.x, 8.0)
	draw_rect(bar_rect, Color(0.08, 0.1, 0.13, 0.9))
	draw_rect(bar_rect, Color(0.24, 0.28, 0.34, 0.4), false, 1.0)
	var fill_width := play.size.x * (energy / max_energy)
	var fill_color := Color(0.2, 1.0, 0.4) if energy < max_energy else Color(1.0, 0.8, 0.2)
	if energy >= max_energy:
		fill_color = Color(1.0, 1.0, 1.0) if int(Time.get_ticks_msec() / 150.0) % 2 == 0 else Color(0.25, 0.95, 1.0)
	draw_rect(Rect2(bar_rect.position, Vector2(fill_width, bar_rect.size.y)), fill_color)
	var label_text := "能量：%d%%  [ 擦边充能，满后按 E 释放时间爆发 ]" % int(energy)
	if energy >= max_energy:
		label_text = "能量：100%  [ 按 E 释放时间爆发 ]"
	draw_string(default_font, bar_rect.position + Vector2(10.0, -4.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, fill_color)


func _draw_texture_centered(texture: Texture2D, center: Vector2, size: Vector2, rotation: float, modulate: Color) -> void:
	draw_set_transform(center, rotation, Vector2.ONE)
	draw_texture_rect(texture, Rect2(-size * 0.5, size), false, modulate)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _play_rect() -> Rect2:
	var size := get_viewport_rect().size
	return Rect2(
		play_area_margin_left,
		play_area_top,
		size.x - play_area_margin_left - play_area_margin_right,
		size.y - play_area_top - play_area_bottom_margin
	)


func _slot_y(slot: int) -> float:
	var play := _play_rect()
	var t := (float(slot) + 0.5) / float(VERTICAL_SLOTS)
	return lerpf(play.position.y, play.end.y, t)


func _player_size() -> Vector2:
	var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
	return player_collision_size * (1.0 + fast_overdrive_hitbox_scale * overdrive_pressure)


func _player_rect() -> Rect2:
	return Rect2(player_position - _player_size() * 0.5, _player_size())


func _entity_rect(entity: Dictionary) -> Rect2:
	var position := _entity_position(entity)
	var size := _entity_size(entity)
	return Rect2(position - size * 0.5, size)


func _entity_position(entity: Dictionary) -> Vector2:
	var value: Vector2 = entity["position"]
	return value


func _entity_size(entity: Dictionary) -> Vector2:
	var value: Vector2 = entity["size"]
	return value


func _add_floaty_text(p_text: String, p_pos: Vector2, p_color: Color) -> void:
	floaty_texts.append({
		"text": p_text,
		"pos": p_pos,
		"color": p_color,
		"life": 0.8,
		"max_life": 0.8,
	})


func _spawn_particle(p_pos: Vector2, p_vel: Vector2, p_color: Color, p_life: float) -> void:
	particles.append({
		"pos": p_pos,
		"vel": p_vel,
		"color": p_color,
		"life": p_life,
		"max_life": p_life,
	})


func _pulse(duration: float, strength: float) -> void:
	shake_time = maxf(shake_time, duration)
	shake_strength = maxf(shake_strength, strength)


func _update_screen_shake(delta: float) -> void:
	var base_shake := 0.0
	if shake_time > 0.0:
		shake_time -= delta
		base_shake = shake_strength * clampf(shake_time / 0.16, 0.0, 1.0)

	var overdrive_shake := 0.0
	if fast_overdrive_time > fast_overdrive_grace:
		var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
		overdrive_shake = overdrive_pressure * 6.8

	var total_shake := base_shake + overdrive_shake
	if total_shake > 0.0:
		position = Vector2(rng.randf_range(-total_shake, total_shake), rng.randf_range(-total_shake, total_shake))
	else:
		position = Vector2.ZERO


func _play_sound(player: AudioStreamPlayer) -> void:
	if player == null or player.stream == null:
		return
	player.stop()
	player.play()


func _load_best_score() -> void:
	var config := ConfigFile.new()
	var result := config.load(SAVE_PATH)
	if result == OK:
		best_score = int(config.get_value("score", "best", 0))


func _save_best_score() -> void:
	var config := ConfigFile.new()
	config.set_value("score", "best", best_score)
	config.save(SAVE_PATH)
