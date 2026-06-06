class_name BaseHubStationData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var prompt := ""
@export var input_label := ""
@export_enum("collector", "start_run", "hangar", "skill_terminal", "workshop", "mission_board", "preparation", "title") var action := "preparation"
@export var icon_texture: Texture2D
@export var tint_icon := true
@export var accent_color := Color(1, 1, 1)
@export_file("*.tscn") var target_scene_path := ""

@export_group("Hub Focus")
@export var camera_zoom := Vector2.ZERO
@export var camera_offset := Vector2(0.0, -72.0)
@export var panel_screen_offset := Vector2(24.0, -260.0)
@export var panel_size := Vector2(900.0, 520.0)
