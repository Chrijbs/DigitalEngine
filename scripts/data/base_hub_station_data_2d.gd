class_name BaseHubStationData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var prompt := ""
@export_enum("start_run", "preparation", "shop_ships", "shop_trees", "shop_permanent", "hub", "settings", "title") var action := "preparation"
@export var icon_texture: Texture2D
@export var accent_color := Color(1, 1, 1)
@export_file("*.tscn") var target_scene_path := ""
