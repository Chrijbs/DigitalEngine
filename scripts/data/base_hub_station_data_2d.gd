class_name BaseHubStationData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var prompt := ""
@export_enum("start_run", "hangar", "skill_terminal", "workshop", "mission_board", "preparation", "title") var action := "preparation"
@export var icon_texture: Texture2D
@export var accent_color := Color(1, 1, 1)
@export_file("*.tscn") var target_scene_path := ""
