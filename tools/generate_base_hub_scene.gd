extends SceneTree

const TILE_SIZE := 32
const MAP_SIZE := Vector2i(34, 20)

const BASE_HUB_CONFIG_SCRIPT := "res://scripts/data/base_hub_config_2d.gd"
const BASE_HUB_STATION_SCRIPT := "res://scripts/data/base_hub_station_data_2d.gd"
const BASE_HUB_SCRIPT := "res://scripts/meta/base_hub_2d.gd"
const BASE_HUB_PLAYER_SCRIPT := "res://scripts/meta/base_hub_player_2d.gd"
const BASE_HUB_INTERACTABLE_SCRIPT := "res://scripts/meta/base_hub_interactable_2d.gd"

const TILE_PNG_PATH := "res://assets/meta/base_hub/base_hub_tiles.png"
const ICON_PNG_PATH := "res://assets/meta/base_hub/base_hub_icons.png"
const TILE_TEXTURE_PATH := "res://data/meta/base_hub/base_hub_tiles_texture.tres"
const ICON_TEXTURE_PATH := "res://data/meta/base_hub/base_hub_icons_texture.tres"
const TILESET_PATH := "res://data/meta/base_hub/base_hub_tileset.tres"
const CONFIG_PATH := "res://data/meta/base_hub/base_hub_default.tres"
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
		"res://data/meta/base_hub/stations",
		"res://data/meta/base_hub/icons",
		"res://scenes/meta",
	]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))


func _write_placeholder_tiles() -> Texture2D:
	var image := Image.create(TILE_SIZE * 8, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_draw_tile(image, 0, Color(0.035, 0.04, 0.06), Color(0.09, 0.11, 0.16))
	_draw_tile(image, 1, Color(0.02, 0.025, 0.04), Color(0.24, 0.3, 0.46))
	_draw_tile(image, 2, Color(0.025, 0.08, 0.085), Color(0.0, 0.9, 0.58))
	_draw_tile(image, 3, Color(0.055, 0.045, 0.09), Color(0.39, 0.55, 1.0))
	_draw_tile(image, 4, Color(0.075, 0.04, 0.065), Color(1.0, 0.28, 0.42))
	_draw_tile(image, 5, Color(0.075, 0.06, 0.02), Color(1.0, 0.84, 0.22))
	_draw_tile(image, 6, Color(0.04, 0.065, 0.045), Color(0.38, 1.0, 0.34))
	_draw_tile(image, 7, Color(0.065, 0.04, 0.085), Color(0.78, 0.45, 1.0))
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
	var image := Image.create(TILE_SIZE * 6, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var colors: Array[Color] = [
		Color(0.0, 0.95, 0.58),
		Color(0.38, 0.56, 1.0),
		Color(1.0, 0.28, 0.42),
		Color(1.0, 0.82, 0.2),
		Color(0.75, 0.45, 1.0),
		Color(0.9, 0.95, 1.0),
	]
	for i in range(6):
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
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for i in range(8):
		source.create_tile(Vector2i(i, 0))
	tile_set.add_source(source, 0)
	ResourceSaver.save(tile_set, TILESET_PATH)
	return load(TILESET_PATH)


func _write_config() -> Resource:
	var script := load(BASE_HUB_CONFIG_SCRIPT)
	var config: Resource = script.new()
	config.tile_set = load(TILESET_PATH)
	config.map_size = MAP_SIZE
	config.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	config.player_start_position = Vector2(17 * TILE_SIZE, 11 * TILE_SIZE)
	config.movement_bounds = Rect2(Vector2(TILE_SIZE * 2, TILE_SIZE * 2), Vector2(TILE_SIZE * 30, TILE_SIZE * 16))
	config.fallback_player_texture = load("res://assets/kenney/space_shooter/player_ship.png")
	config.player_sprite_scale = Vector2(0.75, 0.75)
	ResourceSaver.save(config, CONFIG_PATH)
	return load(CONFIG_PATH)


func _write_stations(icon_texture: Texture2D) -> Dictionary:
	var definitions := {
		"launch": ["出发平台", "开始下一次正式飞行。", "开始飞行", "start_run", Rect2(0, 0, TILE_SIZE, TILE_SIZE), Color(0.0, 0.95, 0.58)],
		"hangar": ["机库", "选择飞船，购买新的机体。", "进入机库", "shop_ships", Rect2(TILE_SIZE, 0, TILE_SIZE, TILE_SIZE), Color(0.38, 0.56, 1.0)],
		"skill_terminal": ["技能终端", "选择携带技能树，解锁技能树和槽位。", "使用技能终端", "shop_trees", Rect2(TILE_SIZE * 2, 0, TILE_SIZE, TILE_SIZE), Color(1.0, 0.28, 0.42)],
		"mission_board": ["任务板", "查看阶段目标、挑战目标和基地设施。", "查看任务板", "hub", Rect2(TILE_SIZE * 3, 0, TILE_SIZE, TILE_SIZE), Color(1.0, 0.82, 0.2)],
		"workshop": ["改装间", "购买永久加成，强化基础性能。", "进入改装间", "shop_permanent", Rect2(TILE_SIZE * 4, 0, TILE_SIZE, TILE_SIZE), Color(0.75, 0.45, 1.0)],
		"settings": ["设置终端", "调整音量和显示设置。", "打开设置", "settings", Rect2(TILE_SIZE * 5, 0, TILE_SIZE, TILE_SIZE), Color(0.9, 0.95, 1.0)],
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
		var icon_path := "res://data/meta/base_hub/icons/%s_icon.tres" % id
		ResourceSaver.save(icon, icon_path)
		station.icon_texture = load(icon_path)
		var station_path := "res://data/meta/base_hub/stations/%s.tres" % id
		ResourceSaver.save(station, station_path)
		result[id] = load(station_path)
	return result


func _write_scene(config: Resource, stations: Dictionary) -> void:
	var root := Node2D.new()
	root.name = "BaseHub2D"
	root.set_script(load(BASE_HUB_SCRIPT))
	root.config = config
	root.catalog = load("res://data/content/content_catalog_2d.tres")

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
	_add_interactable(interactables, "LaunchPad", stations.launch, Vector2(544, 192), Vector2(112, 80))
	_add_interactable(interactables, "Hangar", stations.hangar, Vector2(224, 224), Vector2(128, 96))
	_add_interactable(interactables, "SkillTerminal", stations.skill_terminal, Vector2(832, 224), Vector2(128, 96))
	_add_interactable(interactables, "MissionBoard", stations.mission_board, Vector2(224, 480), Vector2(128, 96))
	_add_interactable(interactables, "Workshop", stations.workshop, Vector2(832, 480), Vector2(128, 96))
	_add_interactable(interactables, "SettingsTerminal", stations.settings, Vector2(544, 512), Vector2(112, 80))

	var player := CharacterBody2D.new()
	player.name = "Player"
	player.set_script(load(BASE_HUB_PLAYER_SCRIPT))
	player.position = config.player_start_position
	root.add_child(player)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	player.add_child(sprite)
	var collision := CollisionShape2D.new()
	collision.name = "Collision"
	var circle := CircleShape2D.new()
	circle.radius = 14.0
	collision.shape = circle
	player.add_child(collision)

	var camera := Camera2D.new()
	camera.name = "Camera"
	camera.position = Vector2(544, 320)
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
	for y in range(MAP_SIZE.y):
		for x in range(MAP_SIZE.x):
			var atlas := Vector2i(0, 0)
			if x == 0 or y == 0 or x == MAP_SIZE.x - 1 or y == MAP_SIZE.y - 1:
				atlas = Vector2i(1, 0)
			ground.set_cell(Vector2i(x, y), 0, atlas)
	for rect in [
		Rect2i(14, 4, 6, 3),
		Rect2i(4, 6, 6, 4),
		Rect2i(24, 6, 6, 4),
		Rect2i(4, 14, 6, 4),
		Rect2i(24, 14, 6, 4),
		Rect2i(14, 15, 6, 3),
		Rect2i(7, 10, 20, 2),
		Rect2i(16, 6, 2, 10),
	]:
		_paint_rect(ground, rect, Vector2i(2, 0))
	for item in [
		[Vector2i(16, 5), Vector2i(6, 0)],
		[Vector2i(6, 8), Vector2i(3, 0)],
		[Vector2i(26, 8), Vector2i(4, 0)],
		[Vector2i(6, 16), Vector2i(5, 0)],
		[Vector2i(26, 16), Vector2i(7, 0)],
		[Vector2i(16, 16), Vector2i(3, 0)],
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
	prompt_panel.position = Vector2(32, 560)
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


func _set_owner_recursive(node: Node, owner: Node) -> void:
	if node != owner:
		node.owner = owner
	for child in node.get_children():
		_set_owner_recursive(child, owner)
