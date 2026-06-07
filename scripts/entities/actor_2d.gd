class_name Actor2D
extends Area2D

const SOLID_TINT_SHADER := preload("res://scenes/ui/shaders/solid_sprite_tint_2d.gdshader")

signal despawn_requested(actor)

@export var data: Resource
@export var visual_config: Resource
@export var debug_fallback_color := Color(1.0, 0.18, 0.12)

var movement_executor := preload("res://scripts/entities/movement_executor_2d.gd").new()
var velocity := Vector2.ZERO
var base_position := Vector2.ZERO
var elapsed := 0.0
var timeline_id := 0
var health := 1.0
var passed_player := false
var was_burst_spawned := false
var magnetized := false
var slow_collect_absorb_committed := false
var magnet_delay := 0.0
var magnet_speed := 980.0
var magnet_acceleration := 1400.0
var magnet_velocity := 0.0
var offscreen_padding := Vector2(220.0, 260.0)
var stall_time := 0.0
var pressure_push_direction := Vector2.ZERO
var pressure_push_distance := 0.0
var pressure_push_duration := 0.0
var pressure_push_elapsed := 0.0
var pressure_push_applied := 0.0

@onready var visual_root: Node2D = $VisualRoot
@onready var sprite: Sprite2D = $VisualRoot/Sprite2D
@onready var shape_node: CollisionShape2D = $CollisionShape2D

var _rush_timer := -1.0
var _track_timer := -1.0
var _lock_timer := 0.0
var _locked_y := 0.0
var _life_timer := -1.0
var _sweep_dir := 0.0
var _solid_tint_material: ShaderMaterial


func _ready() -> void:
	area_entered.connect(func(_area): pass)
	_setup_from_data()


func configure(p_data: Resource) -> void:
	data = p_data
	if is_inside_tree():
		_setup_from_data()


func lock_current_y() -> void:
	_locked_y = position.y


func get_locked_y() -> float:
	return _locked_y


func ensure_timeline_id() -> int:
	if timeline_id == 0:
		timeline_id = get_instance_id()
	return timeline_id


func _setup_from_data() -> void:
	base_position = position
	if data == null:
		return
	match data.kind:
		"hazard", "boss_bullet":
			collision_layer = 1 << 1
			collision_mask = 1 << 0
		"coin", "time_shard", "heart", "boost_gate", "cargo":
			collision_layer = 1 << 2
			collision_mask = 1 << 0
		"boss":
			collision_layer = 1 << 1
			collision_mask = 1 << 0
	health = maxf(1.0, data.max_health)
	if sprite != null:
		sprite.texture = data.texture
		sprite.modulate = Color(1.0, 1.0, 1.0, data.tint.a)
		sprite.visible = true
		sprite.rotation = PI / 2.0 if data.kind == "hazard" or data.kind == "boss" or data.kind == "boss_bullet" else 0.0
		_apply_sprite_solid_tint()
		if data.texture != null:
			var texture_size: Vector2 = data.texture.get_size()
			if texture_size.x > 0.0 and texture_size.y > 0.0:
				if data.kind == "hazard" or data.kind == "boss" or data.kind == "boss_bullet":
					sprite.scale = Vector2.ONE
				else:
					sprite.scale = Vector2(data.visual_size.x / texture_size.x, data.visual_size.y / texture_size.y)
	if shape_node != null and data.collision != null:
		shape_node.shape = data.collision.make_shape()
	if data.movement != null:
		_rush_timer = data.movement.rush_delay
		_track_timer = data.movement.track_duration
		_lock_timer = data.movement.lock_duration
		_life_timer = data.movement.lifetime
		_sweep_dir = 0.0


func update_actor(delta: float, scroll_speed: float, normal_scroll_speed: float, player_pos: Vector2, play_rect: Rect2) -> void:
	if data == null:
		return
	elapsed += delta
	if stall_time > 0.0:
		stall_time = maxf(0.0, stall_time - delta)
		queue_redraw()
		return
	if magnet_delay > 0.0:
		magnet_delay = maxf(0.0, magnet_delay - delta)
	var movement: Resource = data.movement
	movement_executor.update(self, movement, delta, scroll_speed, normal_scroll_speed, player_pos, play_rect)

	if magnetized and magnet_delay <= 0.0 and data.kind != "hazard":
		var to_player := player_pos - position
		if to_player.length_squared() > 0.001:
			if data.use_direct_magnet:
				position += to_player.normalized() * magnet_speed * delta
			else:
				magnet_velocity = move_toward(magnet_velocity, magnet_speed, magnet_acceleration * delta)
				position += to_player.normalized() * magnet_velocity * delta

	_update_pressure_push(delta)

	if _life_timer > 0.0:
		_life_timer -= delta
		if _life_timer <= 0.0:
			despawn_requested.emit(self)
	if position.x < play_rect.position.x - offscreen_padding.x or position.y < play_rect.position.y - offscreen_padding.y or position.y > play_rect.end.y + offscreen_padding.y:
		despawn_requested.emit(self)
	queue_redraw()


func apply_damage(amount: float) -> bool:
	health -= amount
	if health <= 0.0:
		despawn_requested.emit(self)
		return true
	return false


func apply_stall(duration: float) -> void:
	stall_time = maxf(stall_time, duration)


func apply_pressure_push(direction: Vector2, distance: float, duration: float) -> void:
	if direction.length_squared() <= 0.001 or distance <= 0.0 or duration <= 0.0:
		return
	pressure_push_direction = direction.normalized()
	pressure_push_distance = maxf(pressure_push_distance - pressure_push_applied, 0.0) + distance
	pressure_push_duration = maxf(0.01, duration)
	pressure_push_elapsed = 0.0
	pressure_push_applied = 0.0


func get_timeline_state() -> Dictionary:
	ensure_timeline_id()
	return {
		"timeline_id": timeline_id,
		"entity_id": data.id if data != null else &"",
		"position": position,
		"velocity": velocity,
		"elapsed": elapsed,
		"base_position": base_position,
		"health": health,
		"passed_player": passed_player,
		"was_burst_spawned": was_burst_spawned,
		"magnetized": magnetized,
		"slow_collect_absorb_committed": slow_collect_absorb_committed,
		"magnet_delay": magnet_delay,
		"magnet_speed": magnet_speed,
		"magnet_velocity": magnet_velocity,
		"stall_time": stall_time,
		"pressure_push_direction": pressure_push_direction,
		"pressure_push_distance": pressure_push_distance,
		"pressure_push_duration": pressure_push_duration,
		"pressure_push_elapsed": pressure_push_elapsed,
		"pressure_push_applied": pressure_push_applied,
		"rush_timer": _rush_timer,
		"track_timer": _track_timer,
		"lock_timer": _lock_timer,
		"locked_y": _locked_y,
		"life_timer": _life_timer,
		"sweep_dir": _sweep_dir,
	}


func apply_timeline_state(state: Dictionary) -> void:
	if state.has("timeline_id"):
		timeline_id = int(state["timeline_id"])
	if state.has("position"):
		position = state["position"]
	if state.has("velocity"):
		velocity = state["velocity"]
	elapsed = float(state.get("elapsed", elapsed))
	base_position = state.get("base_position", base_position)
	health = float(state.get("health", health))
	passed_player = bool(state.get("passed_player", passed_player))
	was_burst_spawned = bool(state.get("was_burst_spawned", was_burst_spawned))
	magnetized = bool(state.get("magnetized", magnetized))
	slow_collect_absorb_committed = bool(state.get("slow_collect_absorb_committed", state.get("time_shard_absorb_committed", slow_collect_absorb_committed)))
	magnet_delay = float(state.get("magnet_delay", magnet_delay))
	magnet_speed = float(state.get("magnet_speed", magnet_speed))
	magnet_velocity = float(state.get("magnet_velocity", magnet_velocity))
	stall_time = float(state.get("stall_time", stall_time))
	pressure_push_direction = state.get("pressure_push_direction", pressure_push_direction)
	pressure_push_distance = float(state.get("pressure_push_distance", pressure_push_distance))
	pressure_push_duration = float(state.get("pressure_push_duration", pressure_push_duration))
	pressure_push_elapsed = float(state.get("pressure_push_elapsed", pressure_push_elapsed))
	pressure_push_applied = float(state.get("pressure_push_applied", pressure_push_applied))
	_rush_timer = float(state.get("rush_timer", _rush_timer))
	_track_timer = float(state.get("track_timer", _track_timer))
	_lock_timer = float(state.get("lock_timer", _lock_timer))
	_locked_y = float(state.get("locked_y", _locked_y))
	_life_timer = float(state.get("life_timer", _life_timer))
	_sweep_dir = float(state.get("sweep_dir", _sweep_dir))
	queue_redraw()


func _update_pressure_push(delta: float) -> void:
	if pressure_push_duration <= 0.0 or pressure_push_distance <= 0.0:
		return
	pressure_push_elapsed = minf(pressure_push_duration, pressure_push_elapsed + delta)
	var progress := clampf(pressure_push_elapsed / maxf(0.01, pressure_push_duration), 0.0, 1.0)
	var eased := 2.0 * progress * progress if progress < 0.5 else 1.0 - pow(-2.0 * progress + 2.0, 2.0) * 0.5
	var target_applied := pressure_push_distance * eased
	var push_delta := pressure_push_direction * (target_applied - pressure_push_applied)
	pressure_push_applied = target_applied
	position += push_delta
	if data != null and data.movement != null:
		if data.movement.kind == 1:
			base_position.y += push_delta.y
		elif data.movement.kind == 3:
			_locked_y += push_delta.y
	if pressure_push_elapsed >= pressure_push_duration:
		pressure_push_direction = Vector2.ZERO
		pressure_push_distance = 0.0
		pressure_push_duration = 0.0
		pressure_push_elapsed = 0.0
		pressure_push_applied = 0.0


func _draw() -> void:
	if data == null:
		return
	var visual_size: Vector2 = data.visual_size if data != null else Vector2(64.0, 40.0)
	_draw_missile_warning()
	match _visual_shape():
		"coin_diamond":
			_draw_coin_diamond()
		"time_shard_diamond":
			_draw_time_shard_diamond()
		"heart":
			_draw_heart_shape()
		"boost_gate":
			_draw_boost_gate_shape()
		"gravity_hole":
			_draw_gravity_hole_shape()
		"enemy_triangle":
			_draw_enemy_solid_fallback(visual_size)
		"boss_bullet_diamond":
			_draw_boss_bullet_diamond(visual_size)
		"debug_rect":
			draw_rect(Rect2(-visual_size * 0.5, visual_size), debug_fallback_color)


func _visual_shape() -> String:
	var configured := String(data.get(&"visual_shape")) if data != null and data.get(&"visual_shape") != null else "auto"
	if configured != "" and configured != "auto":
		return configured
	match data.kind:
		"coin":
			return "coin_diamond"
		"time_shard":
			return "sprite" if data.texture != null else "time_shard_diamond"
		"heart":
			return "sprite" if data.texture != null else "heart"
		"boost_gate":
			return "boost_gate"
		"cargo":
			return "sprite" if data.texture != null else "debug_rect"
	if data.id == &"gravity_hole" and data.texture == null:
		return "gravity_hole"
	if _uses_enemy_solid_tint() and data.texture == null:
		return "boss_bullet_diamond" if data.kind == "boss_bullet" else "enemy_triangle"
	return "sprite" if data.texture != null else "debug_rect"


func _draw_coin_diamond() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, -15), Vector2(15, 0), Vector2(0, 15), Vector2(-15, 0)]), _visual_color("coin_outer_color", Color(1.0, 0.81, 0.24)))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -8), Vector2(8, 0), Vector2(0, 8), Vector2(-8, 0)]), _visual_color("coin_inner_color", Color(1.0, 0.95, 0.66)))


func _draw_time_shard_diamond() -> void:
	var shard_color := _visual_color("time_shard_color", Color(0.25, 0.95, 1.0, 1.0))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -17), Vector2(17, 0), Vector2(0, 17), Vector2(-17, 0)]), shard_color)
	draw_circle(Vector2.ZERO, 6.0, Color(0.9, 1.0, 1.0))


func _draw_heart_shape() -> void:
	var outer := _visual_color("heart_outer_color", Color(1.0, 0.16, 0.24, 1.0))
	var inner := _visual_color("heart_inner_color", Color(1.0, 0.66, 0.72, 1.0))
	var points := PackedVector2Array([
		Vector2(0, 15), Vector2(-16, 1), Vector2(-13, -12), Vector2(-4, -15),
		Vector2(0, -8), Vector2(4, -15), Vector2(13, -12), Vector2(16, 1),
	])
	draw_colored_polygon(points, outer)
	draw_circle(Vector2(-6, -5), 6.5, inner)
	draw_circle(Vector2(6, -5), 6.5, inner)


func _draw_boost_gate_shape() -> void:
	var half := Vector2(54.0, 74.0) * 0.5
	var color := _visual_color("boost_gate_color", Color(1.0, 0.72, 0.18, 0.9))
	draw_line(Vector2(-half.x, -half.y), Vector2(half.x, -half.y), color, 4.0)
	draw_line(Vector2(-half.x, -half.y), Vector2(-half.x, half.y), color, 4.0)
	draw_line(Vector2(half.x, -half.y), Vector2(half.x, half.y), color, 4.0)


func _draw_gravity_hole_shape() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, -82), Vector2(40, -70), Vector2(70, -40), Vector2(82, 0), Vector2(70, 40), Vector2(40, 70), Vector2(0, 82), Vector2(-40, 70), Vector2(-70, 40), Vector2(-82, 0), Vector2(-70, -40), Vector2(-40, -70)]), _visual_color("gravity_outer_color", Color(0.388, 0.188, 1.0, 0.227)))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -36), Vector2(25, -25), Vector2(36, 0), Vector2(25, 25), Vector2(0, 36), Vector2(-25, 25), Vector2(-36, 0), Vector2(-25, -25)]), _visual_color("gravity_core_color", Color(0.086, 0.035, 0.122, 1.0)))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -14), Vector2(10, -10), Vector2(14, 0), Vector2(10, 10), Vector2(0, 14), Vector2(-10, 10), Vector2(-14, 0), Vector2(-10, -10)]), _visual_color("gravity_dot_color", Color(0.847, 0.765, 1.0, 1.0)))


func _apply_sprite_solid_tint() -> void:
	if sprite == null:
		return
	if not _uses_enemy_solid_tint():
		sprite.material = null
		if data != null:
			sprite.modulate = data.tint
		return
	if _solid_tint_material == null:
		_solid_tint_material = ShaderMaterial.new()
		_solid_tint_material.shader = SOLID_TINT_SHADER
	var tint := _enemy_solid_tint()
	_solid_tint_material.set_shader_parameter("tint_color", tint)
	sprite.material = _solid_tint_material


func _uses_enemy_solid_tint() -> bool:
	if data == null:
		return false
	if not _visual_bool(&"enemy_solid_tint_enabled", true):
		return false
	return data.kind == "hazard" or data.kind == "boss" or data.kind == "boss_bullet"


func _draw_enemy_solid_fallback(size: Vector2) -> void:
	var half := size * 0.5
	var tint := _enemy_solid_tint()
	if data != null and data.kind == "boss_bullet":
		_draw_boss_bullet_diamond(size)
		return
	draw_colored_polygon(PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, 0.0), Vector2(-half.x, half.y)]), tint)


func _draw_boss_bullet_diamond(size: Vector2) -> void:
	var half := size * 0.5
	draw_colored_polygon(PackedVector2Array([Vector2(0.0, -half.y), Vector2(half.x, 0.0), Vector2(0.0, half.y), Vector2(-half.x, 0.0)]), _enemy_solid_tint())


func _enemy_solid_tint() -> Color:
	var fallback := _visual_color(&"enemy_solid_tint_color", Color(0.58, 0.66, 0.82, 1.0))
	if data == null:
		return fallback
	var tint: Color = data.tint
	if is_equal_approx(tint.r, 1.0) and is_equal_approx(tint.g, 1.0) and is_equal_approx(tint.b, 1.0):
		return fallback
	return tint


func _draw_missile_warning() -> void:
	if data == null or data.movement == null or data.movement.kind != 3:
		return
	var target := _missile_warning_target_local()
	if _track_timer > 0.0:
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 75.0)
		var track := _visual_color("missile_track_color", Color(1.0, 0.12, 0.25, 1.0))
		draw_line(Vector2.ZERO, target, Color(track.r, track.g, track.b, 0.25 + 0.45 * pulse), 2.0)
	elif _lock_timer > 0.0:
		draw_line(Vector2.ZERO, target, _visual_color("missile_lock_color", Color(1.0, 0.05, 0.05, 0.9)), 4.5)
		draw_line(Vector2.ZERO, target, _visual_color("missile_lock_core_color", Color(1.0, 0.85, 0.85, 0.95)), 1.5)


func _missile_warning_target_local() -> Vector2:
	var padding := _visual_float("missile_warning_offscreen_padding", 96.0)
	var canvas_transform := get_canvas_transform()
	var screen_position := canvas_transform * global_position
	var target_screen := Vector2(-padding, screen_position.y)
	var target_global := canvas_transform.affine_inverse() * target_screen
	return to_local(target_global)


func _visual_color(property: StringName, fallback: Color) -> Color:
	if visual_config != null:
		var value = visual_config.get(property)
		if value is Color:
			return value
	return fallback


func _visual_float(property: StringName, fallback: float) -> float:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return float(value)
	return fallback


func _visual_bool(property: StringName, fallback: bool) -> bool:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return bool(value)
	return fallback
