extends SceneTree

const ENTRYPOINTS_PATH := "res://data/_entrypoints/project_entrypoints_2d.tres"

const MINIMUM_ARRAY_SIZES := {
	&"player_visual_configs": 5,
	&"player_variant_resources": 5,
	&"enemy_entity_resources": 10,
	&"pickup_entity_resources": 6,
	&"material_resources": 5,
	&"hub_station_visual_resources": 6,
	&"hub_facility_resources": 3,
	&"hub_visual_resources": 5,
	&"feedback_material_resources": 4,
	&"shader_resources": 6,
	&"ui_style_resources": 9,
	&"ui_text_resources": 8,
	&"visual_effect_scenes": 4,
}

const AUDIO_SLOTS := [
	&"sfx_collect",
	&"sfx_hit",
	&"sfx_burst",
	&"sfx_snap",
	&"sfx_graze",
	&"sfx_upgrade",
	&"sfx_ui_confirm",
	&"sfx_ui_back",
]

const PLAYER_VISUAL_TEXTURES := [
	&"idle_texture",
	&"up_texture",
	&"up_return_texture",
	&"down_texture",
	&"down_return_texture",
]

var _failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var entrypoints := load(ENTRYPOINTS_PATH) as Resource
	_assert(entrypoints != null, "project entrypoints should load")
	if _failed:
		return

	_validate_array_entrypoints(entrypoints)
	if _failed:
		return
	_validate_player_visuals(_resource_array(entrypoints, &"player_visual_configs"))
	if _failed:
		return
	_validate_entities(_resource_array(entrypoints, &"enemy_entity_resources"), "enemy")
	_validate_entities(_resource_array(entrypoints, &"pickup_entity_resources"), "pickup")
	if _failed:
		return
	_validate_materials(_resource_array(entrypoints, &"material_resources"))
	if _failed:
		return
	_validate_hub_station_visuals(entrypoints)
	if _failed:
		return
	_validate_audio_catalog(entrypoints.get(&"audio_catalog") as Resource)
	if _failed:
		return
	_validate_effect_resources(entrypoints)
	if _failed:
		return

	print("Theme swap entrypoint validation passed.")
	quit(0)


func _validate_array_entrypoints(entrypoints: Resource) -> void:
	for property in MINIMUM_ARRAY_SIZES.keys():
		_assert(
			_resource_array(entrypoints, property).size() >= int(MINIMUM_ARRAY_SIZES[property]),
			"entrypoints '%s' should include the current replaceable content set" % String(property)
		)


func _validate_player_visuals(visuals: Array) -> void:
	for visual in visuals:
		var resource := visual as Resource
		_assert(resource != null, "player visual entry should load")
		if resource == null:
			continue
		for property in PLAYER_VISUAL_TEXTURES:
			_assert(resource.get(property) != null, "player visual '%s' should assign %s" % [_resource_id(resource), String(property)])
		var visual_size := _resource_vector2(resource, &"visual_size", Vector2.ZERO)
		_assert(visual_size.x > 0.0 and visual_size.y > 0.0, "player visual '%s' should define visual size" % _resource_id(resource))


func _validate_entities(entities: Array, label: String) -> void:
	for entity in entities:
		var resource := entity as Resource
		_assert(resource != null, "%s entry should load" % label)
		if resource == null:
			continue
		var id := _resource_id(resource)
		_assert(id != "", "%s entry should have an id" % label)
		_assert(resource.get(&"scene") != null, "%s '%s' should reference a reusable actor scene" % [label, id])
		var visual_size := _resource_vector2(resource, &"visual_size", Vector2.ZERO)
		_assert(visual_size.x > 0.0 and visual_size.y > 0.0, "%s '%s' should define visual size" % [label, id])
		var texture := resource.get(&"texture") as Texture2D
		var shape := String(resource.get(&"visual_shape")) if resource.get(&"visual_shape") != null else "auto"
		_assert(texture != null or shape != "auto", "%s '%s' should use a texture or explicit visual_shape" % [label, id])


func _validate_materials(materials: Array) -> void:
	for material in materials:
		var resource := material as Resource
		_assert(resource != null, "material entry should load")
		if resource == null:
			continue
		var id := _resource_id(resource)
		_assert(id != "", "material should have an id")
		_assert(resource.get(&"icon") != null, "material '%s' should assign an icon" % id)


func _validate_hub_station_visuals(entrypoints: Resource) -> void:
	var max_levels := _hub_facility_max_levels(_resource_array(entrypoints, &"hub_facility_resources"))
	for station in _resource_array(entrypoints, &"hub_station_visual_resources"):
		var resource := station as Resource
		_assert(resource != null, "hub station visual entry should load")
		if resource == null:
			continue
		var id := _resource_id(resource)
		_assert(id != "", "hub station should have an id")
		_assert(resource.get(&"icon_texture") != null, "hub station '%s' should assign base icon" % id)
		if not max_levels.has(id):
			continue
		var required_count := int(max_levels[id]) + 1
		var icons := _resource_array(resource, &"level_icon_textures")
		_assert(icons.size() >= required_count, "hub station '%s' should expose %d level icon slots" % [id, required_count])
		for i in range(mini(required_count, icons.size())):
			_assert(icons[i] != null, "hub station '%s' level icon slot %d should be assigned" % [id, i])


func _validate_audio_catalog(audio: Resource) -> void:
	_assert(audio != null, "audio catalog should load")
	if audio == null:
		return
	for property in AUDIO_SLOTS:
		_assert(audio.get(property) != null, "audio catalog should assign %s" % String(property))


func _validate_effect_resources(entrypoints: Resource) -> void:
	for resource in _resource_array(entrypoints, &"feedback_material_resources"):
		_assert(resource != null, "feedback material should load")
	for resource in _resource_array(entrypoints, &"shader_resources"):
		_assert(resource != null, "shader resource should load")
	_assert(entrypoints.get(&"active_asset_manifest") != null, "entrypoints should reference active asset manifest")


func _hub_facility_max_levels(facilities: Array) -> Dictionary:
	var result := {}
	for facility in facilities:
		var resource := facility as Resource
		if resource == null:
			continue
		var id := _resource_id(resource)
		if id == "":
			continue
		result[id] = maxi(1, int(resource.get(&"max_level")) if resource.get(&"max_level") != null else 1)
	return result


func _resource_array(resource: Resource, property: StringName) -> Array:
	if resource == null:
		return []
	var value = resource.get(property)
	return value if value is Array else []


func _resource_id(resource: Resource) -> String:
	if resource == null:
		return ""
	var value = resource.get(&"id")
	return String(value) if value != null else ""


func _resource_vector2(resource: Resource, property: StringName, fallback: Vector2) -> Vector2:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return value if value is Vector2 else fallback


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error(message)
	quit(1)
