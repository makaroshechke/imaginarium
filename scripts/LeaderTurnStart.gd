extends Control

@onready var label_title: Label = $VBoxContainer/PlayerNameLabel # Текст сообщения
@onready var next_button: Button = $VBoxContainer/Button # Кнопка "Вперед!"

func _ready() -> void:
	# Получаем имя текущего ведущего из GameManager
	var leader_name = GameManager.players[GameManager.current_leader_index]["name"]
	label_title.text = leader_name + ", возьмите устройство!\nВы ведущий"
	
	next_button.pressed.connect(_on_next_pressed)

func _on_next_pressed() -> void:
	get_tree().change_scene_to_file("res://LeaderCardSelect.tscn")
