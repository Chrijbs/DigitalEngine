extends PanelContainer
class_name EvolutionCard

signal clicked(index: int)

@onready var index_label: Label = $Margin/VBox/IndexLabel
@onready var title_label: Label = $Margin/VBox/TitleLabel
@onready var desc_label: Label = $Margin/VBox/DescLabel

var card_index: int = -1
var normal_style: StyleBoxFlat
var hover_style: StyleBoxFlat

@export var hover_border_color := Color(0.0, 0.85, 1.0, 0.95)
@export var hover_bg_color := Color(0.08, 0.12, 0.18, 0.9)

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	# Duplicate the style box so we don't modify the shared resource directly
	var base_style = get_theme_stylebox("panel")
	if base_style is StyleBoxFlat:
		normal_style = base_style.duplicate() as StyleBoxFlat
		hover_style = base_style.duplicate() as StyleBoxFlat
		# Make the border and background brighter for hover
		hover_style.border_color = hover_border_color
		hover_style.bg_color = hover_bg_color
		
		add_theme_stylebox_override("panel", normal_style)
		
		mouse_entered.connect(_on_mouse_entered)
		mouse_exited.connect(_on_mouse_exited)

func setup(index_str: String, choice: Dictionary) -> void:
	if index_label != null:
		index_label.text = "[ %s ]" % index_str
	if title_label != null:
		# Extract name without the index prefix if it exists
		var raw_name: String = String(choice.get("name", ""))
		if raw_name.begins_with("1 ") or raw_name.begins_with("2 ") or raw_name.begins_with("3 "):
			raw_name = raw_name.substr(2)
		title_label.text = raw_name
	if desc_label != null:
		desc_label.text = String(choice.get("desc", ""))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			clicked.emit(card_index)

func _on_mouse_entered() -> void:
	if hover_style != null:
		add_theme_stylebox_override("panel", hover_style)

func _on_mouse_exited() -> void:
	if normal_style != null:
		add_theme_stylebox_override("panel", normal_style)
