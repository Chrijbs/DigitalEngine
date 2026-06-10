extends SceneTree

const ENTRYPOINTS_PATH := "res://data/_entrypoints/project_entrypoints_2d.tres"
const CONTENT_CATALOG_PATH := "res://data/content/content_catalog_2d.tres"
const GAME_CONFIG_PATH := "res://data/config/game_config_2d.tres"
const MISSION_CONFIG_PATH := "res://data/config/mission_default.tres"

const SCENE_PROPERTIES := [
	&"title_screen_scene",
	&"save_slot_scene",
	&"preparation_scene",
	&"base_hub_scene",
	&"gameplay_scene",
	&"settings_scene",
	&"hud_scene",
	&"pause_screen_scene",
	&"run_summary_scene",
	&"upgrade_choice_scene",
	&"tutorial_overlay_scene",
	&"cheat_panel_scene",
]

const CONFIG_PROPERTIES := [
	&"run_balance_config",
	&"player_tuning_config",
	&"time_mode_config",
	&"reward_config",
	&"spawn_tuning_config",
	&"spawn_telegraph_config",
	&"pickup_spawn_config",
	&"death_wall_config",
	&"rewind_config",
	&"run_telemetry_config",
]

const MANIFEST_PROPERTIES := [
	&"background_assets",
	&"entity_assets",
	&"effect_assets",
	&"audio_assets",
	&"ui_assets",
	&"vendor_roots",
	&"source_roots",
]

const REQUIRED_ENTITY_IDS := [
	&"player",
	&"grunt",
	&"coin",
	&"time_shard",
	&"heart",
	&"boost_gate",
	&"common_cargo",
	&"rare_cargo",
]

var _failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var entrypoints := load(ENTRYPOINTS_PATH) as Resource
	_assert(entrypoints != null, "project entrypoints should load")
	if _failed:
		return
	_validate_entrypoint_scenes(entrypoints)
	if _failed:
		return
	_validate_gameplay_scene_contract(entrypoints)
	if _failed:
		return

	var config := load(GAME_CONFIG_PATH) as Resource
	_assert(config != null, "game config should load")
	if _failed:
		return
	_validate_config_composition(config)
	if _failed:
		return

	var catalog := load(CONTENT_CATALOG_PATH) as Resource
	_assert(catalog != null, "content catalog should load")
	if _failed:
		return
	_validate_content_catalog(catalog)
	if _failed:
		return

	var mission_config := load(MISSION_CONFIG_PATH) as Resource
	_assert(mission_config != null, "mission config should load")
	if _failed:
		return
	_assert(_resource_array_size(mission_config, &"missions") >= 9, "mission config should include the current mission pool")
	_assert(_resource_array_size(mission_config, &"difficulty_tiers") >= 3, "mission config should include difficulty tiers")
	if _failed:
		return

	print("Smoke flow validation passed.")
	quit(0)


func _validate_entrypoint_scenes(entrypoints: Resource) -> void:
	for property in SCENE_PROPERTIES:
		var scene := entrypoints.get(property) as PackedScene
		_assert(scene != null, "entrypoint scene '%s' should load" % String(property))
		var instance := scene.instantiate()
		_assert(instance != null, "entrypoint scene '%s' should instantiate" % String(property))
		instance.free()
	_assert(_resource_array_size(entrypoints, &"hub_terminal_scenes") >= 3, "hub terminal scene entrypoints should include current station screens")
	_assert(_resource_array_size(entrypoints, &"visual_effect_scenes") >= 3, "visual effect scene entrypoints should include core effect scenes")


func _validate_gameplay_scene_contract(entrypoints: Resource) -> void:
	var gameplay_scene := entrypoints.get(&"gameplay_scene") as PackedScene
	_assert(gameplay_scene != null, "gameplay scene should load for run loop contract")
	if _failed:
		return
	var gameplay := gameplay_scene.instantiate()
	_assert(gameplay != null, "gameplay scene should instantiate for run loop contract")
	if _failed:
		return
	var run_loop := gameplay.get_node_or_null("Systems/RunLoop")
	_assert(run_loop != null, "gameplay scene should include Systems/RunLoop")
	if run_loop != null:
		_assert(run_loop.get_script() != null and String(run_loop.get_script().resource_path).ends_with("run_loop_2d.gd"), "Systems/RunLoop should use RunLoop2D script")
		_assert("gameplay_frame_coordinator" in run_loop and run_loop.gameplay_frame_coordinator != null, "RunLoop2D should expose gameplay frame coordinator")
	gameplay.free()


func _validate_config_composition(config: Resource) -> void:
	for property in CONFIG_PROPERTIES:
		_assert(config.get(property) != null, "game config sub-resource '%s' should be assigned" % String(property))


func _validate_content_catalog(catalog: Resource) -> void:
	_assert(catalog.get(&"audio") != null, "content catalog should reference audio catalog")
	var manifest := catalog.get(&"asset_manifest") as Resource
	_assert(manifest != null, "content catalog should reference active asset manifest")
	_validate_asset_manifest(manifest)

	var minimums := {
		&"enemies": 8,
		&"pickups": 6,
		&"waves": 12,
		&"tutorial_waves": 8,
		&"player_variants": 5,
		&"skill_trees": 5,
		&"permanent_upgrades": 7,
		&"upgrades": 18,
		&"materials": 5,
	}
	for property in minimums.keys():
		_assert(
			_resource_array_size(catalog, property) >= int(minimums[property]),
			"content catalog '%s' should include current vertical-slice content" % String(property)
		)

	_assert(catalog.has_method("find_entity"), "content catalog should expose find_entity")
	for id in REQUIRED_ENTITY_IDS:
		_assert(catalog.call("find_entity", id) != null, "content catalog should find entity '%s'" % String(id))


func _validate_asset_manifest(manifest: Resource) -> void:
	for property in MANIFEST_PROPERTIES:
		var value = manifest.get(property)
		_assert(_string_list_size(value) > 0, "asset manifest '%s' should not be empty" % String(property))
		for path in _string_list(value):
			_assert(_resource_path_exists(path), "asset manifest path should exist: %s" % path)


func _resource_array_size(resource: Resource, property: StringName) -> int:
	if resource == null:
		return 0
	var value = resource.get(property)
	if value is Array:
		return value.size()
	return 0


func _string_list_size(value) -> int:
	if value is PackedStringArray:
		return value.size()
	if value is Array:
		return value.size()
	return 0


func _string_list(value) -> Array[String]:
	var result: Array[String] = []
	if value is PackedStringArray:
		for item in value:
			result.append(String(item))
	elif value is Array:
		for item in value:
			result.append(String(item))
	return result


func _resource_path_exists(path: String) -> bool:
	if path == "":
		return false
	if path.ends_with("/"):
		return DirAccess.dir_exists_absolute(path)
	return ResourceLoader.exists(path) or FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path)


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error(message)
	quit(1)
