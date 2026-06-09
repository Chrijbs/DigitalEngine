class_name BaseHubStationData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export var prompt := ""
@export var input_label := ""
@export_enum("collector", "core", "start_run", "hangar", "skill_terminal", "workshop", "mission_board", "preparation", "title") var action := "preparation"
@export var icon_texture: Texture2D
@export var tint_icon := true
@export var accent_color := Color(1, 1, 1)
@export_file("*.tscn") var target_scene_path := ""

@export_group("Facility Visual States")
@export var level_icon_textures: Array[Texture2D] = []
@export var level_accent_colors: Array[Color] = []

@export_group("Hub Focus")
@export var camera_zoom := Vector2.ZERO
@export var terminal_camera_zoom := Vector2.ZERO
@export var hover_camera_zoom_enabled := false
@export var camera_offset := Vector2(0.0, -72.0)
@export var panel_screen_offset := Vector2(24.0, -260.0)
@export var panel_size := Vector2(900.0, 520.0)


func icon_for_level(level: int) -> Texture2D:
	var index := _level_index(level, level_icon_textures.size())
	if index >= 0:
		var texture := level_icon_textures[index]
		if texture != null:
			return texture
	return icon_texture


func accent_for_level(level: int) -> Color:
	var index := _level_index(level, level_accent_colors.size())
	if index >= 0:
		return level_accent_colors[index]
	return accent_color


func _level_index(level: int, count: int) -> int:
	if count <= 0:
		return -1
	return clampi(level, 0, count - 1)
