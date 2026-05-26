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
var _sine_frequency := 3.5
var _sine_amplitude := 65.0
var _missile_rush_speed := 4.2
var _mirror_track_speed := 120.0
var _mirror_center_y := 360.0

var hit_flash_material: ShaderMaterial
var hit_flash_timer := 0.0
@onready var _sprite: Sprite2D = null

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	base_y = position.y
	phase_offset = position.x * 0.015
	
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

	# Scene Sprite2D is the artist-owned visual. The exported texture is only
	# a fallback for old scenes/data resources that have not filled the sprite.
	if has_node("VisualRoot/Sprite2D"):
		_sprite = $"VisualRoot/Sprite2D" as Sprite2D
		if _sprite.texture == null and texture != null:
			_sprite.texture = texture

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
		shape_node.shape = RectangleShape2D.new()

	if shape_node.shape is RectangleShape2D:
		(shape_node.shape as RectangleShape2D).size = size
	elif shape_node.shape is CircleShape2D:
		(shape_node.shape as CircleShape2D).radius = maxf(size.x, size.y) * 0.5

func flash(duration: float = 0.2) -> void:
	hit_flash_timer = duration

func get_rect() -> Rect2:
	return Rect2(position - size * 0.5, size)

func update_entity(delta: float, scroll_speed: float, normal_scroll_speed: float, player_pos: Vector2) -> void:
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

	if subtype == "rusher":
		if rush_timer > 0.0:
			rush_timer -= delta
			if rush_timer <= 0.0:
				rushing = true
				speed_factor = 2.8

	if _track_vertical_speed > 0.0:
		if position.x > player_pos.x - _track_activation_threshold:
			var tracking_scale = scroll_speed / normal_scroll_speed if normal_scroll_speed > 0.0 else 1.0
			position.y = move_toward(position.y, player_pos.y, _track_vertical_speed * tracking_scale * delta)

	if subtype == "sinewave":
		sin_time += delta
		position.y = base_y + sin(sin_time * _sine_frequency + phase_offset) * _sine_amplitude

	if subtype == "missile":
		if missile_track_timer > 0.0:
			missile_track_timer -= delta
			position.y = move_toward(position.y, player_pos.y, _track_vertical_speed * delta)
			if missile_track_timer <= 0.0:
				missile_target_y = position.y
		elif missile_lock_timer > 0.0:
			missile_lock_timer -= delta
			position.y = missile_target_y
			if missile_lock_timer <= 0.0:
				speed_factor = _missile_rush_speed
		else:
			position.y = missile_target_y

	if subtype == "mirror_grunt":
		var mirror_target_y := 2.0 * _mirror_center_y - player_pos.y
		position.y = move_toward(position.y, mirror_target_y, _mirror_track_speed * delta)

	position.x -= movement_speed * speed_factor * delta
	queue_redraw()

func _draw() -> void:
	var half := size * 0.5
	var rect := Rect2(-half, size)

	# Sprite2D handles enemy body rendering (artist-replaceable via Inspector)
	if _sprite != null and _sprite.texture != null:
		_draw_enemy_danger_frame(rect, danger_color)
		return

	if texture != null:
		_draw_texture_centered(texture, Vector2.ZERO, rect.size * 1.15, -PI / 2.0, Color(1, 1, 1))
		return

	match subtype:
		"blocker":
			_draw_blocker(rect)
		"rusher":
			_draw_rusher(rect)
		"anchor":
			_draw_anchor(rect)
		"unstable":
			_draw_unstable(rect)
		"sinewave":
			_draw_sinewave(rect)
		"missile":
			_draw_missile(rect)
		_:
			_draw_grunt(rect)

func _draw_grunt(rect: Rect2) -> void:
	var c := Color(0.92, 0.22, 0.18)
	if texture != null:
		_draw_texture_centered(texture, Vector2.ZERO, rect.size * 1.15, -PI / 2.0, c)
	else:
		draw_rect(rect, c)
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.16, rect.size.y * 0.18), Vector2(rect.size.x * 0.48, rect.size.y * 0.16)), Color(1.0, 0.58, 0.42))
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.14, rect.size.y * 0.72), Vector2(rect.size.x * 0.72, rect.size.y * 0.12)), Color(0.16, 0.035, 0.035))
	_draw_enemy_danger_frame(rect, danger_color)

func _draw_blocker(rect: Rect2) -> void:
	draw_rect(rect, Color(0.62, 0.08, 0.1))
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.12, rect.size.y * 0.18), Vector2(rect.size.x * 0.76, rect.size.y * 0.64)), Color(0.16, 0.28, 0.82))
	draw_circle(Vector2(-rect.size.x * 0.38, 0.0), 5.0, Color(1.0, 0.12, 0.08, 0.95))
	_draw_enemy_danger_frame(rect, danger_color)

func _draw_rusher(rect: Rect2) -> void:
	var c := Color(1.0, 0.46, 0.08)
	if not Engine.is_editor_hint() and rush_timer > 0.0:
		c = Color(1.0, 0.95, 0.18) if sin(Time.get_ticks_msec() / 40.0) > 0.0 else Color(1.0, 0.22, 0.04)
	draw_rect(rect, c)
	draw_line(Vector2(rect.position.x, 0.0), Vector2(rect.position.x - 14.0, -7.0), Color(1.0, 0.95, 0.65, 0.8), 2.0)
	draw_line(Vector2(rect.position.x, 0.0), Vector2(rect.position.x - 14.0, 7.0), Color(1.0, 0.95, 0.65, 0.8), 2.0)
	_draw_enemy_danger_frame(rect, danger_color)

func _draw_anchor(rect: Rect2) -> void:
	draw_rect(rect, Color(0.55, 0.07, 0.12))
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.18, rect.size.y * 0.16), Vector2(rect.size.x * 0.64, rect.size.y * 0.68)), Color(0.48, 0.22, 0.95))
	draw_arc(Vector2.ZERO, maxf(rect.size.x, rect.size.y) * 0.52, 0.0, TAU, 32, Color(0.95, 0.78, 1.0, 0.55), 2.0)
	draw_line(Vector2(-14.0, 0.0), Vector2(14.0, 0.0), Color.WHITE, 2.0)
	draw_line(Vector2(0.0, -14.0), Vector2(0.0, 14.0), Color.WHITE, 2.0)
	_draw_enemy_danger_frame(rect, danger_color)

func _draw_unstable(rect: Rect2) -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 80.0) if not Engine.is_editor_hint() else 0.5
	draw_rect(rect, Color(0.62, 0.05, 0.11))
	draw_circle(Vector2.ZERO, rect.size.x * 0.62, Color(1.0, 0.25, 0.9, 0.18 + 0.14 * pulse))
	draw_circle(Vector2.ZERO, rect.size.x * 0.42, Color(1.0, 0.45, 0.95, 0.9))
	draw_circle(Vector2.ZERO, rect.size.x * 0.18, Color(1.0, 1.0, 1.0, 0.95))
	draw_arc(Vector2.ZERO, 190.0 * 0.28, 0.0, TAU, 32, Color(1.0, 0.58, 0.95, 0.4), 1.5)
	_draw_enemy_danger_frame(rect, danger_color)

func _draw_enemy_danger_frame(rect: Rect2, accent: Color) -> void:
	draw_rect(rect.grow(4.0), Color(accent.r, accent.g, accent.b, 0.22), false, 2.0)
	var left := rect.position.x
	draw_line(Vector2(left - 8.0, 0.0), Vector2(left - 18.0, -8.0), accent, 2.0)
	draw_line(Vector2(left - 8.0, 0.0), Vector2(left - 18.0, 8.0), accent, 2.0)
	draw_line(rect.position + Vector2(7.0, 7.0), rect.position + rect.size - Vector2(7.0, 7.0), Color(accent.r, accent.g, accent.b, 0.78), 2.0)
	draw_line(rect.position + Vector2(7.0, rect.size.y - 7.0), rect.position + Vector2(rect.size.x - 7.0, 7.0), Color(accent.r, accent.g, accent.b, 0.78), 2.0)

func _draw_texture_centered(tex: Texture2D, center: Vector2, target_size: Vector2, rot: float, mod: Color) -> void:
	draw_set_transform(center, rot, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-target_size * 0.5, target_size), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_sinewave(rect: Rect2) -> void:
	var c := Color(0.12, 0.85, 0.62)
	draw_rect(rect, Color(0.12, 0.85, 0.62, 0.18))
	draw_rect(rect, c, false, 2.0)
	var points := PackedVector2Array()
	var steps := 16
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var px := rect.position.x + rect.size.x * t
		var py := sin(t * PI * 2.0) * rect.size.y * 0.32
		points.append(Vector2(px, py))
	draw_polyline(points, Color(0.9, 1.0, 0.9, 0.9), 2.0)
	_draw_enemy_danger_frame(rect, danger_color)

func _draw_missile(rect: Rect2) -> void:
	var c := Color(0.85, 0.12, 0.35)
	var half := rect.size * 0.5
	if not Engine.is_editor_hint():
		if missile_track_timer > 0.0:
			var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 40.0)
			draw_line(Vector2.ZERO, Vector2(96.0 - global_position.x, 0.0), Color(1.0, 0.12, 0.25, 0.25 + 0.45 * pulse), 2.0)
		elif missile_lock_timer > 0.0:
			draw_line(Vector2.ZERO, Vector2(96.0 - global_position.x, 0.0), Color(1.0, 0.05, 0.05, 0.9), 4.5)
			draw_line(Vector2.ZERO, Vector2(96.0 - global_position.x, 0.0), Color(1.0, 0.85, 0.85, 0.95), 1.5)

	var nose_x := rect.position.x
	var tail_x := rect.end.x
	var nose_cone := PackedVector2Array([
		Vector2(nose_x, 0.0),
		Vector2(nose_x + rect.size.x * 0.25, -half.y),
		Vector2(nose_x + rect.size.x * 0.25, half.y)
	])
	draw_polygon(nose_cone, PackedColorArray([Color.WHITE, c, c]))
	
	draw_rect(Rect2(nose_x + rect.size.x * 0.25, -half.y * 0.8, rect.size.x * 0.6, rect.size.y * 0.8), c)
	
	var tail_fin_top := PackedVector2Array([
		Vector2(tail_x - rect.size.x * 0.15, -half.y * 0.8),
		Vector2(tail_x, -half.y * 1.3),
		Vector2(tail_x, -half.y * 0.8)
	])
	var tail_fin_bottom := PackedVector2Array([
		Vector2(tail_x - rect.size.x * 0.15, half.y * 0.8),
		Vector2(tail_x, half.y * 1.3),
		Vector2(tail_x, half.y * 0.8)
	])
	draw_polygon(tail_fin_top, PackedColorArray([c, c, c]))
	draw_polygon(tail_fin_bottom, PackedColorArray([c, c, c]))

	if not Engine.is_editor_hint() and missile_track_timer <= 0.0 and missile_lock_timer <= 0.0:
		var flame_pulse := 0.7 + 0.3 * sin(Time.get_ticks_msec() / 25.0)
		var flame_len := 38.0 * flame_pulse
		var flame_points := PackedVector2Array([
			Vector2(tail_x, -half.y * 0.4),
			Vector2(tail_x + flame_len, 0.0),
			Vector2(tail_x, half.y * 0.4)
		])
		draw_polygon(flame_points, PackedColorArray([Color(1.0, 0.8, 0.2, 0.95), Color(1.0, 0.2, 0.0, 0.1), Color(1.0, 0.8, 0.2, 0.95)]))

	_draw_enemy_danger_frame(rect, danger_color)
