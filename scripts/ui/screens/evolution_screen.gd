extends Control
class_name EvolutionScreen

signal choice_selected(index: int)

@onready var card_1: EvolutionCard = $CenterContainer/VBoxContainer/ChoicesContainer/Card1
@onready var card_2: EvolutionCard = $CenterContainer/VBoxContainer/ChoicesContainer/Card2
@onready var card_3: EvolutionCard = $CenterContainer/VBoxContainer/ChoicesContainer/Card3

func _ready() -> void:
	card_1.card_index = 0
	card_2.card_index = 1
	card_3.card_index = 2
	
	card_1.clicked.connect(_on_card_clicked)
	card_2.clicked.connect(_on_card_clicked)
	card_3.clicked.connect(_on_card_clicked)

func set_choices(choices: Array) -> void:
	if choices.size() < 3:
		return
	card_1.setup("1", choices[0])
	card_2.setup("2", choices[1])
	card_3.setup("3", choices[2])

func _on_card_clicked(index: int) -> void:
	choice_selected.emit(index)
