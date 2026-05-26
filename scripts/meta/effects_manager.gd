extends Node

var noise := FastNoiseLite.new()
var noise_y := 0.0

# Shake state (from EffectsManager.shake() calls — hit stop, graze, etc.)
var shake_timer := 0.0
var shake_amplitude := 0.0
var shake_frequency := 20.0

# Extra shake fed from main.gd (_pulse / overdrive pressure / death wall)
var extra_shake_amplitude := 0.0

# Hit stop state
var hit_stop_timer := 0.0
var last_ticks_msec := 0.0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	noise.seed = randi()
	noise.frequency = 0.5
	noise.fractal_octaves = 2
	last_ticks_msec = float(Time.get_ticks_msec())

func _process(_delta: float) -> void:
	# Compute unscaled delta time using system ticks since get_process_delta_time() is scaled by Engine.time_scale (meaning it becomes 0 when time_scale = 0)
	var current_ticks := float(Time.get_ticks_msec())
	var real_delta := (current_ticks - last_ticks_msec) / 1000.0
	last_ticks_msec = current_ticks
	# Clamp real_delta to avoid spikes during frames drop or window dragging
	real_delta = minf(real_delta, 0.15)

	# 1. Update Hit Stop
	if hit_stop_timer > 0.0:
		hit_stop_timer -= real_delta
		if hit_stop_timer <= 0.0:
			Engine.time_scale = 1.0
			
	# 2. Update Screen Shake (combine EffectsManager's own shake + main's extra shake)
	var em_shake := 0.0
	if shake_timer > 0.0:
		shake_timer -= real_delta
		em_shake = shake_amplitude

	var _combined := em_shake + extra_shake_amplitude
	var cam := _get_or_create_camera()
	if cam != null:
		var shake_scale := 1.0
		var save_manager = get_node_or_null("/root/SaveManager")
		if save_manager != null:
			shake_scale = save_manager.screen_shake_scale

		var final_offset := Vector2.ZERO

		# Perlin noise shake (smooth, organic — for hit/graze)
		if em_shake > 0.0 and shake_scale > 0.0:
			noise_y += shake_frequency * real_delta * 100.0
			final_offset.x += noise.get_noise_2d(noise_y, 0.0) * em_shake * shake_scale
			final_offset.y += noise.get_noise_2d(0.0, noise_y) * em_shake * shake_scale

		# Random jitter shake (harsh, violent — for overdrive/death wall)
		if extra_shake_amplitude > 0.0 and shake_scale > 0.0:
			final_offset.x += randf_range(-extra_shake_amplitude, extra_shake_amplitude) * shake_scale
			final_offset.y += randf_range(-extra_shake_amplitude, extra_shake_amplitude) * shake_scale

		cam.offset = final_offset

	# Reset push-based shake amplitude after applying — if FXController stops calling update(), it naturally vanishes next frame
	extra_shake_amplitude = 0.0

func shake(duration: float, amplitude: float, frequency := 20.0) -> void:
	shake_timer = duration
	shake_amplitude = amplitude
	shake_frequency = frequency

func hit_stop(duration: float, time_scale := 0.0) -> void:
	# If there's already an active hit stop, choose the longer one
	hit_stop_timer = maxf(hit_stop_timer, duration)
	Engine.time_scale = time_scale

func _get_or_create_camera() -> Camera2D:
	if not is_inside_tree():
		return null
		
	var active_cam := get_viewport().get_camera_2d()
	if active_cam != null:
		return active_cam
		
	# If no camera is active, create one dynamically and center it
	var current_scene := get_tree().current_scene
	if current_scene != null:
		# Check if a dynamic camera was already added to the current scene
		var existing_cam = current_scene.get_node_or_null("DynamicCamera2D")
		if existing_cam is Camera2D:
			return existing_cam
			
		var new_cam := Camera2D.new()
		new_cam.name = "DynamicCamera2D"
		current_scene.add_child(new_cam)
		var viewport_size := get_viewport().get_visible_rect().size
		new_cam.position = viewport_size * 0.5
		new_cam.make_current()
		return new_cam
		
	return null

func reset_effects() -> void:
	hit_stop_timer = 0.0
	shake_timer = 0.0
	extra_shake_amplitude = 0.0
	Engine.time_scale = 1.0
	var cam := _get_or_create_camera()
	if cam != null:
		cam.offset = Vector2.ZERO
