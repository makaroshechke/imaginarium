extends Control

const CARD_SCENE = preload("res://Card.tscn")

@onready var association_label: Label = $VBoxContainer/AssociationText # Показывает текст ассоциации
@onready var cards_container: HBoxContainer = $VBoxContainer/ScrollContainer/HBoxContainer
@onready var confirm_button: Button = $VBoxContainer/ConfirmButton

var selected_card_id: int = -1

func _ready() -> void:
	confirm_button.disabled = true
	confirm_button.pressed.connect(_on_confirm_pressed)
	
	# Отображаем подсказку-ассоциацию от ведущего
	association_label.text = "Ассоциация: \"" + GameManager.current_association + "\""
	
	render_player_cards()

func render_player_cards() -> void:
	for child in cards_container.get_children():
		child.queue_free()
		
	var current_player = GameManager.players[GameManager.current_player_index]
	
	for card_id in current_player["cards"]:
		var card_instance = CARD_SCENE.instantiate()
		cards_container.add_child(card_instance)
		card_instance.setup(card_id)
		card_instance.card_selected.connect(_on_card_selected)

func _on_card_selected(id: int, card_node: Control) -> void:
	selected_card_id = id
	
	for child in cards_container.get_children():
		child.deselect_card()
	card_node.select_card()
	
	confirm_button.disabled = false

func _on_confirm_pressed() -> void:
	var current_player = GameManager.players[GameManager.current_player_index]
	
	# Сохраняем карту игрока и удаляем из руки
	GameManager.played_cards.append({
		"player_id": current_player["id"],
		"card_id": selected_card_id
	})
	current_player["cards"].erase(selected_card_id)
	
	# Переходим к следующему игроку
	var next_player_index = (GameManager.current_player_index + 1) % GameManager.players.size()
	
	# Если круг сброса карт завершился и вернулся к Ведущему:
	if next_player_index == GameManager.current_leader_index:
		# 1. Перемешиваем карты на столе
		GameManager.played_cards.shuffle()
		
		# 2. Сбрасываем индекс на Ведущего (Игрок 1 / индекс 0) для НАЧАЛА ГОЛОСОВАНИЯ
		GameManager.current_player_index = GameManager.current_leader_index
		
		# 3. Переходим НАПРЯМУЮ в сцену голосования
		get_tree().change_scene_to_file("res://VotingScene.tscn")
	else:
		# Если выложили ещё не все — передаем устройство следующему игроку для выбора карты из руки
		GameManager.current_player_index = next_player_index
		get_tree().change_scene_to_file("res://PlayerTurnStart.tscn")
