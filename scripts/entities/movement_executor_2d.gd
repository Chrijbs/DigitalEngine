class_name MovementExecutor2D
extends RefCounted


func update(actor: Node2D, movement: Resource, delta: float, scroll_speed: float, normal_scroll_speed: float, player_pos: Vector2, play_rect: Rect2) -> void:
	var speed_factor: float = movement.speed_factor if movement != null else 1.0
	var actor_scroll_speed := normal_scroll_speed if movement != null and movement.time_locked else scroll_speed
	var tracking_scale := scroll_speed / maxf(1.0, normal_scroll_speed)
	if movement == null:
		actor.position.x -= actor_scroll_speed * delta
		return
	match movement.kind:
		1:
			_update_sine(actor, movement, delta, actor_scroll_speed, speed_factor)
		2:
			_update_rush(actor, movement, delta, actor_scroll_speed, speed_factor, tracking_scale)
		3:
			_update_missile(actor, movement, delta, actor_scroll_speed, player_pos, tracking_scale)
		4:
			_update_laser(actor, delta, actor_scroll_speed, speed_factor, play_rect)
		5:
			actor.position.x -= actor_scroll_speed * speed_factor * delta
		6:
			actor.position.x -= actor_scroll_speed * speed_factor * delta
			actor.position.y += actor_scroll_speed * speed_factor * delta
		7:
			actor.position.x += actor_scroll_speed * speed_factor * delta
			actor.position.y = move_toward(actor.position.y, player_pos.y, movement.track_speed * tracking_scale * delta)
		8:
			if actor.position.x > player_pos.x - movement.track_activation_threshold:
				actor.position.y = move_toward(actor.position.y, player_pos.y, movement.track_speed * tracking_scale * delta)
			actor.position.x -= actor_scroll_speed * speed_factor * delta
		9:
			var mirror_target_y := 2.0 * play_rect.get_center().y - player_pos.y
			actor.position.y = move_toward(actor.position.y, mirror_target_y, movement.track_speed * tracking_scale * delta)
			actor.position.x += actor_scroll_speed * speed_factor * delta
		_:
			actor.position.x -= actor_scroll_speed * speed_factor * delta


func _update_sine(actor: Node2D, movement: Resource, delta: float, actor_scroll_speed: float, speed_factor: float) -> void:
	actor.position.x -= actor_scroll_speed * speed_factor * delta
	actor.position.y = actor.base_position.y + sin(actor.elapsed * movement.sine_frequency + actor.base_position.x * 0.015) * movement.sine_amplitude


func _update_rush(actor: Node2D, movement: Resource, delta: float, actor_scroll_speed: float, speed_factor: float, tracking_scale: float) -> void:
	if actor._rush_timer > 0.0:
		actor._rush_timer -= delta * tracking_scale
	var active_speed: float = speed_factor if actor._rush_timer > 0.0 else movement.rush_speed_factor
	actor.position.x -= actor_scroll_speed * active_speed * delta


func _update_missile(actor: Node2D, movement: Resource, delta: float, scroll_speed: float, player_pos: Vector2, tracking_scale: float) -> void:
	if actor._track_timer > 0.0:
		actor._track_timer -= delta * tracking_scale
		actor.position.y = move_toward(actor.position.y, player_pos.y, movement.track_speed * tracking_scale * delta)
		if actor._track_timer <= 0.0:
			actor.lock_current_y()
	elif actor._lock_timer > 0.0:
		actor._lock_timer -= delta * tracking_scale
		actor.position.y = actor.get_locked_y()
	else:
		actor.position.y = actor.get_locked_y()
		actor.position.x -= scroll_speed * movement.rush_speed_factor * delta


func _update_laser(actor: Node2D, delta: float, actor_scroll_speed: float, speed_factor: float, play_rect: Rect2) -> void:
	if is_zero_approx(actor._sweep_dir):
		actor._sweep_dir = 1.0 if actor.position.y < play_rect.get_center().y else -1.0
	actor.position.y += actor_scroll_speed * speed_factor * actor._sweep_dir * delta
