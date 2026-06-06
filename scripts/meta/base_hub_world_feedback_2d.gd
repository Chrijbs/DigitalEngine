class_name BaseHubWorldFeedback2D
extends Node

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
var _collector_emit_accumulator := 0.0
var _collector_emit_index := 0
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
		var hold_seconds := maxf(0.05, _visual_float(&"collector_hold_seconds", 0.85))
		var starting_stream := _collector_hold_progress <= 0.0 and _collector_emit_accumulator <= 0.0
		_collector_hold_progress = clampf(_collector_hold_progress + delta / hold_seconds, 0.0, 1.0)
		if starting_stream:
			_spawn_collector_return_token(pending, player, focused)
		_emit_collector_return_stream(pending, delta, player, focused)
		if _collector_hold_progress >= 1.0:
			_finish_return_loot_collection()
			refresh()
			return true
	else:
		_decay_collector_hold(delta)
	refresh_collector()
	return false


func reset_collector() -> void:
	_collector_hold_progress = 0.0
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


func try_claim_mission_feedback(focused: BaseHubInteractable2D, player: Node) -> bool:
	if progression == null or not progression.has_method("get_pending_mission_reward_feedback_state"):
		return false
	var pending: Dictionary = progression.get_pending_mission_reward_feedback_state()
	if not bool(pending.get("claimable", false)):
		return false
	var origin := focused.global_position if focused != null else Vector2.ZERO
	var target: Vector2 = (player as Node2D).global_position if player is Node2D else origin
	_spawn_absorb_tokens(
		origin,
		target,
		maxi(1, _visual_int(&"mission_token_count", 12)),
		_visual_color(&"mission_reward_color", Color(1.0, 0.82, 0.2, 1.0)),
		&"mission"
	)
	if progression.has_method("mark_mission_reward_feedback_claimed"):
		progression.mark_mission_reward_feedback_claimed()
	refresh()
	return true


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
		core_status_label.text = progress_format % [int(state.get("current", 0)), int(state.get("target", 1))] if progress_format != "" else ""


func _decay_collector_hold(delta: float) -> bool:
	if _collector_hold_progress <= 0.0:
		_collector_emit_accumulator = 0.0
		return false
	_collector_hold_progress = maxf(0.0, _collector_hold_progress - delta * _visual_float(&"collector_hold_decay_speed", 2.4))
	if _collector_hold_progress <= 0.0:
		_collector_emit_accumulator = 0.0
	refresh_collector()
	return false


func _emit_collector_return_stream(pending: Dictionary, delta: float, player: Node, focused: BaseHubInteractable2D) -> void:
	if delta <= 0.0:
		return
	var intensity := clampf(_collector_hold_progress, 0.0, 1.0)
	var min_rate := maxf(0.0, _visual_float(&"collector_stream_tokens_per_second_min", 10.0))
	var max_rate := maxf(min_rate, _visual_float(&"collector_stream_tokens_per_second_max", 34.0))
	_collector_emit_accumulator += delta * lerpf(min_rate, max_rate, intensity)
	var max_tokens := maxi(1, _visual_int(&"collector_stream_max_tokens_per_frame", 6))
	var emitted := 0
	while _collector_emit_accumulator >= 1.0 and emitted < max_tokens:
		_collector_emit_accumulator -= 1.0
		_spawn_collector_return_token(pending, player, focused)
		emitted += 1


func _spawn_collector_return_token(pending: Dictionary, player: Node, focused: BaseHubInteractable2D) -> void:
	var route_loot: Array = pending.get("route_loot", []) if pending.get("route_loot", []) is Array else []
	var has_coins := int(pending.get("settlement_coins", 0)) > 0
	var has_materials := not route_loot.is_empty()
	var material_interval := maxi(1, _visual_int(&"collector_material_token_interval", 4))
	var use_material := has_materials and (not has_coins or _collector_emit_index % material_interval == material_interval - 1)
	var color := _visual_color(&"collector_material_color", Color(0.34, 0.72, 1.0, 1.0)) if use_material else _visual_color(&"collector_coin_color", Color(1.0, 0.76, 0.24, 1.0))
	_collector_emit_index += 1
	_spawn_absorb_tokens(_collector_cargo_origin(player), _collector_absorb_target(focused), 1, color, &"collector")


func _finish_return_loot_collection() -> void:
	_collector_hold_progress = 0.0
	_collector_emit_accumulator = 0.0
	if progression != null and progression.has_method("mark_return_loot_claimed"):
		progression.mark_return_loot_claimed()


func _collector_cargo_origin(player: Node) -> Vector2:
	if player is Node2D:
		return (player as Node2D).global_position
	return root.global_position if root is Node2D else Vector2.ZERO


func _collector_absorb_target(focused: BaseHubInteractable2D) -> Vector2:
	if focused != null and is_instance_valid(focused):
		return focused.global_position
	return root.global_position if root is Node2D else Vector2.ZERO


func _spawn_absorb_tokens(origin: Vector2, target: Vector2, count: int, color: Color, kind: StringName) -> void:
	if fx_layer == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var radius := _visual_float(&"mission_token_burst_radius", 72.0) if kind == &"mission" else _visual_float(&"collector_token_burst_radius", 96.0)
	var duration := _visual_float(&"mission_token_absorb_seconds", 0.46) if kind == &"mission" else _visual_float(&"collector_token_absorb_seconds", 0.62)
	var stagger := _visual_float(&"collector_token_stagger_seconds", 0.018)
	for i in range(count):
		var token := Polygon2D.new()
		var size := 5.0 + float(i % 3) * 1.5
		token.polygon = PackedVector2Array([
			Vector2(-size, -size),
			Vector2(size, -size),
			Vector2(size, size),
			Vector2(-size, size),
		])
		token.color = color
		token.position = origin + Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(radius * 0.25, radius)
		fx_layer.add_child(token)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(token, "position", target, duration).set_delay(float(i) * stagger).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tween.tween_property(token, "scale", Vector2(0.15, 0.15), duration).set_delay(float(i) * stagger)
		tween.tween_property(token, "modulate:a", 0.0, duration * 0.7).set_delay(float(i) * stagger + duration * 0.3)
		tween.set_parallel(false)
		tween.tween_callback(token.queue_free)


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
		_visual_float(&"hangar_platform_move_seconds", 0.42)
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


func _visual_pack() -> Resource:
	return _resource_property(config, &"visual_pack", null) as Resource


func _visual_property(property: StringName, fallback: Variant = null) -> Variant:
	var pack := _visual_pack()
	if pack == null:
		return fallback
	var value = pack.get(property)
	return fallback if value == null else value


func _visual_float(property: StringName, fallback: float) -> float:
	return float(_visual_property(property, fallback))


func _visual_int(property: StringName, fallback: int) -> int:
	return int(_visual_property(property, fallback))


func _visual_color(property: StringName, fallback: Color) -> Color:
	var value = _visual_property(property, fallback)
	return value if value is Color else fallback


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _config_string(property: StringName, fallback: String) -> String:
	return String(_resource_property(config, property, fallback))
