@tool
extends Node2D
class_name Hazard

@export var subtype := "grunt"
@export var size := Vector2(70.0, 40.0)
@export var speed_factor := 1.0
@export var texture: Texture2D
@export var hit_flash_shader: Shader
@export var danger_color := Color(1.0, 0.12, 0.08)

var base_y := 0.0
var passed := false
var hit := false
var grazed := false
var rush_timer := -1.0
var rushing := false
var time_locked := false

# Variables for new subtypes
var sin_time := 0.0
var phase_offset := 0.0
var missile_track_timer := -1.0
var missile_lock_timer := -1.0
var missile_target_y := 0.0

var _track_vertical_speed := 0.0
var _track_activation_threshold := 0.0
var _sine_frequency := 0.0
var _sine_amplitude := 0.0
var _missile_rush_speed := 0.0
var _mirror_track_speed := 0.0
var _mirror_center_y := 360.0
var _back_tracker_lifetime := 0.0
var _laser_sweep_direction := 0.0
var _is_meteor := false
var _laser_sweep_enabled := false

var hit_flash_material: ShaderMaterial
var hit_flash_timer := 0.0
@onready var _sprite: Sprite2D = null

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	base_y = position.y
	phase_offset = position.x * 0.015
	if _laser_sweep_enabled:
		_laser_sweep_direction = 1.0 if position.y < _mirror_center_y else -1.0
	
	var shader = hit_flash_shader if hit_flash_shader != null else load("res://scenes/ui/hit_flash.gdshader")
	if shader != null:
		hit_flash_material = ShaderMaterial.new()
		hit_flash_material.shader = shader
		hit_flash_material.set_shader_parameter("flash_color", Color(1.0, 1.0, 1.0, 1.0))
		hit_flash_material.set_shader_parameter("flash_modifier", 0.0)
		self.material = hit_flash_material

	# Load enemy data from .tres — authoritative source for all behavior parameters
	if not Engine.is_editor_hint():
		var data_path := "res://data/enemies/%s.tres" % subtype
		if ResourceLoader.exists(data_path):
			var ed := load(data_path) as EnemyData
			if ed != null:
				size = ed.base_size
				speed_factor = ed.base_speed_factor
				time_locked = ed.time_locked
				if ed.rush_delay > 0.0:
					rush_timer = ed.rush_delay
				if ed.track_vertical_speed > 0.0:
					_track_vertical_speed = ed.track_vertical_speed
				if ed.track_activation_threshold > 0.0:
					_track_activation_threshold = ed.track_activation_threshold
				if ed.sine_frequency > 0.0:
					_sine_frequency = ed.sine_frequency
				if ed.sine_amplitude > 0.0:
					_sine_amplitude = ed.sine_amplitude
				if ed.missile_track_duration > 0.0:
					missile_track_timer = ed.missile_track_duration
				if ed.missile_lock_duration > 0.0:
					missile_lock_timer = ed.missile_lock_duration
				if ed.missile_rush_speed > 0.0:
					_missile_rush_speed = ed.missile_rush_speed
				if ed.mirror_track_speed > 0.0:
					_mirror_track_speed = ed.mirror_track_speed
				if ed.is_meteor:
					_is_meteor = true
				if ed.laser_sweep_enabled:
					_laser_sweep_enabled = true
				if ed.back_tracker_lifetime > 0.0:
					_back_tracker_lifetime = ed.back_tracker_lifetime

	if missile_track_timer >= 0.0:
		speed_factor = 0.0

	# Scene Sprite2D is the artist-owned visual. The exported texture is only
	# a fallback for old scenes/data resources that have not filled the sprite.
	if has_node("VisualRoot/Sprite2D"):
		_sprite = $"VisualRoot/Sprite2D" as Sprite2D
		if _sprite.texture == null and texture != null:
			_sprite.texture = texture
		_sprite.rotation = PI / 2.0

	# Programmatically setup HitboxComponent if not present
	var hb = get_node_or_null("HitboxComponent") as HitboxComponent
	if hb == null:
		hb = HitboxComponent.new()
		hb.name = "HitboxComponent"
		add_child(hb)
	
	var shape_node = hb.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		shape_node = CollisionShape2D.new()
		shape_node.name = "CollisionShape2D"
		hb.add_child(shape_node)
		
	if shape_node.shape == null:
		var rect := RectangleShape2D.new()
		rect.size = size
		shape_node.shape = rect

	if shape_node.shape is RectangleShape2D:
		(shape_node.shape as RectangleShape2D).size = size
	elif shape_node.shape is CircleShape2D:
		(shape_node.shape as CircleShape2D).radius = maxf(size.x, size.y) * 0.5

func flash(duration: float = 0.2) -> void:
	hit_flash_timer = duration

func get_rect() -> Rect2:
	return Rect2(position - size * 0.5, size)

func update_entity(delta: float, scroll_speed: float, normal_scroll_speed: float, player_pos: Vector2, play_rect: Rect2) -> void:
	if Engine.is_editor_hint():
		return

	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		if hit_flash_material != null:
			var flash_intensity := clampf(hit_flash_timer / 0.2, 0.0, 1.0)
			hit_flash_material.set_shader_parameter("flash_modifier", flash_intensity)
	else:
		if hit_flash_material != null:
			hit_flash_material.set_shader_parameter("flash_modifier", 0.0)

	var movement_speed = normal_scroll_speed if time_locked else scroll_speed
	var tracking_scale = scroll_speed / normal_scroll_speed if normal_scroll_speed > 0.0 else 1.0

	if _mirror_track_speed > 0.0 or _laser_sweep_enabled:
		_mirror_center_y = play_rect.get_center().y

	if rush_timer >= 0.0:
		if rush_timer > 0.0:
			rush_timer -= delta * tracking_scale
			if rush_timer <= 0.0:
				rushing = true
				speed_factor = 2.8

	if _track_vertical_speed > 0.0 and missile_track_timer < 0.0:
		if position.x > player_pos.x - _track_activation_threshold:
			position.y = move_toward(position.y, player_pos.y, _track_vertical_speed * tracking_scale * delta)

	if _sine_frequency > 0.0:
		sin_time += delta * tracking_scale
		position.y = base_y + sin(sin_time * _sine_frequency + phase_offset) * _sine_amplitude

	if missile_track_timer >= 0.0 or _missile_rush_speed > 0.0:
		if missile_track_timer > 0.0:
			missile_track_timer -= delta * tracking_scale
			position.y = move_toward(position.y, player_pos.y, _track_vertical_speed * tracking_scale * delta)
			if missile_track_timer <= 0.0:
				missile_target_y = position.y
		elif missile_lock_timer > 0.0:
			missile_lock_timer -= delta * tracking_scale
			position.y = missile_target_y
			if missile_lock_timer <= 0.0:
				speed_factor = _missile_rush_speed
		else:
			position.y = missile_target_y

	if _mirror_track_speed > 0.0:
		var mirror_target_y := 2.0 * _mirror_center_y - player_pos.y
		position.y = move_toward(position.y, mirror_target_y, _mirror_track_speed * tracking_scale * delta)

	if _is_meteor:
		position.x -= movement_speed * speed_factor * delta
		position.y += movement_speed * speed_factor * delta
		return

	if _back_tracker_lifetime > 0.0:
		_back_tracker_lifetime -= delta * tracking_scale
		if _back_tracker_lifetime <= 0.0:
			queue_free()
			return
		position.x += movement_speed * speed_factor * delta
		position.y = move_toward(position.y, player_pos.y, _track_vertical_speed * tracking_scale * delta)
		modulate.a = 0.45 + 0.55 * absf(sin(_back_tracker_lifetime * 12.0))
		return

	if _laser_sweep_enabled:
		if is_zero_approx(_laser_sweep_direction):
			_laser_sweep_direction = 1.0 if position.y < _mirror_center_y else -1.0
		position.y += movement_speed * speed_factor * _laser_sweep_direction * delta
		if position.y < -120.0 or position.y > 1200.0:
			queue_free()
		return

	position.x -= movement_speed * speed_factor * delta
	if missile_track_timer >= 0.0 or _missile_rush_speed > 0.0:
		queue_redraw()

func _draw() -> void:
	if Engine.is_editor_hint():
		return
	if missile_track_timer >= 0.0 or _missile_rush_speed > 0.0:
		if missile_track_timer > 0.0:
			var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 40.0)
			draw_line(Vector2.ZERO, Vector2(96.0 - global_position.x, 0.0), Color(1.0, 0.12, 0.25, 0.25 + 0.45 * pulse), 2.0)
		elif missile_lock_timer > 0.0:
			draw_line(Vector2.ZERO, Vector2(96.0 - global_position.x, 0.0), Color(1.0, 0.05, 0.05, 0.9), 4.5)
			draw_line(Vector2.ZERO, Vector2(96.0 - global_position.x, 0.0), Color(1.0, 0.85, 0.85, 0.95), 1.5)
