class_name WorldBackground2D
extends Node2D

var config: Resource
var background_config: Resource
var run_state: Node
var run_loop: Node
var time_mode: Node
var spawn: Node
var upgrade_system: Node
var _layer_offsets := {}
var _guide_offset := 0.0
var _starfield_offset := 0.0
var _cloud_dark_offset := 0.0
var _cloud_light_offset := 0.0


func bind(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	background_config = config.world_background_config if config != null else null
	run_state = refs.get("run_state")
	run_loop = refs.get("run_loop")
	time_mode = refs.get("time_mode")
	spawn = refs.get("spawn")
	upgrade_system = refs.get("upgrade_system")
	reset_scroll()


func set_background_config(p_background_config: Resource) -> void:
	var next_config := p_background_config
	if next_config == null and config != null:
		next_config = config.world_background_config
	if next_config == background_config:
		return
	background_config = next_config
	reset_scroll()
	queue_redraw()


func reset_scroll() -> void:
	_layer_offsets.clear()
	_guide_offset = 0.0
	_starfield_offset = 0.0
	_cloud_dark_offset = 0.0
	_cloud_light_offset = 0.0


func _process(delta: float) -> void:
	_update_scroll_offsets(delta)
	queue_redraw()


func _draw() -> void:
	if config == null:
		return
	var viewport_size := get_viewport_rect().size
	_draw_fallback(viewport_size)
	_draw_starfield(viewport_size)
	_draw_layers(viewport_size)
	_draw_cloud_band(viewport_size)
	_draw_reserved_ui_bands(viewport_size)
	if _background_bool(&"draw_play_area_guides", true):
		_draw_play_area_guides()
	_draw_formation_preview()


func _draw_fallback(size: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), _background_color(&"background_fill_color", Color(0.08, 0.09, 0.13, 1.0)))


func _draw_reserved_ui_bands(size: Vector2) -> void:
	if not _background_bool(&"draw_reserved_ui_bands", true):
		return
	var play := _play_rect()
	var band_color := _background_color(&"reserved_ui_band_color", Color(0.025, 0.027, 0.04, 1.0))
	if play.position.y > 0.0:
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, play.position.y)), band_color)
	if play.end.y < size.y:
		draw_rect(Rect2(Vector2(0.0, play.end.y), Vector2(size.x, size.y - play.end.y)), band_color)
	if play.position.x > 0.0:
		draw_rect(Rect2(Vector2.ZERO, Vector2(play.position.x, size.y)), band_color)
	if play.end.x < size.x:
		draw_rect(Rect2(Vector2(play.end.x, 0.0), Vector2(size.x - play.end.x, size.y)), band_color)
	var border_width := _background_float(&"reserved_ui_band_border_width", 2.0)
	if border_width <= 0.0:
		return
	var border_color := _background_color(&"reserved_ui_band_border_color", Color(0.2, 0.36, 0.62, 0.35))
	if play.position.y > 0.0:
		draw_line(Vector2(play.position.x, play.position.y), Vector2(play.end.x, play.position.y), border_color, border_width)
	if play.end.y < size.y:
		draw_line(Vector2(play.position.x, play.end.y), Vector2(play.end.x, play.end.y), border_color, border_width)


func _update_scroll_offsets(delta: float) -> void:
	if background_config == null or not _should_advance_scroll():
		return
	var world_scale: float = time_mode.get_world_scale() if time_mode != null else 1.0
	var guide_speed := _background_float(&"background_streak_speed", 120.0)
	var spacing := maxf(1.0, _background_float(&"background_streak_spacing", 180.0))
	_guide_offset = fposmod(_guide_offset + delta * world_scale * guide_speed, spacing)
	_starfield_offset += delta * world_scale * _background_float(&"starfield_scroll_speed", 12.0)
	var fallback_cloud_speed := _background_float(&"cloud_scroll_speed", 44.0)
	_cloud_dark_offset += delta * world_scale * _background_float(&"cloud_dark_scroll_speed", fallback_cloud_speed * 0.72)
	_cloud_light_offset += delta * world_scale * _background_float(&"cloud_light_scroll_speed", fallback_cloud_speed * 1.12)
	for layer in _background_layers():
		if layer == null:
			continue
		var key := _layer_key(layer)
		var speed := float(layer.get("scroll_speed")) * world_scale * float(layer.get("world_scale_multiplier"))
		_layer_offsets[key] = float(_layer_offsets.get(key, 0.0)) + delta * speed


func _draw_layers(size: Vector2) -> void:
	if background_config == null:
		return
	for layer in _background_layers():
		_draw_layer(layer, size)


func _draw_starfield(size: Vector2) -> void:
	var texture: Texture2D = _background_property(&"starfield_texture", null) as Texture2D
	if texture == null:
		return
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var configured_scale := _background_vector2(&"starfield_scale", Vector2.ONE)
	var layer_scale := Vector2(maxf(0.001, configured_scale.x), maxf(0.001, configured_scale.y))
	var draw_size := texture_size * layer_scale
	if _background_bool(&"starfield_fit_height_to_viewport", true):
		var fit := size.y / texture_size.y
		draw_size = Vector2(texture_size.x * fit * layer_scale.x, size.y * layer_scale.y)
	if draw_size.x <= 0.0 or draw_size.y <= 0.0:
		return
	var tint := _background_color(&"starfield_tint", Color.WHITE)
	var opacity := _background_float(&"starfield_opacity", 1.0)
	var color := Color(tint.r, tint.g, tint.b, tint.a * opacity)
	var offset := fposmod(_starfield_offset, draw_size.x)
	var y := (size.y - draw_size.y) * 0.5
	var x := -offset
	while x > -draw_size.x:
		x -= draw_size.x
	while x < size.x + draw_size.x:
		draw_texture_rect(texture, Rect2(Vector2(x, y), draw_size), false, color)
		x += draw_size.x


func _draw_cloud_band(size: Vector2) -> void:
	if not _background_bool(&"cloud_band_enabled", false):
		return
	var rects := _cloud_source_rects()
	if rects.is_empty():
		return
	var dark_scroll := _cloud_dark_offset + _background_float(&"cloud_dark_phase_offset", 0.0)
	var light_scroll := _cloud_light_offset + _background_float(&"cloud_light_phase_offset", 0.0)
	var dark_seed_offset := int(_background_float(&"cloud_dark_seed_offset", 0.0))
	var light_seed_offset := int(_background_float(&"cloud_light_seed_offset", 0.0))
	var dark_patches := _cloud_patches(size, rects, dark_scroll, dark_seed_offset)
	var light_patches := _cloud_patches(size, rects, light_scroll, light_seed_offset)
	_draw_cloud_layer(_background_property(&"cloud_dark_texture", null) as Texture2D, dark_patches, false)
	_draw_cloud_layer(_background_property(&"cloud_light_texture", null) as Texture2D, light_patches, true)


func _cloud_source_rects() -> Array[Rect2]:
	var value = _background_property(&"cloud_source_rects", [])
	var rects: Array[Rect2] = []
	if value is Array:
		for item in value:
			if item is Rect2 and item.size.x > 0.0 and item.size.y > 0.0:
				rects.append(item)
	return rects


func _cloud_patches(size: Vector2, rects: Array[Rect2], scroll_offset: float, seed_offset: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(_background_float(&"cloud_seed", 4817.0)) + seed_offset
	var patch_count := maxi(1, int(_background_float(&"cloud_patch_count", 14.0)))
	var spacing := maxf(16.0, _background_float(&"cloud_spacing", 260.0))
	var x_jitter := maxf(0.0, _background_float(&"cloud_x_jitter", 92.0))
	var y_jitter := maxf(0.0, _background_float(&"cloud_y_jitter", 34.0))
	var scale_range := _background_vector2(&"cloud_scale_range", Vector2(0.72, 1.05))
	var min_scale := maxf(0.01, minf(scale_range.x, scale_range.y))
	var max_scale := maxf(min_scale, maxf(scale_range.x, scale_range.y))
	var total_width := maxf(size.x + spacing * 2.0, spacing * float(patch_count))
	var patches: Array[Dictionary] = []
	for i in range(patch_count):
		var src := rects[rng.randi_range(0, rects.size() - 1)]
		var patch_scale := rng.randf_range(min_scale, max_scale)
		var draw_size := src.size * patch_scale
		var raw_x := float(i) * spacing + rng.randf_range(-x_jitter, x_jitter)
		var x := fposmod(raw_x - scroll_offset, total_width) - draw_size.x * 0.55
		var y := size.y - draw_size.y + _background_float(&"cloud_bottom_offset", -18.0) + rng.randf_range(-y_jitter, y_jitter)
		patches.append({
			"src": src,
			"position": Vector2(x, y),
			"scale": patch_scale,
		})
	return patches


func _draw_cloud_layer(texture: Texture2D, patches: Array[Dictionary], is_light: bool) -> void:
	if texture == null:
		return
	var tint_property := &"cloud_light_tint" if is_light else &"cloud_dark_tint"
	var opacity_property := &"cloud_light_opacity" if is_light else &"cloud_dark_opacity"
	var tint := _background_color(tint_property, Color.WHITE)
	var opacity := _background_float(opacity_property, 1.0)
	var y_offset := _background_float(&"cloud_light_vertical_offset", -16.0) if is_light else _background_float(&"cloud_dark_vertical_offset", 0.0)
	var scale_offset := _background_float(&"cloud_light_scale_offset", -0.02) if is_light else _background_float(&"cloud_dark_scale_offset", 0.0)
	var color := Color(tint.r, tint.g, tint.b, tint.a * opacity)
	for patch in patches:
		var src: Rect2 = patch["src"]
		var patch_position: Vector2 = patch["position"]
		var patch_scale := maxf(0.01, float(patch["scale"]) + scale_offset)
		var draw_size := src.size * patch_scale
		draw_texture_rect_region(texture, Rect2(patch_position + Vector2(0.0, y_offset), draw_size), src, color)


func _draw_layer(layer: Resource, size: Vector2) -> void:
	if layer == null or not bool(layer.get("visible")):
		return
	var texture: Texture2D = layer.get("texture")
	if texture == null:
		return
	var texture_size: Vector2 = texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var configured_scale: Vector2 = layer.get("scale")
	var layer_scale := Vector2(maxf(0.001, configured_scale.x), maxf(0.001, configured_scale.y))
	var draw_size: Vector2 = texture_size * layer_scale
	if bool(layer.get("fit_height_to_viewport")):
		var fit: float = size.y / texture_size.y
		draw_size = Vector2(texture_size.x * fit * layer_scale.x, size.y * layer_scale.y)
	if draw_size.x <= 0.0 or draw_size.y <= 0.0:
		return
	var tint: Color = layer.get("tint")
	var opacity := float(layer.get("opacity"))
	var color := Color(tint.r, tint.g, tint.b, tint.a * opacity)
	var y: float = (size.y - draw_size.y) * 0.5 + float(layer.get("vertical_offset"))
	if not bool(layer.get("wrap_x")):
		draw_texture_rect(texture, Rect2(Vector2(0.0, y), draw_size), false, color)
		return
	var offset := fposmod(float(_layer_offsets.get(_layer_key(layer), 0.0)), draw_size.x)
	var x := -offset
	while x > -draw_size.x:
		x -= draw_size.x
	while x < size.x + draw_size.x:
		draw_texture_rect(texture, Rect2(Vector2(x, y), draw_size), false, color)
		x += draw_size.x


func _draw_play_area_guides() -> void:
	var viewport_size := get_viewport_rect().size
	var play := _play_rect()
	var spacing := maxf(1.0, _background_float(&"background_streak_spacing", 180.0))
	var count := int(_background_float(&"background_streak_count", 10.0))
	for i in range(count):
		var x := viewport_size.x - fmod(_guide_offset + float(i) * spacing, viewport_size.x + 260.0)
		var streak_color := _background_color(&"background_streak_color", Color(0.18, 0.28, 0.38, 0.3))
		draw_line(Vector2(x, play.position.y - 22.0), Vector2(x - 90.0, play.position.y - 22.0), streak_color, 2.0)
		draw_line(Vector2(x + 40.0, play.end.y + 22.0), Vector2(x - 50.0, play.end.y + 22.0), streak_color, 2.0)
	for i in range(7):
		var y := lerpf(play.position.y, play.end.y, float(i) / 6.0)
		draw_line(Vector2(play.position.x, y), Vector2(play.end.x, y), _background_color(&"lane_line_color", Color(0.16, 0.2, 0.26, 0.32)), 1.0)


func _draw_formation_preview() -> void:
	if spawn == null or not ("pending" in spawn):
		return
	var pending: Array = spawn.pending
	if pending.is_empty():
		return
	var play := _play_rect()
	var min_y := play.end.y
	var max_y := play.position.y
	for entry in pending:
		var preview_value = entry.get("preview_y")
		var sy := play.get_center().y
		if preview_value != null:
			sy = float(preview_value)
		else:
			var position_value = entry.get("position")
			if position_value is Vector2:
				sy = position_value.y
		min_y = minf(min_y, sy)
		max_y = maxf(max_y, sy)
	var x := play.end.x - 5.0
	var col := _background_color(&"formation_preview_color", Color(1.0, 0.7, 0.25, 0.35))
	draw_line(Vector2(x, min_y - 18.0), Vector2(x, max_y + 18.0), col, 3.0)
	draw_line(Vector2(x - 5.0, min_y - 18.0), Vector2(x + 2.0, min_y - 18.0), col, 2.0)
	draw_line(Vector2(x - 5.0, max_y + 18.0), Vector2(x + 2.0, max_y + 18.0), col, 2.0)


func _play_rect() -> Rect2:
	var viewport_size := get_viewport_rect().size
	if config != null and config.has_method("get_play_rect"):
		return config.get_play_rect(viewport_size)
	return Rect2(Vector2.ZERO, viewport_size)


func _background_layers() -> Array:
	if background_config == null:
		return []
	var layers: Array = background_config.layers.duplicate()
	layers.sort_custom(func(a: Resource, b: Resource) -> bool:
		return int(a.get("draw_order")) < int(b.get("draw_order"))
	)
	return layers


func _layer_key(layer: Resource) -> String:
	var id_value = layer.get("id")
	if id_value != null and StringName(id_value) != &"":
		return String(id_value)
	return str(layer.get_instance_id())


func _should_advance_scroll() -> bool:
	if run_loop != null and run_loop.has_method("is_world_motion_locked") and run_loop.is_world_motion_locked():
		return false
	if upgrade_system != null and "waiting_for_choice" in upgrade_system and upgrade_system.waiting_for_choice:
		return false
	if run_state == null:
		return true
	if run_state.has_method("is_time_advancing"):
		return run_state.is_time_advancing()
	return bool(run_state.get("run_active"))


func _background_color(property: StringName, fallback: Color) -> Color:
	if background_config != null:
		var value = background_config.get(property)
		if value is Color:
			return value
	return fallback


func _background_float(property: StringName, fallback: float) -> float:
	if background_config != null:
		var value = background_config.get(property)
		if value != null:
			return float(value)
	return fallback


func _background_bool(property: StringName, fallback: bool) -> bool:
	if background_config != null:
		var value = background_config.get(property)
		if value != null:
			return bool(value)
	return fallback


func _background_vector2(property: StringName, fallback: Vector2) -> Vector2:
	if background_config != null:
		var value = background_config.get(property)
		if value is Vector2:
			return value
	return fallback


func _background_property(property: StringName, fallback: Variant = null) -> Variant:
	if background_config != null:
		var value = background_config.get(property)
		if value != null:
			return value
	return fallback
