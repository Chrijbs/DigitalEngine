class_name VisualDirector
extends RefCounted

var _canvas: Node2D

# ── Static config ──
@export var background_texture: Texture2D
var _background_texture: Texture2D
var _default_font: Font
var _play_margin_left := 0.0
var _play_margin_right := 0.0
var _play_margin_top := 0.0
var _play_margin_bottom := 0.0
var _vertical_slots := 6
var _death_wall_start_offset := 0.0
var _death_wall_contact_grace := 0.0
var _fever_text_color := Color.WHITE
var _fever_overlay_alpha := 0.0
var _fever_speed_line_count := 0
var _fever_speed_line_alpha := 0.0

# ── Manager / entity references ──
var _time_controller: TimeController
var _spawn_director: SpawnDirector
var _death_wall_controller: DeathWallController
var _fx_controller: FXController
var _player: Player


func configure(canvas: Node2D, time_ctrl: TimeController, spawn_dir: SpawnDirector, death_wall: DeathWallController, fx_ctrl: FXController, plyr: Player) -> void:
	_canvas = canvas
	_time_controller = time_ctrl
	_spawn_director = spawn_dir
	_death_wall_controller = death_wall
	_fx_controller = fx_ctrl
	_player = plyr
	if background_texture != null: _background_texture = background_texture


func draw_frame(fever_active: bool, time_throttle: float, survival_time: float) -> void:
	_draw_background(survival_time)
	_draw_time_overlay(fever_active, time_throttle, survival_time)
	_draw_play_area()
	_draw_formation_preview()
	_draw_death_wall()
	_draw_particles()
	_draw_shockwave()
	_draw_flash_effects()


# ── Drawing helpers ──

func _play_rect() -> Rect2:
	var size := _canvas.get_viewport_rect().size
	return Rect2(
		_play_margin_left,
		_play_margin_top,
		size.x - _play_margin_left - _play_margin_right,
		size.y - _play_margin_top - _play_margin_bottom
	)


func _slot_y(slot: int, play: Rect2) -> float:
	var t := (float(slot) + 0.5) / float(_vertical_slots)
	return lerpf(play.position.y, play.end.y, t)


# ── Background ──

func _draw_background(survival_time: float) -> void:
	var size := _canvas.get_viewport_rect().size
	if _background_texture != null:
		_canvas.draw_texture_rect(_background_texture, Rect2(Vector2.ZERO, size), true, Color(0.7, 0.75, 0.95, 1.0))
	else:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(0.022, 0.028, 0.043))

	var play := _play_rect()
	_canvas.draw_rect(Rect2(0.0, play.position.y - 34.0, size.x, play.size.y + 68.0), Color(0.04, 0.048, 0.065))

	var world_scale := 1.0
	if _time_controller != null:
		world_scale = _time_controller.get_world_scale()

	var speed_offset := fmod(survival_time * world_scale * 120.0, 180.0)
	for i in range(10):
		var x := size.x - fmod(speed_offset + float(i) * 180.0, size.x + 260.0)
		_canvas.draw_line(Vector2(x, play.position.y - 22.0), Vector2(x - 90.0, play.position.y - 22.0), Color(0.18, 0.28, 0.38, 0.3), 2.0)
		_canvas.draw_line(Vector2(x + 40.0, play.end.y + 22.0), Vector2(x - 50.0, play.end.y + 22.0), Color(0.18, 0.28, 0.38, 0.3), 2.0)

	for i in range(7):
		var y := lerpf(play.position.y, play.end.y, float(i) / 6.0)
		_canvas.draw_line(Vector2(play.position.x, y), Vector2(play.end.x, y), Color(0.16, 0.2, 0.26, 0.32), 1.0)


# ── Time overlay ──

func _draw_time_overlay(fever_active: bool, time_throttle: float, survival_time: float) -> void:
	var size := _canvas.get_viewport_rect().size
	if fever_active:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(_fever_text_color.r, _fever_text_color.g, _fever_text_color.b, _fever_overlay_alpha))
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 55.0)
		var border_alpha := 0.45 + 0.25 * pulse
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(_fever_text_color.r, _fever_text_color.g, _fever_text_color.b, border_alpha), false, 8.0)
		for i in range(_fever_speed_line_count):
			var y := fmod(float(i) * 42.0 + survival_time * 980.0, size.y + 160.0) - 80.0
			var x_offset := fmod(float(i) * 97.0 + survival_time * 680.0, size.x + 260.0)
			_canvas.draw_line(
				Vector2(size.x - x_offset + 180.0, y),
				Vector2(size.x - x_offset - 170.0, y + 34.0),
				Color(_fever_text_color.r, _fever_text_color.g, _fever_text_color.b, _fever_speed_line_alpha),
				3.0
			)
	if time_throttle > 0.02:
		var a := 0.12 * time_throttle
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.42, 0.08, a))
		for i in range(12):
			var y := fmod(float(i) * 70.0 + survival_time * 360.0 * time_throttle, size.y + 120.0) - 60.0
			_canvas.draw_line(Vector2(size.x, y), Vector2(0.0, y + 80.0), Color(1.0, 0.66, 0.2, 0.18 * time_throttle), 2.0)
	elif time_throttle < -0.02:
		var slow := -time_throttle
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.42, 1.0, 0.13 * slow))
		var play := _play_rect()
		for i in range(4):
			var inset := float(i) * 8.0
			_canvas.draw_rect(play.grow(inset), Color(0.28, 0.75, 1.0, 0.08 * slow), false, 1.0)


# ── Play area ──

func _draw_play_area() -> void:
	var play := _play_rect()
	_canvas.draw_rect(play, Color(0.08, 0.095, 0.12, 0.82))
	_canvas.draw_rect(Rect2(play.position, Vector2(play.size.x, 3.0)), Color(0.28, 0.38, 0.48, 0.75))
	_canvas.draw_rect(Rect2(Vector2(play.position.x, play.end.y - 3.0), Vector2(play.size.x, 3.0)), Color(0.28, 0.38, 0.48, 0.75))


# ── Formation preview ──

func _draw_formation_preview() -> void:
	if _spawn_director == null:
		return
	var pending_ships: Array = _spawn_director.pending_ships
	if pending_ships.is_empty():
		return
	var play := _play_rect()
	var min_y := play.end.y
	var max_y := play.position.y
	for ship in pending_ships:
		var sy := _slot_y(int(ship["slot"]), play)
		min_y = minf(min_y, sy)
		max_y = maxf(max_y, sy)
	var x := play.end.x - 5.0
	var col := Color(1.0, 0.7, 0.25, 0.35)
	_canvas.draw_line(Vector2(x, min_y - 18.0), Vector2(x, max_y + 18.0), col, 3.0)
	_canvas.draw_line(Vector2(x - 5.0, min_y - 18.0), Vector2(x + 2.0, min_y - 18.0), col, 2.0)
	_canvas.draw_line(Vector2(x - 5.0, max_y + 18.0), Vector2(x + 2.0, max_y + 18.0), col, 2.0)


# ── Death Wall ──

func _draw_death_wall() -> void:
	if _death_wall_controller == null:
		return
	var death_wall_x: float = _death_wall_controller.death_wall_x
	var death_wall_contact_time: float = _death_wall_controller.death_wall_contact_time
	var play := _play_rect()
	if death_wall_x <= play.position.x - _death_wall_start_offset + 2.0:
		return
	var pulse := sin(Time.get_ticks_msec() / 150.0)
	_canvas.draw_rect(Rect2(play.position.x, play.position.y, death_wall_x - play.position.x, play.size.y), Color(1.0, 0.15, 0.15, 0.14 + 0.04 * pulse))
	_canvas.draw_line(Vector2(death_wall_x, play.position.y), Vector2(death_wall_x, play.end.y), Color(1.0, 0.2, 0.2, 0.8), 5.0)
	_canvas.draw_line(Vector2(death_wall_x - 3.0, play.position.y), Vector2(death_wall_x - 3.0, play.end.y), Color(1.0, 0.4, 0.4, 0.35), 2.0)
	if death_wall_contact_time > 0.0:
		var player_pos := Vector2.ZERO
		if _player != null:
			player_pos = _player.position
		var pressure := clampf(death_wall_contact_time / _death_wall_contact_grace, 0.0, 1.0)
		var warning_y := player_pos.y - 42.0
		_canvas.draw_rect(Rect2(player_pos.x - 34.0, warning_y, 68.0 * pressure, 5.0), Color(1.0, 0.18, 0.12, 0.9))
		_canvas.draw_rect(Rect2(player_pos.x - 34.0, warning_y, 68.0, 5.0), Color(1.0, 0.55, 0.42, 0.45), false, 1.0)
	if _player != null and _player.position.x - death_wall_x < 180.0:
		_canvas.draw_string(_default_font, Vector2(death_wall_x + 12.0, play.get_center().y), "时间崩塌", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.25, 0.25, 0.9))


# ── Particles ──

func _draw_particles() -> void:
	if _fx_controller == null:
		return
	for p in _fx_controller.particles:
		var alpha := clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
		var base_color: Color = p["color"]
		var c := Color(base_color.r, base_color.g, base_color.b, base_color.a * alpha)
		_canvas.draw_circle(Vector2(p["pos"]), 3.0, c)


# ── Shockwave ──

func _draw_shockwave() -> void:
	if _fx_controller == null:
		return
	if not _fx_controller.shockwave_active:
		return
	var radius: float = _fx_controller.shockwave_radius
	var center: Vector2 = _fx_controller.shockwave_center
	var pulse_color := Color(0.25, 0.95, 1.0, 0.8 * (1.0 - radius / 1200.0))
	_canvas.draw_arc(center, radius, 0.0, TAU, 64, pulse_color, 4.0)
	_canvas.draw_arc(center, maxf(0.0, radius - 20.0), 0.0, TAU, 64, Color(pulse_color.r, pulse_color.g, pulse_color.b, pulse_color.a * 0.4), 2.0)


# ── Flash effects ──

func _draw_flash_effects() -> void:
	if _fx_controller == null:
		return
	var play := _play_rect()
	if _fx_controller.hit_flash_time > 0.0:
		var flash_alpha := 0.45 * (_fx_controller.hit_flash_time / 0.25)
		_canvas.draw_rect(play, Color(1.0, 0.1, 0.1, flash_alpha))
	if _fx_controller.rescue_flash_time > 0.0:
		var flash_alpha := 0.55 * (_fx_controller.rescue_flash_time / 0.45)
		_canvas.draw_rect(play, Color(0.2, 1.0, 0.4, flash_alpha))