class_name FXController
extends Node

@export var collect_sound: AudioStreamPlayer
@export var hit_sound: AudioStreamPlayer
@export var hud: HUD
@export var shake_target: Node2D
@export var time_controller: TimeController
@export var reward_manager: RewardManager
@export var fx_config: FXConfig

# Preload visual juice particle scenes
@export var particles_explosion_scene: PackedScene = preload("res://scenes/effects/particles_explosion.tscn")
@export var particles_collect_scene: PackedScene = preload("res://scenes/effects/particles_collect.tscn")
@export var particles_graze_scene: PackedScene = preload("res://scenes/effects/particles_graze.tscn")
@export var floaty_text_scene: PackedScene = preload("res://scenes/ui/floaty_text.tscn")

var particles: Array = []
var shockwave_active := false
var shockwave_radius := 0.0
var shockwave_center := Vector2.ZERO
var hit_flash_time := 0.0
var rescue_flash_time := 0.0
var shake_time := 0.0
var shake_strength := 0.0
var coin_collect_pitch_steps := 0
var coin_collect_pitch_timer := 0.0
var backlash_shake_intensity := 0.0
var backlash_vignette_intensity := 0.0
var time_snap_desaturation := 0.0
var snap_frost_applied := false
var _last_ticks_msec := 0.0

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	if reward_manager != null:
		reward_manager.time_backlash_entered.connect(_on_backlash_entered)
		reward_manager.time_backlash_ended.connect(_on_backlash_ended)
	if time_controller != null:
		time_controller.time_snap_activated.connect(_on_snap_activated)
		time_controller.time_snap_ended.connect(_on_snap_ended)


func reset() -> void:
	particles.clear()
	shockwave_active = false
	shockwave_radius = 0.0
	shockwave_center = Vector2.ZERO
	hit_flash_time = 0.0
	rescue_flash_time = 0.0
	shake_time = 0.0
	shake_strength = 0.0
	coin_collect_pitch_steps = 0
	coin_collect_pitch_timer = 0.0
	backlash_shake_intensity = 0.0
	backlash_vignette_intensity = 0.0
	time_snap_desaturation = 0.0
	snap_frost_applied = false
	_last_ticks_msec = 0.0
	if shake_target != null:
		shake_target.position = Vector2.ZERO


func update(delta: float, fever_active: bool, fast_overdrive_time: float, fast_overdrive_grace: float) -> void:
	# Compute unscaled real-time delta to ensure screen shake decay is independent of time_scale
	var current_ticks := float(Time.get_ticks_msec())
	if _last_ticks_msec == 0.0:
		_last_ticks_msec = current_ticks
	var real_delta := (current_ticks - _last_ticks_msec) / 1000.0
	_last_ticks_msec = current_ticks
	real_delta = minf(real_delta, 0.15)

	# Decrement pitch scale cooldown
	coin_collect_pitch_timer = maxf(coin_collect_pitch_timer - delta, 0.0)
	if coin_collect_pitch_timer <= 0.0:
		coin_collect_pitch_steps = 0

	# Update custom drawn particles
	for p in particles:
		p["life"] = float(p["life"]) - delta
		p["pos"] = Vector2(p["pos"]) + Vector2(p["vel"]) * delta
	particles = particles.filter(func(p: Dictionary) -> bool: return float(p["life"]) > 0.0)

	# Update shockwave
	if shockwave_active:
		var speed := fx_config.shockwave_speed if fx_config != null else 2400.0
		var max_radius := fx_config.shockwave_max_radius if fx_config != null else 1200.0
		shockwave_radius += speed * delta
		if shockwave_radius >= max_radius:
			shockwave_active = false

	# Update screen shake
	_update_screen_shake(real_delta, fever_active, fast_overdrive_time, fast_overdrive_grace)
	_update_backlash_visuals(delta)
	_update_snap_visuals(delta)


func _update_screen_shake(real_delta: float, fever_active: bool, fast_overdrive_time: float, fast_overdrive_grace: float) -> void:
	var base_shake := 0.0
	if shake_time > 0.0:
		shake_time -= real_delta
		base_shake = shake_strength * clampf(shake_time / 0.16, 0.0, 1.0)

	var overdrive_shake := 0.0
	if not fever_active and fast_overdrive_time > fast_overdrive_grace:
		var divisor := fx_config.overdrive_pressure_divisor if fx_config != null else 2.0
		var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / divisor, 0.0, 1.0)
		overdrive_shake = overdrive_pressure * (fx_config.overdrive_shake_mult if fx_config != null else 6.8)
	elif fever_active:
		overdrive_shake = fx_config.fever_base_shake if fx_config != null else 4.0

	var total_shake := base_shake + overdrive_shake
	if EffectsManager != null:
		EffectsManager.extra_shake_amplitude = total_shake
	elif shake_target != null:
		if total_shake > 0.0:
			shake_target.position = Vector2(rng.randf_range(-total_shake, total_shake), rng.randf_range(-total_shake, total_shake))
		else:
			shake_target.position = Vector2.ZERO

func play_collect_sound(pitch_scale: float = 1.0) -> void:
	if collect_sound != null:
		collect_sound.pitch_scale = pitch_scale
		_play_sound(collect_sound)

func play_coin_collect_sound(pitch_base: float, pitch_step: float, pitch_max: float) -> void:
	coin_collect_pitch_steps += 1
	coin_collect_pitch_timer = 0.35
	var pitch := minf(pitch_max, pitch_base + float(coin_collect_pitch_steps) * pitch_step)
	play_collect_sound(pitch)

func play_hit_sound(pitch_scale: float = 1.0) -> void:
	if hit_sound != null:
		hit_sound.pitch_scale = pitch_scale
		_play_sound(hit_sound)

func _play_sound(sound_player: AudioStreamPlayer) -> void:
	if sound_player == null or sound_player.stream == null:
		return
	sound_player.stop()
	sound_player.play()

func spawn_particle(p_pos: Vector2, p_vel: Vector2, p_color: Color, p_life: float) -> void:
	particles.append({
		"pos": p_pos,
		"vel": p_vel,
		"color": p_color,
		"life": p_life,
		"max_life": p_life,
	})

func spawn_explosion(pos: Vector2, color: Color, amount := 20, scale_max := 8.0) -> void:
	if particles_explosion_scene != null:
		var p = particles_explosion_scene.instantiate() as CPUParticles2D
		p.position = pos
		p.color = color
		p.amount = amount
		p.scale_amount_max = scale_max
		get_parent().add_child(p)

func spawn_burst_shatter(pos: Vector2) -> void:
	if particles_explosion_scene == null:
		return
	var p = particles_explosion_scene.instantiate() as CPUParticles2D
	p.position = pos
	p.color = Color(0.5, 0.85, 1.0)
	p.amount = 30
	p.lifetime = 0.35
	p.spread = 360.0
	p.initial_velocity_min = 200.0
	p.initial_velocity_max = 450.0
	p.damping_min = 160.0
	p.damping_max = 280.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 6.0
	p.one_shot = true
	p.emitting = true
	get_parent().add_child(p)

func spawn_collect(pos: Vector2) -> void:
	if particles_collect_scene != null:
		var p = particles_collect_scene.instantiate() as CPUParticles2D
		p.position = pos
		get_parent().add_child(p)

func spawn_graze(pos: Vector2, is_slow: bool) -> void:
	if particles_graze_scene != null:
		var gp = particles_graze_scene.instantiate() as CPUParticles2D
		gp.position = pos
		gp.amount = 12 if is_slow else 8
		get_parent().add_child(gp)

func add_floaty_text(p_text: String, p_pos: Vector2, p_color: Color) -> void:
	if hud != null and floaty_text_scene != null:
		var ft = floaty_text_scene.instantiate() as FloatyText
		hud.add_child(ft)
		ft.setup(p_text, p_color, p_pos)

func pulse(duration: float, strength: float) -> void:
	shake_time = maxf(shake_time, duration)
	shake_strength = maxf(shake_strength, strength)

func trigger_hit_flash(duration: float) -> void:
	hit_flash_time = duration

func trigger_rescue_flash(duration: float) -> void:
	rescue_flash_time = duration

func trigger_shockwave(center: Vector2) -> void:
	shockwave_active = true
	shockwave_radius = 0.0
	shockwave_center = center

# ── Time Backlash visuals ──
func _on_backlash_entered() -> void:
	backlash_vignette_intensity = 1.0
	backlash_shake_intensity = fx_config.backlash_decay_rate if fx_config != null else 4.0

func _on_backlash_ended() -> void:
	backlash_vignette_intensity = 0.0
	backlash_shake_intensity = 0.0

func _update_backlash_visuals(delta: float) -> void:
	var backlash_rate := fx_config.backlash_decay_rate if fx_config != null else 4.0
	var vignette_rate := fx_config.vignette_decay_rate if fx_config != null else 5.0
	if reward_manager != null and reward_manager.time_backlash_active:
		backlash_vignette_intensity = 1.0
		backlash_shake_intensity = backlash_rate
	else:
		backlash_vignette_intensity = maxf(0.0, backlash_vignette_intensity - delta * backlash_rate)
		backlash_shake_intensity = maxf(0.0, backlash_shake_intensity - delta * vignette_rate)

	if backlash_shake_intensity > 0.0 and EffectsManager != null:
		EffectsManager.extra_shake_amplitude = maxf(
			EffectsManager.extra_shake_amplitude,
			backlash_shake_intensity * (0.85 + 0.15 * sin(Time.get_ticks_msec() / 80.0))
		)

	if hud != null:
		hud.update_backlash(backlash_vignette_intensity)

# ── Time Snap visuals ──

func _on_snap_activated() -> void:
	time_snap_desaturation = 1.0
	snap_frost_applied = true

func _on_snap_ended() -> void:
	time_snap_desaturation = 0.0
	snap_frost_applied = false

func _update_snap_visuals(delta: float) -> void:
	if time_snap_desaturation > 0.0:
		var snap_rate := fx_config.time_snap_decay_rate if fx_config != null else 4.0
		time_snap_desaturation = maxf(0.0, time_snap_desaturation - delta * snap_rate)
