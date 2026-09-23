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
	
	# Сохраняем выложенную карту и удаляем из руки игрока
	GameManager.played_cards.append({
		"player_id": current_player["id"],
		"card_id": selected_card_id
	})
	current_player["cards"].erase(selected_card_id)
	
	# Следующий игрок по кругу
	var next_player_index = (GameManager.current_player_index + 1) % GameManager.players.size()
	
	# Если круг сброса вернулся к Ведущему — значит, ВСЕ игроки выложили карты!
	if next_player_index == GameManager.current_leader_index:
		# Перемешиваем карты на столе
		GameManager.played_cards.shuffle()
		
		# Первым в этом раунде голосует Ведущий (его индекс = current_leader_index)
		GameManager.current_player_index = GameManager.current_leader_index
		
		# Переходим к голосованию
		get_tree().change_scene_to_file("res://VotingScene.tscn")
	else:
		GameManager.current_player_index = next_player_index
		get_tree().change_scene_to_file("res://PlayerTurnStart.tscn")
