class_name Boss
extends Node2D

## Boss entity for evolution gate encounters.
## Takes damage from player graze (proximity) and Time Burst.
## Fixed at right side of play area; fires bullet patterns, lasers, and summons minions.

signal defeated()
signal damaged(current_hp: float, max_hp: float)

@export_group("Health")
@export var max_hp: float = 1000.0
@export var base_hp_per_stage: float = 350.0

@export_group("Graze Zone")
@export var graze_width: float = 180.0
@export var graze_height: float = 640.0
@export var graze_dps_base: float = 120.0

@export_group("Position")
@export var entry_x: float = 1000.0
@export var rest_x: float = 780.0
@export var entry_speed: float = 600.0

var current_hp: float
var stage: int = 0
var arrived: bool = false
var alive: bool = true
var flash_timer: float = 0.0

## Attack state
var phase_index: int = 0
var phase_timer: float = 0.0
var attack_cooldown: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_init_for_stage(stage)


func _init_for_stage(p_stage: int) -> void:
	stage = p_stage
	current_hp = max_hp + base_hp_per_stage * float(stage)
	alive = true
	arrived = false
	phase_index = 0
	phase_timer = 0.0
	attack_cooldown = 0.0
	# Start off-screen right, fly in
	position.x = entry_x


func update_boss(delta: float, player_pos: Vector2) -> void:
	if not alive:
		return

	if flash_timer > 0.0:
		flash_timer -= delta
		queue_redraw()

	# Entry animation
	if not arrived:
		position.x = move_toward(position.x, rest_x, entry_speed * delta)
		if is_equal_approx(position.x, rest_x):
			arrived = true
		return

	_update_phase(delta, player_pos)


func _update_phase(_delta: float, _player_pos: Vector2) -> void:
	# Override in derived classes for boss-specific attack patterns
	pass


## Graze damage — called each frame the player is within graze range
func apply_graze_damage(speed_mode: int, fever_active: bool, delta: float) -> float:
	if not alive or not arrived:
		return 0.0

	var multiplier: float
	match speed_mode:
		0: multiplier = 1.0   # SLOW
		1: multiplier = 2.0   # NORMAL
		2: multiplier = 3.0   # FAST

	if fever_active:
		# Fever = auto-damage without needing graze proximity
		# Called unconditionally during fever
		multiplier *= 1.5

	var damage := graze_dps_base * multiplier * delta
	current_hp = maxf(current_hp - damage, 0.0)
	damaged.emit(current_hp, get_max_hp())

	flash_timer = 0.1
	queue_redraw()

	if current_hp <= 0.0:
		alive = false
		defeated.emit()

	return damage


## Time Burst damage
func apply_burst_damage(damage_amount: float) -> void:
	if not alive or not arrived:
		return
	current_hp = maxf(current_hp - damage_amount, 0.0)
	damaged.emit(current_hp, get_max_hp())
	
	flash_timer = 0.1
	queue_redraw()
	
	if current_hp <= 0.0:
		alive = false
		defeated.emit()


func get_max_hp() -> float:
	return max_hp + base_hp_per_stage * float(stage)


## Check if a player position is within graze range of this boss
func is_in_graze_range(player_pos: Vector2) -> bool:
	var graze_rect := get_graze_rect()
	return graze_rect.has_point(player_pos)


func get_graze_rect() -> Rect2:
	return Rect2(
		position.x - graze_width * 0.5,
		position.y - graze_height * 0.5,
		graze_width,
		graze_height
	)


func _draw() -> void:
	if not arrived:
		# Draw approaching shadow/indicator
		_draw_entry_indicator()
		return
	_draw_boss_body()


func _draw_entry_indicator() -> void:
	var col := Color(1.0, 0.3, 0.1, 0.4)
	var pulse := 0.6 + 0.4 * sin(Time.get_ticks_msec() / 120.0)
	col.a *= pulse
	draw_rect(Rect2(Vector2(-60.0, -120.0), Vector2(120.0, 240.0)), col, false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(-80.0, -140.0), "WARNING", HORIZONTAL_ALIGNMENT_CENTER, -1, 16, col)


func _draw_boss_body() -> void:
	# =================================================================
	# ARTISTS: Modify this section to replace the placeholder rectangle
	# with a custom Sprite2D, AnimatedSprite, or customized drawings.
	# =================================================================
	var half_w := graze_width * 0.4
	var half_h := graze_height * 0.15
	var body_rect := Rect2(Vector2(-half_w, -half_h), Vector2(half_w * 2.0, half_h * 2.0))
	var body_color := Color(1.0, 1.0, 1.0, 1.0) if flash_timer > 0.0 else Color(0.85, 0.1, 0.1, 0.9)
	
	# Draw filled placeholder body
	draw_rect(body_rect, body_color)
	# Draw outline glow
	draw_rect(body_rect.grow(4.0), Color(1.0, 0.3, 0.15, 0.5), false, 3.0)

	# Draw glowing core center
	draw_circle(Vector2.ZERO, 18.0, Color(1.0, 0.95, 0.2, 0.95))
	draw_circle(Vector2.ZERO, 10.0, Color.WHITE)
	# =================================================================

	# Health bar (drawn locally directly above the boss)
	var bar_width := graze_width
	var bar_height := 8.0
	var bar_y := -half_h - 24.0
	draw_rect(Rect2(-bar_width * 0.5, bar_y, bar_width, bar_height), Color(0.15, 0.05, 0.05, 0.8))

	# Health bar fill
	var hp_ratio := clampf(current_hp / get_max_hp(), 0.0, 1.0)
	draw_rect(Rect2(-bar_width * 0.5, bar_y, bar_width * hp_ratio, bar_height), Color(1.0, 0.2, 0.1, 0.9))