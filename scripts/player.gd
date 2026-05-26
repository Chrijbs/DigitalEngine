extends Node2D
class_name Player

@export_group("Properties")
@export var move_speed := 600.0
@export var acceleration := 2000.0
@export var drag := 900.0
@export var slow_speed_scale := 0.5
@export var fast_speed_scale := 2.0
@export var collision_size := Vector2(52.0, 42.0)
@export var visual_size := Vector2(64.0, 52.0)
@export var texture: Texture2D

@export_group("Flame Colors")
@export var hit_flash_shader: Shader
@export var flame_glow_color := Color(1.0, 0.58, 0.12, 1.0)
@export var flame_line_color := Color(1.0, 0.48, 0.08, 1.0)
@export var flame_burst_flame_color := Color(1.0, 0.75, 0.22, 1.0)
@export var flame_texture: Texture2D
@export var flame_burst_circle_color := Color(1.0, 0.74, 0.22, 1.0)

@export_group("Fever Flame")
@export var fever_flame_hue_speed := 2.0
@export var fever_flame_saturation := 0.85
@export var fever_flame_value := 0.95

var velocity := Vector2.ZERO
var invulnerable_time: float:
	get: return health_component.invulnerable_time if health_component != null else 0.0
	set(value):
		if health_component != null:
			health_component.invulnerable_time = value
var boost_catapult_time := 0.0
var boost_catapult_velocity := 0.0
var brake_drift_velocity := 0.0

# Components
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var graze_area: GrazeComponent = $GrazeComponent

# Hit flash state
var hit_flash_material: ShaderMaterial
var hit_flash_timer := 0.0

# State fields updated by main
var time_throttle := 0.0
var active_mode := 1 # SpeedMode.NORMAL (0 = SLOW, 1 = NORMAL, 2 = FAST)
var fast_overdrive_time := 0.0
var fast_overdrive_grace := 1.25
var fast_overdrive_hitbox_scale := 0.22
var boost_burst_threshold := 0.68
var brake_forward_drift_decay := 300.0
var fever_active := false

func _ready() -> void:
	var shader = hit_flash_shader if hit_flash_shader != null else load("res://scenes/ui/hit_flash.gdshader")
	if shader != null:
		hit_flash_material = ShaderMaterial.new()
		hit_flash_material.shader = shader
		hit_flash_material.set_shader_parameter("flash_color", Color(1.0, 1.0, 1.0, 1.0))
		hit_flash_material.set_shader_parameter("flash_modifier", 0.0)
		
		if has_node("Sprite2D"):
			$Sprite2D.material = hit_flash_material
		else:
			self.material = hit_flash_material

	# Disable process on health component so main can update invulnerable_time using gameplay_delta
	if health_component != null:
		health_component.set_process(false)

	# Initialize collision shapes if they don't have them
	var hb_shape_node = $HurtboxComponent/CollisionShape2D
	if hb_shape_node != null and hb_shape_node.shape == null:
		hb_shape_node.shape = RectangleShape2D.new()

	var gr_shape_node = $GrazeComponent/CollisionShape2D
	if gr_shape_node != null and gr_shape_node.shape == null:
		gr_shape_node.shape = RectangleShape2D.new()
		
	update_collision_shapes()

func update_collision_shapes() -> void:
	var hb_shape_node = $HurtboxComponent/CollisionShape2D
	if hb_shape_node != null and hb_shape_node.shape is RectangleShape2D:
		var is_slow_mode = active_mode == 0 # SpeedMode.SLOW
		var current_collision_size = Vector2(24.0, 18.0) if is_slow_mode else get_size()
		(hb_shape_node.shape as RectangleShape2D).size = current_collision_size

	var gr_shape_node = $GrazeComponent/CollisionShape2D
	if gr_shape_node != null and gr_shape_node.shape is RectangleShape2D:
		var is_slow_mode = active_mode == 0
		var active_graze_distance = 64.0 if is_slow_mode else 38.0
		var current_collision_size = Vector2(24.0, 18.0) if is_slow_mode else get_size()
		(gr_shape_node.shape as RectangleShape2D).size = current_collision_size + Vector2(active_graze_distance, active_graze_distance) * 2.0

func get_size() -> Vector2:
	var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
	return collision_size * (1.0 + fast_overdrive_hitbox_scale * overdrive_pressure)

func get_rect() -> Rect2:
	return Rect2(position - get_size() * 0.5, get_size())

func reset(start_pos: Vector2) -> void:
	position = start_pos
	velocity = Vector2.ZERO
	invulnerable_time = 0.0
	boost_catapult_time = 0.0
	boost_catapult_velocity = 0.0
	brake_drift_velocity = 0.0
	time_throttle = 0.0
	active_mode = 1
	fast_overdrive_time = 0.0
	fever_active = false
	hit_flash_timer = 0.0
	if hit_flash_material != null:
		hit_flash_material.set_shader_parameter("flash_modifier", 0.0)
	if health_component != null:
		health_component.reset()


func flash(duration: float = 0.25) -> void:
	hit_flash_timer = duration

func update_movement(delta: float, play_rect: Rect2) -> void:
	var input := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input.y += 1.0

	if input.length_squared() > 1.0:
		input = input.normalized()

	var is_catapulting := boost_catapult_time > 0.0
	if is_catapulting:
		boost_catapult_time = maxf(boost_catapult_time - delta, 0.0)
		boost_catapult_velocity = move_toward(boost_catapult_velocity, 0.0, 950.0 * delta)
		input.y *= 0.15

	var mode_speed_scale := 1.0
	if time_throttle < 0.0:
		mode_speed_scale = lerpf(1.0, slow_speed_scale, -time_throttle)
	elif time_throttle > 0.0:
		mode_speed_scale = lerpf(1.0, fast_speed_scale, time_throttle)

	var home_x := play_rect.position.x + 180.0
	var target_x_vel := 0.0 if is_catapulting else (home_x - position.x) * 4.0
	var target_velocity := Vector2(target_x_vel, input.y * move_speed * mode_speed_scale)
	if input.length_squared() > 0.0:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	else:
		# Drag Y toward zero, but keep X homing so player drifts back to home_x
		velocity = velocity.move_toward(Vector2(target_x_vel, 0.0), drag * delta)

	position += velocity * delta
	if is_catapulting:
		position.x += boost_catapult_velocity * delta

	if brake_drift_velocity > 0.0:
		position.x += brake_drift_velocity * delta
		brake_drift_velocity = maxf(brake_drift_velocity - brake_forward_drift_decay * delta, 0.0)

	var bounds := play_rect.grow(-18.0)
	var is_boss_fight := false
	var parent = get_parent()
	if parent != null and "boss_fight_active" in parent:
		is_boss_fight = parent.boss_fight_active

	if is_boss_fight:
		position.x = home_x
		velocity.x = 0.0
		brake_drift_velocity = 0.0
	else:
		position.x = clampf(position.x, bounds.position.x, bounds.end.x)
	position.y = clampf(position.y, bounds.position.y, bounds.end.y)
	if is_equal_approx(position.x, bounds.position.x) or is_equal_approx(position.x, bounds.end.x):
		velocity.x = 0.0
	if is_equal_approx(position.y, bounds.position.y) or is_equal_approx(position.y, bounds.end.y):
		velocity.y = 0.0

	update_collision_shapes()

	# Request redraw because canvas draw coordinate changes depend on position
	queue_redraw()

func _process(delta: float) -> void:
	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		if hit_flash_material != null:
			var flash_intensity := clampf(hit_flash_timer / 0.25, 0.0, 1.0)
			hit_flash_material.set_shader_parameter("flash_modifier", flash_intensity)
	else:
		if hit_flash_material != null:
			hit_flash_material.set_shader_parameter("flash_modifier", 0.0)

	if has_node("Sprite2D"):
		var sprite_node := $Sprite2D as Sprite2D
		var color := Color(0.9, 0.96, 1.0)
		if active_mode == 2: # SpeedMode.FAST
			color = Color(1.0, 0.72, 0.3)
		elif active_mode == 0: # SpeedMode.SLOW
			color = Color(0.45, 0.78, 1.0)
		if invulnerable_time > 0.0 and int(invulnerable_time * 16.0) % 2 == 0:
			color.a = 0.35
		sprite_node.modulate = color

func _draw() -> void:
	var color := Color(0.9, 0.96, 1.0)
	if active_mode == 2: # SpeedMode.FAST
		color = Color(1.0, 0.72, 0.3)
	elif active_mode == 0: # SpeedMode.SLOW
		color = Color(0.45, 0.78, 1.0)
	if invulnerable_time > 0.0 and int(invulnerable_time * 16.0) % 2 == 0:
		color.a = 0.35

	if time_throttle > 0.08:
		_draw_boost_flame()

	if not has_node("Sprite2D"):
		if texture != null:
			_draw_texture_centered(texture, Vector2.ZERO, visual_size, PI / 2.0, color)
		else:
			draw_polygon(PackedVector2Array([Vector2(34.0, 0.0), Vector2(-26.0, -24.0), Vector2(-14.0, 0.0), Vector2(-26.0, 24.0)]), PackedColorArray([color, color, color, color]))
			draw_circle(Vector2(-8.0, 0.0), 6.0, Color(0.08, 0.12, 0.16))

	if active_mode == 0: # SpeedMode.SLOW
		var slow := -time_throttle
		draw_circle(Vector2.ZERO, 40.0, Color(0.18, 0.95, 0.42, 0.1 + 0.08 * slow))
		draw_arc(Vector2.ZERO, 40.0, 0.0, TAU, 48, Color(0.18, 0.95, 0.42, 0.36 + 0.18 * slow), 1.5)
		draw_circle(Vector2.ZERO, 6.0, Color(0.2, 0.8, 1.0, 0.95))
		draw_circle(Vector2.ZERO, 2.5, Color(1.0, 1.0, 1.0, 1.0))

	# Update the PressureBar scene node if it exists
	var bar = get_node_or_null("PlayerPressureBar")
	if bar != null:
		bar.update_bar(time_throttle, fast_overdrive_time, fast_overdrive_grace, boost_burst_threshold)

func _draw_boost_flame() -> void:
	var charge := clampf(time_throttle / boost_burst_threshold, 0.0, 1.0)
	var burst := clampf((time_throttle - boost_burst_threshold) / maxf(0.01, 1.0 - boost_burst_threshold), 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 45.0)

	var glow_c: Color
	var line_c: Color
	var burst_flame_c: Color
	var burst_circle_c: Color

	if fever_active:
		var base_hue := fmod(Time.get_ticks_msec() / 1000.0 * fever_flame_hue_speed, 1.0)
		glow_c = Color.from_hsv(fmod(base_hue, 1.0), fever_flame_saturation, fever_flame_value)
		line_c = Color.from_hsv(fmod(base_hue + 0.08, 1.0), fever_flame_saturation, fever_flame_value)
		burst_flame_c = Color.from_hsv(fmod(base_hue + 0.16, 1.0), fever_flame_saturation, fever_flame_value)
		burst_circle_c = Color.from_hsv(fmod(base_hue + 0.24, 1.0), fever_flame_saturation, fever_flame_value)
	else:
		glow_c = flame_glow_color
		line_c = flame_line_color
		burst_flame_c = flame_burst_flame_color
		burst_circle_c = flame_burst_circle_color

	if burst <= 0.0:
		var glow := Color(glow_c.r, glow_c.g, glow_c.b, glow_c.a * (0.16 + 0.14 * charge))
		draw_circle(Vector2(-36.0, 0.0), 14.0 + 10.0 * charge + 3.0 * pulse, glow)
		for i in range(3):
			var length := 20.0 + charge * 34.0 + float(i) * 8.0
			var y := -10.0 + float(i) * 10.0
			draw_line(Vector2(-28.0, y), Vector2(-28.0 - length, y * 0.6), Color(line_c.r, line_c.g, line_c.b, line_c.a * (0.16 + 0.22 * charge)), 3.0 + 2.0 * charge)
	else:
		var flame_color := Color(burst_flame_c.r, burst_flame_c.g, burst_flame_c.b)
		for i in range(7):
			var alpha := (0.34 - float(i) * 0.035) * (0.55 + burst * 0.75)
			var length := 58.0 + burst * 82.0 + float(i) * 18.0
			var spread := 8.0 + float(i % 3) * 8.0
			var y_top := -spread
			var y_bottom := spread
			flame_color.a = alpha
			draw_line(Vector2(-30.0 - i * 5.0, y_top), Vector2(-30.0 - length, y_top * 0.2), flame_color, 5.0 + burst * 4.0)
			draw_line(Vector2(-30.0 - i * 5.0, y_bottom), Vector2(-30.0 - length, y_bottom * 0.2), flame_color, 5.0 + burst * 4.0)
		draw_circle(Vector2(-46.0, 0.0), 20.0 + 9.0 * pulse, Color(burst_circle_c.r, burst_circle_c.g, burst_circle_c.b, burst_circle_c.a * (0.28 + 0.24 * burst)))

func _draw_texture_centered(tex: Texture2D, center: Vector2, size: Vector2, rot: float, mod: Color) -> void:
	draw_set_transform(center, rot, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-size * 0.5, size), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
