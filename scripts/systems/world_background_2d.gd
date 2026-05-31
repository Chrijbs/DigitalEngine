class_name WorldBackground2D
extends Node2D

var config: Resource
var background_config: Resource
var run_state: Node
var time_mode: Node
var spawn: Node
var upgrade_system: Node
var _layer_offsets := {}
var _guide_offset := 0.0


func bind(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	background_config = config.world_background_config if config != null else null
	run_state = refs.get("run_state")
	time_mode = refs.get("time_mode")
	spawn = refs.get("spawn")
	upgrade_system = refs.get("upgrade_system")
	reset_scroll()


func reset_scroll() -> void:
	_layer_offsets.clear()
	_guide_offset = 0.0


func _process(delta: float) -> void:
	_update_scroll_offsets(delta)
	queue_redraw()


func _draw() -> void:
	if config == null:
		return
	var size := get_viewport_rect().size
	_draw_fallback(size)
	_draw_layers(size)
	_draw_reserved_ui_bands(size)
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
	var size := get_viewport_rect().size
	var play := _play_rect()
	var spacing := maxf(1.0, _background_float(&"background_streak_spacing", 180.0))
	var count := int(_background_float(&"background_streak_count", 10.0))
	for i in range(count):
		var x := size.x - fmod(_guide_offset + float(i) * spacing, size.x + 260.0)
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
	var size := get_viewport_rect().size
	if config != null and config.has_method("get_play_rect"):
		return config.get_play_rect(size)
	return Rect2(
		Vector2(config.play_margin_left, config.play_margin_top),
		Vector2(size.x - config.play_margin_left - config.play_margin_right, size.y - config.play_margin_top - config.play_margin_bottom)
	)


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
