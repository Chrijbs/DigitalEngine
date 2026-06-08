class_name BaseHubWorldFeedback2D
extends Node

signal return_loot_collected(payload: Dictionary)

var config: BaseHubConfig2D
var progression: ProgressionRepository2D
var catalog: ContentCatalog2D
var root: Node

var collector_hold_bar: ProgressBar
var collector_status_label: Label
var fx_layer: Node2D
var core_progress_bar: ProgressBar
var core_level_label: Label
var core_status_label: Label
var hangar_platform: Node2D
var hangar_ship_preview: Sprite2D

var _collector_hold_progress := 0.0
var _collector_hold_elapsed := 0.0
var _collector_emit_accumulator := 0.0
var _collector_emit_index := 0
var _ground_tokens: Array[Dictionary] = []
var _collector_tokens: Array[Dictionary] = []
var _mission_feedback_started := false
var _mission_ground_tokens_pending := 0
var _hangar_base_position := Vector2.ZERO
var _hangar_slot_positions: Array[Vector2] = []
var _hangar_selected_index := 0


func configure(p_root: Node, p_progression: ProgressionRepository2D, p_config: BaseHubConfig2D, p_catalog: ContentCatalog2D) -> void:
	root = p_root
	progression = p_progression
	config = p_config
	catalog = p_catalog
	collector_hold_bar = root.get_node_or_null("Interactables/Collector/HoldBar") as ProgressBar
	collector_status_label = root.get_node_or_null("Interactables/Collector/StatusLabel") as Label
	fx_layer = root.get_node_or_null("FXLayer") as Node2D
	core_progress_bar = root.get_node_or_null("WorldDisplays/BaseCore/CoreProgress") as ProgressBar
	core_level_label = root.get_node_or_null("WorldDisplays/BaseCore/LevelLabel") as Label
	core_status_label = root.get_node_or_null("WorldDisplays/BaseCore/StatusLabel") as Label
	hangar_platform = root.get_node_or_null("Interactables/Hangar/HangarRig/Platform") as Node2D
	hangar_ship_preview = root.get_node_or_null("Interactables/Hangar/HangarRig/Platform/ShipPreview") as Sprite2D
	if hangar_platform != null:
		_hangar_base_position = hangar_platform.position
		_hangar_slot_positions = _hangar_marker_positions()
	update_hangar_preview()
	refresh()


func update_collector(delta: float, active_terminal: Control, focused: BaseHubInteractable2D, player: Node) -> bool:
	if active_terminal != null or focused == null or focused.action() != "collector":
		return _decay_collector_hold(delta)
	var pending := _pending_return_loot()
	if not bool(pending.get("claimable", false)):
		return _decay_collector_hold(delta)
	if Input.is_physical_key_pressed(KEY_SPACE):
		var hold_seconds := maxf(0.05, _feedback_float(&"collector_hold_seconds", 3.0))
		var starting_stream := _collector_hold_elapsed <= 0.0 and _collector_emit_accumulator <= 0.0
		_collector_hold_elapsed = minf(hold_seconds, _collector_hold_elapsed + delta)
		_collector_hold_progress = _ease_hold_progress(_collector_hold_elapsed / hold_seconds)
		if starting_stream:
			_spawn_collector_return_token(pending, player, focused)
		_emit_collector_return_stream(pending, delta, player, focused)
		if _collector_hold_elapsed >= hold_seconds:
			_finish_return_loot_collection()
			refresh()
			return true
	else:
		_decay_collector_hold(delta)
	refresh_collector()
	return false


func reset_collector() -> void:
	_collector_hold_progress = 0.0
	_collector_hold_elapsed = 0.0
	_collector_emit_accumulator = 0.0
	refresh_collector()


func refresh() -> void:
	refresh_collector()
	refresh_core()


func update_hangar_preview() -> void:
	if hangar_ship_preview == null:
		return
	var variant := progression.get_selected_player_variant() if progression != null and progression.has_method("get_selected_player_variant") else null
	var visual_config := _resource_property(variant, &"visual_config", null) as Resource
	var texture := _resource_property(visual_config, &"idle_texture", null) as Texture2D
	if texture != null:
		hangar_ship_preview.texture = texture
	_move_hangar_platform_to_selected()


func debug_spawn_mission_reward_tokens(player: Node, coin_amount: int) -> void:
	if coin_amount <= 0:
		return
	var texture := _visual_texture(&"coin_token_texture")
	if texture == null:
		return
	var board: Node2D = null
	if root != null:
		board = root.get_node_or_null("Interactables/MissionBoard") as Node2D
	var origin := board.global_position if board != null else _player_position(player)
	var count := clampi(_feedback_int(&"mission_token_count", 12), 1, max(1, coin_amount))
	var base_value := int(floor(float(coin_amount) / float(count)))
	var remainder := coin_amount % count
	for i in range(count):
		var value := base_value + (1 if i < remainder else 0)
		_spawn_ground_reward_token(origin, value, player, i, &"debug")


func debug_spawn_collector_tokens(player: Node, kind: StringName, count: int) -> void:
	if count <= 0:
		return
	var collector := _collector_node()
	var target := collector.global_position if collector != null else _collector_absorb_target(null)
	for i in range(count):
		var use_material := kind == &"cargo" or kind == &"rare_cargo"
		var use_rare := kind == &"rare_cargo" or (kind == &"cargo" and i % 4 == 3)
		var color := _visual_color(&"collector_coin_color", Color(1.0, 0.76, 0.24, 1.0))
		if use_rare:
			color = _visual_color(&"collector_rare_material_color", Color(0.82, 0.74, 1.0, 1.0))
		elif use_material:
			color = _visual_color(&"collector_material_color", Color(0.34, 0.72, 1.0, 1.0))
		var texture := _collector_token_texture(use_material, use_rare)
		var token_scale := _visual_vector2(&"cargo_token_sprite_scale", Vector2(0.42, 0.42)) if use_material else _visual_vector2(&"hub_token_sprite_scale", Vector2(0.18, 0.18))
		_spawn_collector_gravity_token(_collector_cargo_origin(player), target, texture, color, token_scale, i)


func debug_clear_fx() -> void:
	_ground_tokens.clear()
	_collector_tokens.clear()
	_mission_ground_tokens_pending = 0
	if fx_layer == null:
		return
	for child in fx_layer.get_children():
		child.queue_free()


func try_claim_mission_feedback(_focused: BaseHubInteractable2D, player: Node) -> bool:
	return start_pending_mission_reward_feedback(player)


func start_pending_mission_reward_feedback(player: Node) -> bool:
	if progression == null or not progression.has_method("get_pending_mission_reward_feedback_state"):
		return false
	var pending: Dictionary = progression.get_pending_mission_reward_feedback_state()
	if not bool(pending.get("claimable", false)):
		return false
	if _mission_feedback_started:
		return false
	_mission_feedback_started = true
	var reward_coins := int(pending.get("coins", pending.get("mission_reward_coins", 0)))
	if reward_coins <= 0 or _visual_texture(&"coin_token_texture") == null:
		if progression.has_method("mark_mission_reward_feedback_claimed"):
			progression.mark_mission_reward_feedback_claimed()
		refresh()
		return true
	var board: Node2D = null
	if root != null:
		board = root.get_node_or_null("Interactables/MissionBoard") as Node2D
	var origin := board.global_position if board != null else _player_position(player)
	var count := clampi(_feedback_int(&"mission_token_count", 12), 1, max(1, reward_coins))
	var base_value := int(floor(float(reward_coins) / float(count)))
	var remainder := reward_coins % count
	_mission_ground_tokens_pending = count
	for i in range(count):
		var value := base_value + (1 if i < remainder else 0)
		_spawn_ground_reward_token(origin, value, player, i)
	return true


func update_ground_tokens(delta: float, player: Node) -> bool:
	if _ground_tokens.is_empty() and _collector_tokens.is_empty():
		return false
	var changed := _update_collector_tokens(delta)
	if _ground_tokens.is_empty() or player == null or not is_instance_valid(player):
		return changed
	var player_position := _player_position(player)
	var collect_radius := maxf(1.0, _feedback_float(&"mission_ground_collect_radius", 34.0))
	var magnet_radius := maxf(collect_radius, _feedback_float(&"mission_ground_magnet_radius", 96.0))
	for i in range(_ground_tokens.size() - 1, -1, -1):
		var info := _ground_tokens[i]
		var token := info.get("node") as Node2D
		if token == null or not is_instance_valid(token):
			_ground_tokens.remove_at(i)
			changed = true
			continue
		var state := StringName(info.get("state", &"ground"))
		if state == &"pending":
			info["delay"] = maxf(0.0, float(info.get("delay", 0.0)) - delta)
			if float(info.get("delay", 0.0)) <= 0.0:
				token.visible = true
				info["state"] = &"falling"
			_ground_tokens[i] = info
			continue
		if state == &"falling":
			_update_ground_token_physics(info, token, delta)
			_ground_tokens[i] = info
			continue
		if state != &"ground":
			continue
		var distance := token.global_position.distance_to(player_position)
		if distance <= collect_radius:
			_collect_ground_token(i, player)
			changed = true
		elif distance <= magnet_radius:
			var collect_seconds := maxf(0.05, _feedback_float(&"mission_ground_collect_seconds", 0.22))
			token.global_position = token.global_position.move_toward(player_position, maxf(120.0, distance / collect_seconds) * delta)
	return changed


func refresh_collector() -> void:
	if collector_hold_bar != null:
		collector_hold_bar.value = _collector_hold_progress * 100.0
		collector_hold_bar.visible = _collector_hold_progress > 0.0 or bool(_pending_return_loot().get("claimable", false))
	if collector_status_label != null:
		var pending := _pending_return_loot()
		if bool(pending.get("claimable", false)):
			collector_status_label.text = _config_string(&"collector_ready_text", "")
			collector_status_label.modulate = _visual_color(&"collector_data_color", Color(0.0, 0.95, 0.58, 1.0))
		else:
			collector_status_label.text = _config_string(&"collector_empty_text", "")
			collector_status_label.modulate = _visual_color(&"collector_empty_color", Color(0.28, 0.34, 0.42, 1.0))


func refresh_core() -> void:
	if progression == null or not progression.has_method("get_hub_core_state"):
		return
	var state: Dictionary = progression.get_hub_core_state()
	if core_progress_bar != null:
		core_progress_bar.value = clampf(float(state.get("progress", 0.0)) * 100.0, 0.0, 100.0)
	if core_level_label != null:
		var level_format := _config_string(&"core_level_format", "")
		core_level_label.text = level_format % int(state.get("level", 1)) if level_format != "" else str(int(state.get("level", 1)))
	if core_status_label != null:
		var progress_format := _config_string(&"core_progress_format", "")
		var lines: Array[String] = []
		if progress_format != "":
			lines.append(progress_format % [int(state.get("current", 0)), int(state.get("target", 1))])
		var next_goal_value = state.get("next_goal", {})
		var next_goal: Dictionary = next_goal_value if next_goal_value is Dictionary else {}
		var next_goal_format := _config_string(&"core_next_goal_format", "")
		if next_goal_format != "" and not next_goal.is_empty():
			lines.append(next_goal_format % [
				String(next_goal.get("display_name", "")),
				int(round(float(next_goal.get("progress", 0.0)))),
				int(ceil(float(next_goal.get("target", 1.0)))),
			])
		core_status_label.text = "\n".join(lines)


func _decay_collector_hold(delta: float) -> bool:
	if _collector_hold_elapsed <= 0.0:
		_collector_hold_progress = 0.0
		_collector_emit_accumulator = 0.0
		return false
	_collector_hold_elapsed = maxf(0.0, _collector_hold_elapsed - delta * _feedback_float(&"collector_hold_decay_speed", 2.4))
	var hold_seconds := maxf(0.05, _feedback_float(&"collector_hold_seconds", 3.0))
	_collector_hold_progress = _ease_hold_progress(_collector_hold_elapsed / hold_seconds)
	if _collector_hold_elapsed <= 0.0:
		_collector_emit_accumulator = 0.0
	refresh_collector()
	return false


func _emit_collector_return_stream(pending: Dictionary, delta: float, player: Node, focused: BaseHubInteractable2D) -> void:
	if delta <= 0.0:
		return
	var intensity := clampf(_collector_hold_progress, 0.0, 1.0)
	var min_rate := maxf(0.0, _feedback_float(&"collector_stream_tokens_per_second_min", 10.0))
	var max_rate := maxf(min_rate, _feedback_float(&"collector_stream_tokens_per_second_max", 34.0))
	_collector_emit_accumulator += delta * lerpf(min_rate, max_rate, intensity)
	var max_tokens := maxi(1, _feedback_int(&"collector_stream_max_tokens_per_frame", 6))
	var emitted := 0
	while _collector_emit_accumulator >= 1.0 and emitted < max_tokens:
		_collector_emit_accumulator -= 1.0
		_spawn_collector_return_token(pending, player, focused)
		emitted += 1


func _spawn_collector_return_token(pending: Dictionary, player: Node, focused: BaseHubInteractable2D) -> void:
	var route_loot: Array = pending.get("route_loot", []) if pending.get("route_loot", []) is Array else []
	var loot_packs: Array = pending.get("loot_packs", []) if pending.get("loot_packs", []) is Array else []
	var has_coins := int(pending.get("settlement_coins", 0)) > 0
	var has_materials := not route_loot.is_empty() or not loot_packs.is_empty()
	var material_interval := maxi(1, _feedback_int(&"collector_material_token_interval", 4))
	var rare_interval := maxi(material_interval, _feedback_int(&"collector_rare_material_token_interval", 8))
	var use_material := has_materials and (not has_coins or _collector_emit_index % material_interval == material_interval - 1)
	var use_rare := use_material and _has_rare_loot_pack(loot_packs) and _collector_emit_index % rare_interval == rare_interval - 1
	var color := _visual_color(&"collector_coin_color", Color(1.0, 0.76, 0.24, 1.0))
	if use_rare:
		color = _visual_color(&"collector_rare_material_color", Color(0.82, 0.74, 1.0, 1.0))
	elif use_material:
		color = _visual_color(&"collector_material_color", Color(0.34, 0.72, 1.0, 1.0))
	_collector_emit_index += 1
	var texture := _collector_token_texture(use_material, use_rare)
	var scale := _visual_vector2(&"cargo_token_sprite_scale", Vector2(0.42, 0.42)) if use_material else _visual_vector2(&"hub_token_sprite_scale", Vector2(0.18, 0.18))
	_spawn_collector_gravity_token(_collector_cargo_origin(player), _collector_absorb_target(focused), texture, color, scale)


func _finish_return_loot_collection() -> void:
	_collector_hold_progress = 0.0
	_collector_hold_elapsed = 0.0
	_collector_emit_accumulator = 0.0
	var payload := {}
	if progression != null and progression.has_method("claim_return_loot"):
		payload = progression.claim_return_loot()
	elif progression != null and progression.has_method("mark_return_loot_claimed"):
		payload = _pending_return_loot()
		progression.mark_return_loot_claimed()
	if payload is Dictionary:
		return_loot_collected.emit(payload)


func _ease_hold_progress(t: float) -> float:
	var eased := clampf(t, 0.0, 1.0)
	return eased * eased * eased


func _collector_cargo_origin(player: Node) -> Vector2:
	if player is Node2D:
		return (player as Node2D).global_position
	return root.global_position if root is Node2D else Vector2.ZERO


func _collector_absorb_target(focused: BaseHubInteractable2D) -> Vector2:
	if focused != null and is_instance_valid(focused):
		return focused.global_position
	return root.global_position if root is Node2D else Vector2.ZERO


func _spawn_collector_gravity_token(origin: Vector2, target: Vector2, texture: Texture2D, color: Color, token_scale: Vector2, index := 0) -> void:
	if fx_layer == null or texture == null:
		return
	var token := Sprite2D.new()
	token.texture = texture
	token.centered = true
	token.modulate = color
	token.scale = token_scale
	token.z_index = 80
	token.global_position = origin
	token.visible = false
	fx_layer.add_child(token)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var direction := -1.0 if rng.randf() < 0.5 else 1.0
	var horizontal_speed := rng.randf_range(
		_feedback_float(&"collector_throw_initial_speed_min", 24.0),
		_feedback_float(&"collector_throw_initial_speed_max", 110.0)
	) * direction
	var up_speed := rng.randf_range(
		_feedback_float(&"collector_throw_initial_up_speed_min", 130.0),
		_feedback_float(&"collector_throw_initial_up_speed_max", 280.0)
	)
	var floor_y := origin.y + rng.randf_range(
		_feedback_float(&"collector_throw_floor_offset_min", 12.0),
		_feedback_float(&"collector_throw_floor_offset_max", 32.0)
	)
	_collector_tokens.append({
		"node": token,
		"target": target,
		"state": &"pending",
		"delay": float(index) * maxf(0.0, _feedback_float(&"collector_throw_spawn_stagger_seconds", 0.014)),
		"velocity": Vector2(horizontal_speed, -up_speed),
		"floor_y": floor_y,
		"scale": token_scale,
		"absorb_delay": _feedback_float(&"collector_throw_absorb_delay_seconds", 0.02),
	})


func _update_collector_tokens(delta: float) -> bool:
	if _collector_tokens.is_empty():
		return false
	var changed := false
	for i in range(_collector_tokens.size() - 1, -1, -1):
		var info := _collector_tokens[i]
		var token := info.get("node") as Node2D
		if token == null or not is_instance_valid(token):
			_collector_tokens.remove_at(i)
			changed = true
			continue
		var state := StringName(info.get("state", &"pending"))
		if state == &"pending":
			info["delay"] = maxf(0.0, float(info.get("delay", 0.0)) - delta)
			if float(info.get("delay", 0.0)) <= 0.0:
				token.visible = true
				info["state"] = &"throw"
			_collector_tokens[i] = info
			continue
		if state == &"throw":
			_update_collector_throw_physics(info, token, delta)
			if StringName(info.get("state", &"throw")) == &"absorb":
				_collector_tokens.remove_at(i)
				_start_collector_token_absorb(info, token)
			else:
				_collector_tokens[i] = info
			changed = true
	return changed


func _update_collector_throw_physics(info: Dictionary, token: Node2D, delta: float) -> void:
	var velocity: Vector2 = info.get("velocity", Vector2.ZERO)
	velocity.y += _feedback_float(&"collector_throw_gravity", 1700.0) * delta
	token.global_position += velocity * delta
	var floor_y := float(info.get("floor_y", token.global_position.y))
	if token.global_position.y >= floor_y:
		token.global_position.y = floor_y
		velocity = Vector2.ZERO
		info["state"] = &"absorb"
	info["velocity"] = velocity


func _start_collector_token_absorb(info: Dictionary, token: Node2D) -> void:
	if token == null or not is_instance_valid(token):
		return
	var target: Vector2 = info.get("target", token.global_position)
	var token_scale: Vector2 = info.get("scale", token.scale)
	var delay := maxf(0.0, float(info.get("absorb_delay", 0.02)))
	var duration := maxf(0.05, _feedback_float(&"collector_token_absorb_seconds", 0.62))
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_property(token, "global_position", target, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(token, "scale", token_scale * 0.25, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(token, "modulate:a", 0.0, duration * 0.45).set_delay(duration * 0.45)
	tween.tween_callback(token.queue_free)


func _spawn_ground_reward_token(origin: Vector2, value: int, _player: Node, index: int, source := &"mission") -> void:
	if fx_layer == null:
		return
	var texture := _visual_texture(&"coin_token_texture")
	if texture == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var token := Sprite2D.new()
	token.texture = texture
	token.centered = true
	token.modulate = _visual_color(&"mission_reward_color", Color(1.0, 0.82, 0.2, 1.0))
	token.scale = _visual_vector2(&"hub_token_sprite_scale", Vector2(0.32, 0.32))
	token.z_index = 70
	token.global_position = origin
	token.visible = false
	fx_layer.add_child(token)
	var direction := -1.0 if rng.randf() < 0.5 else 1.0
	var horizontal_speed := rng.randf_range(
		_feedback_float(&"mission_ground_initial_speed_min", 120.0),
		_feedback_float(&"mission_ground_initial_speed_max", 320.0)
	) * direction
	var up_speed := rng.randf_range(
		_feedback_float(&"mission_ground_initial_up_speed_min", 180.0),
		_feedback_float(&"mission_ground_initial_up_speed_max", 420.0)
	)
	var floor_y := origin.y + rng.randf_range(
		_feedback_float(&"mission_ground_floor_offset_min", 24.0),
		_feedback_float(&"mission_ground_floor_offset_max", 96.0)
	)
	var info := {
		"node": token,
		"value": max(1, value),
		"source": source,
		"state": &"pending",
		"delay": float(index) * maxf(0.0, _feedback_float(&"mission_ground_spawn_stagger_seconds", 0.025)),
		"velocity": Vector2(horizontal_speed, -up_speed),
		"floor_y": floor_y,
		"bounces": 0,
	}
	_ground_tokens.append(info)


func _update_ground_token_physics(info: Dictionary, token: Node2D, delta: float) -> void:
	var velocity: Vector2 = info.get("velocity", Vector2.ZERO)
	velocity.y += _feedback_float(&"mission_ground_gravity", 980.0) * delta
	token.global_position += velocity * delta
	var floor_y := float(info.get("floor_y", token.global_position.y))
	if token.global_position.y >= floor_y:
		token.global_position.y = floor_y
		var bounces := int(info.get("bounces", 0))
		var max_bounces := maxi(0, _feedback_int(&"mission_ground_max_bounces", 2))
		if bounces < max_bounces and absf(velocity.y) > _feedback_float(&"mission_ground_rest_velocity", 40.0):
			velocity.y = -absf(velocity.y) * clampf(_feedback_float(&"mission_ground_bounce_damping", 0.42), 0.0, 1.0)
			velocity.x *= clampf(_feedback_float(&"mission_ground_horizontal_damping", 0.72), 0.0, 1.0)
			info["bounces"] = bounces + 1
		else:
			velocity = Vector2.ZERO
			info["state"] = &"ground"
	info["velocity"] = velocity


func _collect_ground_token(index: int, player: Node) -> void:
	var info := _ground_tokens[index]
	_ground_tokens.remove_at(index)
	var token := info.get("node") as Node2D
	if token == null or not is_instance_valid(token):
		_finish_ground_token_collection(info, player)
		return
	info["state"] = &"collecting"
	var tween := create_tween()
	tween.tween_property(
		token,
		"global_position",
		_player_position(player),
		maxf(0.05, _feedback_float(&"mission_ground_collect_seconds", 0.22))
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(token, "scale", token.scale * 0.35, maxf(0.05, _feedback_float(&"mission_ground_collect_seconds", 0.22)))
	tween.tween_callback(_finish_ground_token_collection.bind(info, player))


func _finish_ground_token_collection(info: Dictionary, player: Node) -> void:
	var token := info.get("node") as Node2D
	if token != null and is_instance_valid(token):
		token.queue_free()
	_show_floating_number(player, int(info.get("value", 0)), _visual_color(&"mission_reward_color", Color(1.0, 0.82, 0.2, 1.0)))
	if StringName(info.get("source", &"")) == &"mission":
		_mission_ground_tokens_pending = maxi(0, _mission_ground_tokens_pending - 1)
		if _mission_ground_tokens_pending <= 0 and progression != null and progression.has_method("mark_mission_reward_feedback_claimed"):
			progression.mark_mission_reward_feedback_claimed()
			refresh()


func _show_floating_number(player: Node, amount: int, color: Color) -> void:
	if fx_layer == null or amount <= 0:
		return
	var label := Label.new()
	label.text = "+%d" % amount
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 14)
	label.z_index = 90
	label.global_position = _player_position(player) + Vector2(-16.0, -54.0)
	fx_layer.add_child(label)
	var duration := maxf(0.05, _feedback_float(&"mission_floating_number_seconds", 0.72))
	var rise := _feedback_float(&"mission_floating_number_rise", 48.0)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "global_position", label.global_position + Vector2(0.0, -rise), duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, duration * 0.45).set_delay(duration * 0.55)
	tween.set_parallel(false)
	tween.tween_callback(label.queue_free)


func _player_position(player: Node) -> Vector2:
	if player is Node2D:
		return (player as Node2D).global_position
	return root.global_position if root is Node2D else Vector2.ZERO


func _collector_token_texture(use_material: bool, use_rare: bool) -> Texture2D:
	if use_rare:
		var rare := _visual_texture(&"rare_cargo_token_texture")
		if rare != null:
			return rare
	if use_material:
		var common := _visual_texture(&"common_cargo_token_texture")
		if common != null:
			return common
	return _visual_texture(&"coin_token_texture")


func _collector_node() -> Node2D:
	if root == null:
		return null
	return root.get_node_or_null("Interactables/Collector") as Node2D


func _move_hangar_platform_to_selected() -> void:
	if hangar_platform == null or _hangar_slot_positions.is_empty():
		return
	var owned_count := 1
	if progression != null and "owned_player_variant_ids" in progression:
		owned_count = maxi(1, progression.owned_player_variant_ids.size())
	_hangar_selected_index = clampi(owned_count - 1, 0, _hangar_slot_positions.size() - 1)
	var tween := create_tween()
	tween.tween_property(
		hangar_platform,
		"position",
		_hangar_slot_positions[_hangar_selected_index],
		_feedback_float(&"hangar_platform_move_seconds", 0.42)
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _hangar_marker_positions() -> Array[Vector2]:
	var result: Array[Vector2] = []
	if hangar_platform == null:
		return result
	var slots := hangar_platform.get_node_or_null("../Slots")
	if slots == null:
		result.append(_hangar_base_position)
		return result
	for child in slots.get_children():
		if child is Node2D:
			result.append(child.position)
	if result.is_empty():
		result.append(_hangar_base_position)
	return result


func _pending_return_loot() -> Dictionary:
	if progression != null and progression.has_method("get_pending_return_loot_state"):
		return progression.get_pending_return_loot_state()
	return {}


func _has_rare_loot_pack(loot_packs: Array) -> bool:
	for pack in loot_packs:
		if pack is Dictionary and int(pack.get("rarity_rank", 0)) >= 2 and int(pack.get("amount", 0)) > 0:
			return true
	return false


func _visual_pack() -> Resource:
	return _resource_property(config, &"visual_pack", null) as Resource


func _feedback_config() -> Resource:
	return _resource_property(config, &"feedback_config", null) as Resource


func _status_config() -> Resource:
	return _resource_property(config, &"status_ui_config", null) as Resource


func _visual_property(property: StringName, fallback: Variant = null) -> Variant:
	var pack := _visual_pack()
	if pack == null:
		return fallback
	var value = pack.get(property)
	return fallback if value == null else value


func _visual_color(property: StringName, fallback: Color) -> Color:
	var value = _visual_property(property, fallback)
	return value if value is Color else fallback


func _visual_texture(property: StringName) -> Texture2D:
	return _visual_property(property, null) as Texture2D


func _visual_vector2(property: StringName, fallback: Vector2) -> Vector2:
	var value = _visual_property(property, fallback)
	return value if value is Vector2 else fallback


func _feedback_property(property: StringName, fallback: Variant = null) -> Variant:
	var feedback := _feedback_config()
	if feedback == null:
		return fallback
	var value = feedback.get(property)
	return fallback if value == null else value


func _feedback_float(property: StringName, fallback: float) -> float:
	return float(_feedback_property(property, fallback))


func _feedback_int(property: StringName, fallback: int) -> int:
	return int(_feedback_property(property, fallback))


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _config_string(property: StringName, fallback: String) -> String:
	return String(_resource_property(_status_config(), property, fallback))
