extends Control
class_name EvolutionScreen

@onready var card_1: EvolutionCard = $CenterContainer/VBoxContainer/ChoicesContainer/Card1
@onready var card_2: EvolutionCard = $CenterContainer/VBoxContainer/ChoicesContainer/Card2
@onready var card_3: EvolutionCard = $CenterContainer/VBoxContainer/ChoicesContainer/Card3

func set_choices(choices: Array) -> void:
	if choices.size() < 3:
		return
	card_1.setup("1", choices[0])
	card_2.setup("2", choices[1])
	card_3.setup("3", choices[2])
