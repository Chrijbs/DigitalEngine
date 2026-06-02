class_name BaseHubConfig2D
extends Resource

@export_group("Map")
@export var tile_set: TileSet
@export var map_size := Vector2i(34, 20)
@export var tile_size := Vector2i(32, 32)
@export var player_start_position := Vector2(544, 320)
@export var movement_bounds := Rect2(Vector2(64, 64), Vector2(960, 512))

@export_group("Player")
@export var fallback_player_texture: Texture2D
@export var player_speed := 260.0
@export var player_sprite_scale := Vector2.ONE

@export_group("Scenes")
@export_file("*.tscn") var main_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var preparation_scene_path := "res://scenes/ui/preparation_screen_2d.tscn"
@export_file("*.tscn") var settings_scene_path := "res://scenes/ui/settings_screen_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"

@export_group("UI")
@export var prompt_prefix := "E / Enter"
@export var status_format := "金币 %05d   最高分 %06d"
@export_multiline var idle_prompt := "WASD / 方向键移动\n靠近终端后按 E / Enter 交互"
@export_multiline var facility_prompt_format := "%s  %s\n%s"
