extends PanelContainer
class_name EvolutionCard

@onready var index_label: Label = $Margin/VBox/IndexLabel
@onready var title_label: Label = $Margin/VBox/TitleLabel
@onready var desc_label: Label = $Margin/VBox/DescLabel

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
