class_name Boss
extends Node2D

## Boss entity for evolution gate encounters.
## Takes damage from player graze (proximity) and Time Burst.
## Fixed at right side of play area; fires bullet patterns, lasers, and summons minions.

signal defeated()
signal damaged(current_hp: float, max_hp: float)
signal shield_changed(active: bool)

@export_group("Visuals")
@export var texture: Texture2D
@export var boss_material: Material

@export_group("Health")
@export var max_hp: float = 8.0
@export var base_hp_per_stage: float = 2.0

@export_group("Graze Zone")
@export var graze_width: float = 180.0
@export var graze_height: float = 640.0
@export var graze_dps_base: float = 120.0

@export_group("Position")
@export var entry_x: float = 1850.0
@export var rest_x: float = 1420.0
@export var entry_speed: float = 600.0

@export_group("Shield")
@export var shield_scene: PackedScene = preload("res://scenes/entities/boss_shield.tscn")
@export var shield_regen_delay: float = 10.0

var current_hp: float
var stage: int = 0
var arrived: bool = false
var alive: bool = true
var flash_timer: float = 0.0

## Shield state
var shield_active: bool = true
var shield_timer: float = 0.0
var shield_instance: Node2D = null

var movement_time: float = 0.0
@export var move_amplitude_y: float = 160.0
@export var move_speed_y: float = 1.2

## Attack state
var phase_index: int = 0
var phase_timer: float = 0.0
var attack_cooldown: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_init_for_stage(stage)
	_spawn_shield()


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

	# Smooth vertical movement (sine wave)
	movement_time += delta
	position.y = 360.0 + sin(movement_time * move_speed_y) * move_amplitude_y

	_update_phase(delta, player_pos)
	_process_shield(delta)


func _update_phase(_delta: float, _player_pos: Vector2) -> void:
	# Override in derived classes for boss-specific attack patterns
	pass


## Shield management

func _spawn_shield() -> void:
	if not is_instance_valid(shield_scene):
		return
	if is_instance_valid(shield_instance):
		shield_instance.queue_free()
	var inst := shield_scene.instantiate() as Node2D
	if inst == null:
		return
	add_child(inst)
	shield_instance = inst
	shield_active = true
	shield_changed.emit(true)


func _remove_shield() -> void:
	if is_instance_valid(shield_instance):
		shield_instance.queue_free()
		shield_instance = null
	shield_active = false
	shield_timer = shield_regen_delay
	shield_changed.emit(false)


func _process_shield(delta: float) -> void:
	if shield_active:
		return
	shield_timer -= delta
	if shield_timer <= 0.0:
		_spawn_shield()


## Graze damage — called each frame the player is within graze range
func apply_graze_damage(_speed_mode: TimeController.SpeedMode, _fever_active: bool, _delta: float) -> float:
	# Proximity graze damage is disabled in favor of bullet graze damage
	return 0.0


## Graze damage from bullet graze - deducts fractional hearts
func apply_graze_damage_heart(hearts_damage: float) -> void:
	if not alive or not arrived:
		return
	if shield_active:
		return
	current_hp = maxf(current_hp - hearts_damage, 0.0)
	damaged.emit(current_hp, get_max_hp())
	
	flash_timer = 0.1
	queue_redraw()
	
	if current_hp <= 0.0:
		alive = false
		defeated.emit()


## Time Burst damage - deducts hearts
func apply_burst_damage(hearts_damage: float) -> void:
	if not alive or not arrived:
		return
	current_hp = maxf(current_hp - hearts_damage, 0.0)
	damaged.emit(current_hp, get_max_hp())
	
	flash_timer = 0.1
	queue_redraw()

	if shield_active:
		_remove_shield()
	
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
	var sprite := get_node_or_null("VisualRoot/Sprite2D") as Sprite2D
	if sprite != null and sprite.texture != null:
		return

	var half_w := graze_width * 0.4
	var half_h := graze_height * 0.15

	if texture != null:
		draw_texture_rect(texture, Rect2(Vector2(-half_w, -half_h), Vector2(half_w * 2.0, half_h * 2.0)), false)
		if flash_timer > 0.0:
			draw_rect(Rect2(Vector2(-half_w, -half_h), Vector2(half_w * 2.0, half_h * 2.0)), Color(1.0, 1.0, 1.0, 0.4))
		return

	var body_rect := Rect2(Vector2(-half_w, -half_h), Vector2(half_w * 2.0, half_h * 2.0))
	var body_color := Color(1.0, 1.0, 1.0, 1.0) if flash_timer > 0.0 else Color(0.85, 0.1, 0.1, 0.9)

	draw_rect(body_rect, body_color)
	draw_rect(body_rect.grow(4.0), Color(1.0, 0.3, 0.15, 0.5), false, 3.0)

	draw_circle(Vector2.ZERO, 18.0, Color(1.0, 0.95, 0.2, 0.95))
	draw_circle(Vector2.ZERO, 10.0, Color.WHITE)
