extends SceneTree

const MAIN_SCENE_PATH := "res://scenes/main/main_2d.tscn"
const SCREEN_EFFECTS_SCENE_PATH := "res://scenes/ui/screen_effects_2d.tscn"
const HUB_FACILITY_FOCUS_SCENE_PATH := "res://scenes/ui/hub_facility_focus_effect_2d.tscn"
const FEEDBACK_CONFIG_PATH := "res://data/config/feedback_visual_default.tres"
const EFFECT_SCENES := {
	"collect": "res://scenes/effects/particles_collect.tscn",
	"explosion": "res://scenes/effects/particles_explosion.tscn",
	"graze": "res://scenes/effects/particles_graze.tscn",
	"left_spawn": "res://scenes/effects/left_spawn_telegraph_2d.tscn",
}

var _failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var feedback_config := load(FEEDBACK_CONFIG_PATH) as Resource
	_assert(feedback_config != null, "feedback visual config should load")
	if _failed:
		return
	_validate_feedback_config(feedback_config)
	if _failed:
		return

	_validate_screen_effect_scene()
	if _failed:
		return
	_validate_hub_facility_focus_scene()
	if _failed:
		return

	_validate_effect_scenes()
	if _failed:
		return

	await _validate_feedback_runtime_calls(feedback_config)
	if _failed:
		return

	_validate_main_feedback_wiring()
	if _failed:
		return

	print("Feedback entrypoint validation passed.")
	quit(0)


func _validate_feedback_config(config: Resource) -> void:
	for property in [&"hit_flash_color", &"burst_flash_color", &"snap_flash_color", &"rewind_flash_color", &"fever_flash_color"]:
		var color: Color = config.get(property)
		_assert(color.a > 0.0 and color.a <= 0.85, "feedback flash '%s' should remain semi-transparent" % String(property))
	for property in [&"hit_flash_duration", &"burst_flash_duration", &"snap_flash_duration", &"run_end_sequence_duration"]:
		_assert(float(config.get(property)) > 0.0, "feedback duration '%s' should be positive" % String(property))
	for property in [
		&"hit_ring_color",
		&"overdrive_break_ring_color",
		&"rewind_sweep_color",
		&"burst_sweep_color",
		&"snap_sweep_color",
		&"fever_sweep_color",
		&"burst_shatter_streak_color",
		&"shockwave_streak_color",
	]:
		var color: Color = config.get(property)
		_assert(color.a > 0.0 and color.a <= 1.0, "feedback color '%s' should have visible alpha" % String(property))
	for property in [
		&"hit_ring_duration",
		&"hit_ring_width",
		&"overdrive_break_ring_duration",
		&"rewind_sweep_duration",
		&"burst_sweep_duration",
		&"snap_sweep_duration",
		&"fever_sweep_duration",
		&"explosion_ring_duration",
		&"burst_shatter_particle_lifetime",
		&"collect_ring_duration",
		&"graze_ring_duration",
		&"shockwave_ring_duration",
		&"streak_move_speed",
	]:
		_assert(float(config.get(property)) > 0.0, "feedback shape value '%s' should be positive" % String(property))
	for property in [
		&"screen_sweep_line_count",
		&"explosion_streak_count",
		&"burst_shatter_streak_count",
		&"collect_streak_count",
		&"graze_slow_particle_amount",
		&"graze_fast_particle_amount",
		&"shockwave_streak_count",
	]:
		_assert(int(config.get(property)) > 0, "feedback count '%s' should be positive" % String(property))
	_assert(float(config.get(&"run_end_time_scale")) > 0.0 and float(config.get(&"run_end_time_scale")) < 1.0, "run-end time scale should create slow motion")
	_assert(float(config.get(&"world_pixel_transparent_luma_softness")) > 0.0, "world pixel transparent softness should be positive")


func _validate_screen_effect_scene() -> void:
	var packed := load(SCREEN_EFFECTS_SCENE_PATH) as PackedScene
	_assert(packed != null, "screen effects scene should load")
	if _failed:
		return
	var screen_effects := packed.instantiate()
	_assert(screen_effects != null, "screen effects scene should instantiate")
	if _failed:
		return
	for node_path in ["PixelizeLayer", "SnapLayer", "BacklashLayer", "TimeModeOverlayLayer", "ScreenFlashLayer", "RunEndDesaturateLayer"]:
		var rect := screen_effects.get_node_or_null(node_path) as ColorRect
		_assert(rect != null, "screen effects should include %s" % node_path)
	for property in [&"pixelize_material", &"snap_material", &"backlash_material"]:
		_assert(screen_effects.get(property) != null, "screen effects should expose %s" % String(property))
	var flash_rect := screen_effects.get_node_or_null("ScreenFlashLayer") as ColorRect
	_assert(flash_rect != null and flash_rect.mouse_filter == Control.MOUSE_FILTER_IGNORE, "screen flash should not block UI input")
	screen_effects.free()


func _validate_hub_facility_focus_scene() -> void:
	var packed := load(HUB_FACILITY_FOCUS_SCENE_PATH) as PackedScene
	_assert(packed != null, "hub facility focus effect scene should load")
	if _failed:
		return
	var focus_effect := packed.instantiate()
	_assert(focus_effect != null, "hub facility focus effect scene should instantiate")
	if _failed:
		return
	_assert(focus_effect.get(&"desaturate_material") != null, "hub facility focus should desaturate the world")
	_assert(focus_effect.get(&"foreground_desaturate_material") != null, "hub facility focus should desaturate the foreground player copy")
	var focus_sprite := focus_effect.get_node_or_null("FocusSprite") as Sprite2D
	var player_sprite := focus_effect.get_node_or_null("PlayerFocusSprite") as Sprite2D
	_assert(focus_sprite != null, "hub facility focus should include the facility sprite copy")
	_assert(player_sprite != null, "hub facility focus should include the player sprite copy")
	_assert(focus_effect.get(&"foreground_sprite_z_index") > focus_effect.get(&"focus_sprite_z_index"), "player focus copy should render above facility focus copy")
	focus_effect.free()


func _validate_effect_scenes() -> void:
	for key in EFFECT_SCENES.keys():
		var packed := load(String(EFFECT_SCENES[key])) as PackedScene
		_assert(packed != null, "effect scene '%s' should load" % key)
		if _failed:
			return
		var instance := packed.instantiate()
		_assert(instance != null, "effect scene '%s' should instantiate" % key)
		if key in ["collect", "explosion", "graze"]:
			_assert(instance is CPUParticles2D, "effect scene '%s' should be CPUParticles2D" % key)
		instance.free()


func _validate_feedback_runtime_calls(feedback_config: Resource) -> void:
	var config := load("res://data/config/game_config_2d.tres") as Resource
	_assert(config != null, "game config should load for feedback runtime smoke")
	if _failed:
		return
	if config != null:
		config.set(&"feedback_visual_config", feedback_config)
	var feedback := FeedbackSystem2D.new()
	root.add_child(feedback)
	feedback.configure(config, {})
	feedback.hit(Vector2(320.0, 240.0))
	feedback.rewind()
	feedback.burst()
	feedback.snap()
	feedback.skill_denied(Vector2(340.0, 240.0))
	feedback.fever()
	feedback.fast_overdrive_forced_recovery()
	feedback.spawn_collect(Vector2(360.0, 240.0), &"coin")
	feedback.spawn_collect(Vector2(380.0, 240.0), &"boost_gate")
	feedback.spawn_graze(Vector2(400.0, 240.0), true)
	feedback.spawn_graze(Vector2(420.0, 240.0), false)
	feedback.spawn_death_wall_particle(Vector2(440.0, 240.0), Vector2(260.0, 0.0), Color(1, 0.2, 0.2, 1), 0.1)
	feedback.spawn_burst_shatter(Vector2(460.0, 240.0))
	feedback.spawn_explosion(Vector2(480.0, 240.0), Color(0.6, 0.9, 1.0, 1.0), 2, 2.0)
	feedback.trigger_shockwave(Vector2(500.0, 240.0))
	await process_frame
	_assert(feedback.rings.size() > 0, "feedback runtime smoke should create rings")
	_assert(feedback.streaks.size() > 0, "feedback runtime smoke should create streaks")
	feedback.queue_free()


func _validate_main_feedback_wiring() -> void:
	var packed := load(MAIN_SCENE_PATH) as PackedScene
	_assert(packed != null, "main scene should load")
	if _failed:
		return
	var game := packed.instantiate()
	_assert(game != null, "main scene should instantiate")
	if _failed:
		return
	var feedback := game.get_node_or_null("WorldPixelLayer/SubViewport/FeedbackSystem")
	var screen_effects := game.get_node_or_null("ScreenEffects")
	_assert(feedback != null, "main scene should include FeedbackSystem")
	_assert(screen_effects != null, "main scene should include ScreenEffects")
	if feedback != null:
		_assert(feedback.get(&"particles_collect_scene") != null, "FeedbackSystem should wire collect particles")
		_assert(feedback.get(&"particles_explosion_scene") != null, "FeedbackSystem should wire explosion particles")
		_assert(feedback.get(&"particles_graze_scene") != null, "FeedbackSystem should wire graze particles")
	game.free()


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error(message)
	quit(1)
