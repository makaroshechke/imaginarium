extends Control

@onready var label_title: Label = $VBoxContainer/CurrentPlayerText
@onready var next_button: Button = $VBoxContainer/Button

func _ready() -> void:
	var current_player = GameManager.players[GameManager.current_player_index]
	label_title.text = current_player["name"] + ", возьмите устройство!\nВаш ход"
	
	next_button.pressed.connect(_on_next_pressed)

func _on_next_pressed() -> void:
	get_tree().change_scene_to_file("res://PlayerCardSelect.tscn")
