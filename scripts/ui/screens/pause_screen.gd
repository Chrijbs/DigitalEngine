extends Control
class_name PauseScreen

signal menu_requested()

@onready var prompt_label: Label = $CenterContainer/VBoxContainer/PromptLabel
@onready var vbox: VBoxContainer = $CenterContainer/VBoxContainer

var menu_button: Button
var pulse_time := 0.0

func _ready() -> void:
	# Create and style a "Return to Base" button programmatically
	menu_button = Button.new()
	menu_button.text = "回到基地 (主菜单)"
	menu_button.custom_minimum_size = Vector2(240, 42)
	menu_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	# Create custom style box
	var style_normal := StyleBoxFlat.new()
	style_normal.bg_color = Color(0.08, 0.12, 0.2, 0.6)
	style_normal.border_color = Color(0.2, 0.6, 1.0, 0.8) # neon blue
	style_normal.border_width_left = 1
	style_normal.border_width_top = 1
	style_normal.border_width_right = 1
	style_normal.border_width_bottom = 1
	style_normal.corner_radius_top_left = 6
	style_normal.corner_radius_top_right = 6
	style_normal.corner_radius_bottom_right = 6
	style_normal.corner_radius_bottom_left = 6
	
	var style_hover := style_normal.duplicate() as StyleBoxFlat
	style_hover.bg_color = Color(0.12, 0.18, 0.3, 0.8)
	style_hover.border_color = Color(0.0, 0.85, 1.0, 0.95) # cyan glow
	
	var style_pressed := style_normal.duplicate() as StyleBoxFlat
	style_pressed.bg_color = Color(0.05, 0.08, 0.15, 0.9)
	style_pressed.border_color = Color(0.0, 0.85, 1.0, 0.95)
	style_pressed.border_width_left = 2
	style_pressed.border_width_top = 2
	style_pressed.border_width_right = 2
	style_pressed.border_width_bottom = 2
	
	menu_button.add_theme_stylebox_override("normal", style_normal)
	menu_button.add_theme_stylebox_override("hover", style_hover)
	menu_button.add_theme_stylebox_override("pressed", style_pressed)
	menu_button.add_theme_color_override("font_color", Color(0.72, 0.85, 1.0))
	menu_button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	menu_button.add_theme_font_size_override("font_size", 16)
	
	vbox.add_child(menu_button)
	menu_button.pressed.connect(func(): menu_requested.emit())

func _process(delta: float) -> void:
	if visible:
		pulse_time += delta
		var alpha := 0.4 + 0.6 * (0.5 + 0.5 * sin(pulse_time * 5.0))
		if prompt_label != null:
			prompt_label.modulate.a = alpha
