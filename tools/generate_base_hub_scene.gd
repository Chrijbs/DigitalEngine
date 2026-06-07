extends SceneTree

const TILE_SIZE := 32
const MAP_SIZE := Vector2i(48, 18)

const BASE_HUB_CONFIG_SCRIPT := "res://scripts/data/base_hub_config_2d.gd"
const BASE_HUB_MAP_CONFIG_SCRIPT := "res://scripts/data/base_hub_map_config_2d.gd"
const BASE_HUB_PLAYER_CONFIG_SCRIPT := "res://scripts/data/base_hub_player_config_2d.gd"
const BASE_HUB_CAMERA_CONFIG_SCRIPT := "res://scripts/data/base_hub_camera_config_2d.gd"
const BASE_HUB_NAVIGATION_CONFIG_SCRIPT := "res://scripts/data/base_hub_navigation_config_2d.gd"
const BASE_HUB_STATUS_UI_CONFIG_SCRIPT := "res://scripts/data/base_hub_status_ui_config_2d.gd"
const BASE_HUB_TERMINAL_LAYOUT_CONFIG_SCRIPT := "res://scripts/data/base_hub_terminal_layout_config_2d.gd"
const HUB_VISUAL_PACK_SCRIPT := "res://scripts/data/hub_visual_pack_2d.gd"
const HUB_FEEDBACK_CONFIG_SCRIPT := "res://scripts/data/hub_feedback_config_2d.gd"
const BASE_HUB_STATION_SCRIPT := "res://scripts/data/base_hub_station_data_2d.gd"
const BASE_HUB_SCRIPT := "res://scripts/meta/base_hub_side_2d.gd"
const BASE_HUB_PLAYER_SCRIPT := "res://scripts/meta/base_hub_side_player_2d.gd"
const BASE_HUB_INTERACTABLE_SCRIPT := "res://scripts/meta/base_hub_interactable_2d.gd"

const TILE_PNG_PATH := "res://assets/meta/base_hub/base_hub_tiles.png"
const ICON_PNG_PATH := "res://assets/meta/base_hub/base_hub_icons.png"
const TILE_TEXTURE_PATH := "res://data/meta/base_hub/map/base_hub_tiles_texture.tres"
const ICON_TEXTURE_PATH := "res://data/meta/base_hub/shared/generated_station_icons_texture.tres"
const TILESET_PATH := "res://data/meta/base_hub/map/base_hub_tileset.tres"
const CONFIG_PATH := "res://data/meta/base_hub/config/base_hub_default.tres"
const MAP_CONFIG_PATH := "res://data/meta/base_hub/config/map_default.tres"
const PLAYER_CONFIG_PATH := "res://data/meta/base_hub/config/player_default.tres"
const CAMERA_CONFIG_PATH := "res://data/meta/base_hub/config/camera_default.tres"
const NAVIGATION_CONFIG_PATH := "res://data/meta/base_hub/config/navigation_default.tres"
const STATUS_UI_CONFIG_PATH := "res://data/meta/base_hub/config/status_ui_default.tres"
const TERMINAL_LAYOUT_CONFIG_PATH := "res://data/meta/base_hub/config/terminal_layout_default.tres"
const VISUAL_PACK_PATH := "res://data/meta/base_hub/visual/hub_visual_pack_default.tres"
const FEEDBACK_CONFIG_PATH := "res://data/meta/base_hub/feedback/hub_feedback_default.tres"
const SCENE_PATH := "res://scenes/meta/base_hub_2d.tscn"

var _station_script: Script


func _init() -> void:
	_prepare_dirs()
	_station_script = load(BASE_HUB_STATION_SCRIPT)
	var tile_texture := _write_placeholder_tiles()
	var icon_texture := _write_placeholder_icons()
	_write_tileset(tile_texture)
	var config := _write_config()
	var stations := _write_stations(icon_texture)
	_write_scene(config, stations)
	print("Generated base hub scene: %s" % SCENE_PATH)
	quit()


func _prepare_dirs() -> void:
	for path in [
		"res://assets/meta/base_hub",
		"res://data/meta/base_hub",
		"res://data/meta/base_hub/config",
		"res://data/meta/base_hub/feedback",
		"res://data/meta/base_hub/map",
		"res://data/meta/base_hub/shared",
		"res://data/meta/base_hub/stations",
		"res://data/meta/base_hub/visual",
		"res://scenes/meta",
	]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))


func _write_placeholder_tiles() -> Texture2D:
	var image := Image.create(TILE_SIZE * 8, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_draw_tile(image, 0, Color(0.015, 0.017, 0.024), Color(0.05, 0.07, 0.12))
	_draw_tile(image, 1, Color(0.018, 0.025, 0.035), Color(0.0, 0.95, 0.58))
	_draw_tile(image, 2, Color(0.025, 0.035, 0.05), Color(0.38, 0.56, 1.0))
	_draw_tile(image, 3, Color(0.02, 0.023, 0.035), Color(0.17, 0.22, 0.34))
	_draw_tile(image, 4, Color(0.018, 0.07, 0.07), Color(0.0, 0.95, 0.58))
	_draw_tile(image, 5, Color(0.04, 0.045, 0.075), Color(0.38, 0.56, 1.0))
	_draw_tile(image, 6, Color(0.07, 0.035, 0.05), Color(1.0, 0.28, 0.42))
	_draw_tile(image, 7, Color(0.065, 0.05, 0.08), Color(0.78, 0.45, 1.0))
	image.save_png(TILE_PNG_PATH)
	var texture := ImageTexture.create_from_image(image)
	ResourceSaver.save(texture, TILE_TEXTURE_PATH)
	return load(TILE_TEXTURE_PATH)


func _draw_tile(image: Image, index: int, base: Color, accent: Color) -> void:
	var x := index * TILE_SIZE
	image.fill_rect(Rect2i(x, 0, TILE_SIZE, TILE_SIZE), base)
	image.fill_rect(Rect2i(x + 1, 1, TILE_SIZE - 2, 1), accent)
	image.fill_rect(Rect2i(x + 1, TILE_SIZE - 2, TILE_SIZE - 2, 1), Color(accent.r, accent.g, accent.b, 0.45))
	image.fill_rect(Rect2i(x + 1, 1, 1, TILE_SIZE - 2), Color(accent.r, accent.g, accent.b, 0.45))
	image.fill_rect(Rect2i(x + TILE_SIZE - 2, 1, 1, TILE_SIZE - 2), accent)
	image.fill_rect(Rect2i(x + 7, 15, TILE_SIZE - 14, 1), Color(accent.r, accent.g, accent.b, 0.65))


func _write_placeholder_icons() -> Texture2D:
	var image := Image.create(TILE_SIZE * 5, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var colors: Array[Color] = [
		Color(0.0, 0.95, 0.58),
		Color(0.38, 0.56, 1.0),
		Color(1.0, 0.28, 0.42),
		Color(1.0, 0.82, 0.2),
		Color(0.75, 0.45, 1.0),
	]
	for i in range(colors.size()):
		var x := i * TILE_SIZE
		var color: Color = colors[i]
		image.fill_rect(Rect2i(x + 6, 6, 20, 20), Color(color.r, color.g, color.b, 0.18))
		image.fill_rect(Rect2i(x + 9, 9, 14, 14), Color(color.r, color.g, color.b, 0.55))
		image.fill_rect(Rect2i(x + 14, 2, 4, 28), color)
		image.fill_rect(Rect2i(x + 2, 14, 28, 4), color)
	image.save_png(ICON_PNG_PATH)
	var texture := ImageTexture.create_from_image(image)
	ResourceSaver.save(texture, ICON_TEXTURE_PATH)
	return load(ICON_TEXTURE_PATH)


func _write_tileset(texture: Texture2D) -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tile_set.add_physics_layer()
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for i in range(8):
		source.create_tile(Vector2i(i, 0))
	tile_set.add_source(source, 0)
	for coords in [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]:
		_add_tile_collision(source, coords)
	ResourceSaver.save(tile_set, TILESET_PATH)
	return load(TILESET_PATH)


func _add_tile_collision(source: TileSetAtlasSource, coords: Vector2i) -> void:
	var data := source.get_tile_data(coords, 0)
	if data == null:
		return
	data.add_collision_polygon(0)
	data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(0, 0),
		Vector2(TILE_SIZE, 0),
		Vector2(TILE_SIZE, TILE_SIZE),
		Vector2(0, TILE_SIZE),
	]))


func _write_config() -> Resource:
	var map_config: Resource = load(BASE_HUB_MAP_CONFIG_SCRIPT).new()
	map_config.tile_set = load(TILESET_PATH)
	map_config.map_size = MAP_SIZE
	map_config.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	map_config.background_color = Color.BLACK
	map_config.movement_bounds = Rect2(Vector2(TILE_SIZE, TILE_SIZE), Vector2(TILE_SIZE * (MAP_SIZE.x - 2), TILE_SIZE * (MAP_SIZE.y - 2)))
	ResourceSaver.save(map_config, MAP_CONFIG_PATH)

	var player_config: Resource = load(BASE_HUB_PLAYER_CONFIG_SCRIPT).new()
	player_config.start_position = Vector2(5 * TILE_SIZE, 12 * TILE_SIZE)
	player_config.fallback_player_texture = load("res://assets/spritesheets/player/base/player_base_idle.tres")
	player_config.sprite_scale = Vector2(2.0, 2.0)
	player_config.speed = 250.0
	player_config.acceleration = 1200.0
	player_config.deceleration = 1700.0
	player_config.gravity = 1450.0
	player_config.jump_velocity = 430.0
	player_config.max_fall_speed = 900.0
	player_config.floor_snap_length = 8.0
	ResourceSaver.save(player_config, PLAYER_CONFIG_PATH)

	var camera_config: Resource = load(BASE_HUB_CAMERA_CONFIG_SCRIPT).new()
	camera_config.zoom = Vector2(2.15, 2.15)
	camera_config.follow_offset = Vector2(0.0, -56.0)
	camera_config.follow_speed = 4.0
	camera_config.limits_enabled = true
	ResourceSaver.save(camera_config, CAMERA_CONFIG_PATH)

	var navigation_config: Resource = load(BASE_HUB_NAVIGATION_CONFIG_SCRIPT).new()
	ResourceSaver.save(navigation_config, NAVIGATION_CONFIG_PATH)

	var status_ui_config: Resource = load(BASE_HUB_STATUS_UI_CONFIG_SCRIPT).new()
	status_ui_config.prompt_prefix = "Space"
	status_ui_config.terminal_prompt_key = "Space"
	status_ui_config.terminal_prompt_title = "关闭"
	status_ui_config.idle_prompt = "A / D 或方向键左右移动\nW / ↑ 跳跃\n靠近终端后按 Space 交互"
	status_ui_config.terminal_prompt = "返回基地移动。"
	ResourceSaver.save(status_ui_config, STATUS_UI_CONFIG_PATH)

	var terminal_layout_config: Resource = load(BASE_HUB_TERMINAL_LAYOUT_CONFIG_SCRIPT).new()
	ResourceSaver.save(terminal_layout_config, TERMINAL_LAYOUT_CONFIG_PATH)

	var visual_pack: Resource = load(HUB_VISUAL_PACK_SCRIPT).new()
	ResourceSaver.save(visual_pack, VISUAL_PACK_PATH)

	var feedback_config: Resource = load(HUB_FEEDBACK_CONFIG_SCRIPT).new()
	ResourceSaver.save(feedback_config, FEEDBACK_CONFIG_PATH)

	var config: Resource = load(BASE_HUB_CONFIG_SCRIPT).new()
	config.map_config = load(MAP_CONFIG_PATH)
	config.player_config = load(PLAYER_CONFIG_PATH)
	config.camera_config = load(CAMERA_CONFIG_PATH)
	config.navigation_config = load(NAVIGATION_CONFIG_PATH)
	config.status_ui_config = load(STATUS_UI_CONFIG_PATH)
	config.terminal_layout_config = load(TERMINAL_LAYOUT_CONFIG_PATH)
	config.visual_pack = load(VISUAL_PACK_PATH)
	config.feedback_config = load(FEEDBACK_CONFIG_PATH)
	ResourceSaver.save(config, CONFIG_PATH)
	return load(CONFIG_PATH)


func _write_stations(icon_texture: Texture2D) -> Dictionary:
	var definitions := {
		"launch": ["出发平台", "开始下一次正式飞行。", "开始飞行", "start_run", Rect2(0, 0, TILE_SIZE, TILE_SIZE), Color(0.0, 0.95, 0.58)],
		"hangar": ["机库", "选择飞船，购买新的机体。", "进入机库", "hangar", Rect2(TILE_SIZE, 0, TILE_SIZE, TILE_SIZE), Color(0.38, 0.56, 1.0)],
		"skill_terminal": ["技能终端", "选择携带技能树，解锁技能树和槽位。", "使用技能终端", "skill_terminal", Rect2(TILE_SIZE * 2, 0, TILE_SIZE, TILE_SIZE), Color(1.0, 0.28, 0.42)],
		"mission_board": ["任务板", "查看阶段目标和挑战目标。", "查看任务板", "mission_board", Rect2(TILE_SIZE * 3, 0, TILE_SIZE, TILE_SIZE), Color(1.0, 0.82, 0.2)],
		"workshop": ["改装间", "购买永久加成，强化基础性能。", "进入改装间", "workshop", Rect2(TILE_SIZE * 4, 0, TILE_SIZE, TILE_SIZE), Color(0.75, 0.45, 1.0)],
	}
	var result := {}
	for id in definitions.keys():
		var item: Array = definitions[id]
		var station: Resource = _station_script.new()
		station.id = StringName(id)
		station.display_name = String(item[0])
		station.description = String(item[1])
		station.prompt = String(item[2])
		station.action = String(item[3])
		station.accent_color = item[5]
		var icon := AtlasTexture.new()
		icon.atlas = icon_texture
		icon.region = item[4]
		station.icon_texture = icon
		var station_path := "res://data/meta/base_hub/stations/%s.tres" % id
		ResourceSaver.save(station, station_path)
		result[id] = load(station_path)
	return result


func _write_scene(config: Resource, stations: Dictionary) -> void:
	var root := Node2D.new()
	root.name = "BaseHubSide2D"
	root.set_script(load(BASE_HUB_SCRIPT))
	root.config = config
	root.catalog = load("res://data/content/content_catalog_2d.tres")

	_add_background(root, config)

	var map := Node2D.new()
	map.name = "Map"
	root.add_child(map)

	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(TILESET_PATH)
	map.add_child(ground)
	_paint_map(ground)

	var interactables := Node2D.new()
	interactables.name = "Interactables"
	root.add_child(interactables)
	_add_interactable(interactables, "Hangar", stations.hangar, Vector2(256, 392), Vector2(128, 112))
	_add_interactable(interactables, "MissionBoard", stations.mission_board, Vector2(544, 392), Vector2(128, 112))
	_add_interactable(interactables, "LaunchPad", stations.launch, Vector2(768, 392), Vector2(128, 112))
	_add_interactable(interactables, "SkillTerminal", stations.skill_terminal, Vector2(1056, 392), Vector2(128, 112))
	_add_interactable(interactables, "Workshop", stations.workshop, Vector2(1312, 392), Vector2(128, 112))

	var player := CharacterBody2D.new()
	player.name = "Player"
	player.set_script(load(BASE_HUB_PLAYER_SCRIPT))
	var player_config := config.get(&"player_config") as Resource
	var camera_config := config.get(&"camera_config") as Resource
	player.position = player_config.get(&"start_position")
	root.add_child(player)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	player.add_child(sprite)
	var collision := CollisionShape2D.new()
	collision.name = "Collision"
	var capsule := CapsuleShape2D.new()
	capsule.radius = 8.0
	capsule.height = 30.0
	collision.shape = capsule
	player.add_child(collision)

	var camera := Camera2D.new()
	camera.name = "Camera"
	camera.position = player_config.get(&"start_position")
	camera.zoom = camera_config.get(&"zoom")
	camera.enabled = true
	root.add_child(camera)

	var progression := Node.new()
	progression.name = "ProgressionRepository"
	progression.set_script(load("res://scripts/meta/progression_repository_2d.gd"))
	root.add_child(progression)

	_add_ui(root)
	_set_owner_recursive(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, SCENE_PATH)
	root.free()


func _paint_map(ground: TileMapLayer) -> void:
	for y in range(1, MAP_SIZE.y - 1):
		for x in range(1, MAP_SIZE.x - 1):
			if y >= 14:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(1, 0))
			elif y == 13:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))
			elif y % 3 == 1 and x % 4 == 0:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	for y in range(MAP_SIZE.y):
		ground.set_cell(Vector2i(0, y), 0, Vector2i(3, 0))
		ground.set_cell(Vector2i(MAP_SIZE.x - 1, y), 0, Vector2i(3, 0))
	for rect in [
		Rect2i(5, 9, 7, 4),
		Rect2i(14, 9, 6, 4),
		Rect2i(22, 8, 6, 5),
		Rect2i(31, 9, 7, 4),
		Rect2i(40, 9, 5, 4),
	]:
		_paint_rect(ground, rect, Vector2i(4, 0))
	for item in [
		[Vector2i(8, 11), Vector2i(5, 0)],
		[Vector2i(17, 11), Vector2i(6, 0)],
		[Vector2i(25, 10), Vector2i(4, 0)],
		[Vector2i(34, 11), Vector2i(6, 0)],
		[Vector2i(41, 11), Vector2i(7, 0)],
	]:
		ground.set_cell(item[0], 0, item[1])
		ground.set_cell(item[0] + Vector2i(1, 0), 0, item[1])


func _paint_rect(ground: TileMapLayer, rect: Rect2i, atlas: Vector2i) -> void:
	for y in range(rect.position.y, rect.position.y + rect.size.y):
		for x in range(rect.position.x, rect.position.x + rect.size.x):
			ground.set_cell(Vector2i(x, y), 0, atlas)


func _add_interactable(parent: Node, node_name: String, station: Resource, position: Vector2, size: Vector2) -> void:
	var color: Color = station.accent_color
	var area := Area2D.new()
	area.name = node_name
	area.position = position
	area.set_script(load(BASE_HUB_INTERACTABLE_SCRIPT))
	area.station = station
	parent.add_child(area)

	var icon := Sprite2D.new()
	icon.name = "Icon"
	icon.texture = station.icon_texture
	icon.modulate = color
	area.add_child(icon)

	var collision := CollisionShape2D.new()
	collision.name = "Collision"
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	area.add_child(collision)

	var label := Label.new()
	label.name = "Label"
	label.position = Vector2(-size.x * 0.5, size.y * 0.5 + 8.0)
	label.custom_minimum_size = Vector2(size.x, 28)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = station.display_name
	label.add_theme_color_override("font_color", color)
	area.add_child(label)


func _add_ui(root: Node) -> void:
	var ui := CanvasLayer.new()
	ui.name = "UI"
	root.add_child(ui)

	var root_control := Control.new()
	root_control.name = "Root"
	root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(root_control)

	var status_panel := PanelContainer.new()
	status_panel.name = "StatusPanel"
	status_panel.position = Vector2(32, 24)
	status_panel.custom_minimum_size = Vector2(420, 44)
	status_panel.add_theme_stylebox_override("panel", load("res://scenes/ui/styles/vi_screen_panel.tres"))
	root_control.add_child(status_panel)
	var status_margin := MarginContainer.new()
	status_margin.name = "Margin"
	status_margin.add_theme_constant_override("margin_left", 16)
	status_margin.add_theme_constant_override("margin_right", 16)
	status_margin.add_theme_constant_override("margin_top", 8)
	status_margin.add_theme_constant_override("margin_bottom", 8)
	status_panel.add_child(status_margin)
	var status_label := Label.new()
	status_label.name = "StatusLabel"
	status_label.add_theme_font_override("font", load("res://assets/ui/fonts/de_line.ttf"))
	status_label.add_theme_color_override("font_color", Color(0.0, 0.93, 0.58))
	status_margin.add_child(status_label)

	var prompt_panel := PanelContainer.new()
	prompt_panel.name = "PromptPanel"
	prompt_panel.position = Vector2(32, 900)
	prompt_panel.custom_minimum_size = Vector2(560, 96)
	prompt_panel.add_theme_stylebox_override("panel", load("res://scenes/ui/styles/vi_screen_panel.tres"))
	root_control.add_child(prompt_panel)
	var prompt_margin := MarginContainer.new()
	prompt_margin.name = "Margin"
	prompt_margin.add_theme_constant_override("margin_left", 16)
	prompt_margin.add_theme_constant_override("margin_right", 16)
	prompt_margin.add_theme_constant_override("margin_top", 10)
	prompt_margin.add_theme_constant_override("margin_bottom", 10)
	prompt_panel.add_child(prompt_margin)
	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	prompt_margin.add_child(vbox)
	var prompt_label := Label.new()
	prompt_label.name = "PromptLabel"
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.add_theme_font_override("font", load("res://assets/ui/fonts/de_line.ttf"))
	prompt_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	vbox.add_child(prompt_label)

	var terminal_host := Control.new()
	terminal_host.name = "TerminalHost"
	terminal_host.set_anchors_preset(Control.PRESET_FULL_RECT)
	terminal_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_control.add_child(terminal_host)


func _add_background(root: Node, config: Resource) -> void:
	var layer := CanvasLayer.new()
	layer.name = "BackgroundLayer"
	layer.layer = -100
	root.add_child(layer)

	var background := ColorRect.new()
	background.name = "Background"
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var map_config := config.get(&"map_config") as Resource
	background.color = map_config.get(&"background_color")
	layer.add_child(background)


func _set_owner_recursive(node: Node, owner: Node) -> void:
	if node != owner:
		node.owner = owner
	for child in node.get_children():
		_set_owner_recursive(child, owner)
