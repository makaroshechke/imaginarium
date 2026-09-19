extends Control

const CARD_SCENE = preload("res://Card.tscn")

@onready var voter_name_label: Label = $VBoxContainer/VoterNameText
@onready var association_label: Label = $VBoxContainer/AssociationText
@onready var cards_container: HBoxContainer = $VBoxContainer/ScrollContainer/HBoxContainer
@onready var vote_button: Button = $VBoxContainer/Button

var selected_card_id: int = -1

func _ready() -> void:
	vote_button.disabled = true
	vote_button.pressed.connect(_on_vote_pressed)
	
	association_label.text = "Ассоциация: \"" + str(GameManager.current_association) + "\""
	
	update_voter_ui()
	render_played_cards()

func update_voter_ui() -> void:
	var current_player = GameManager.players[GameManager.current_player_index]
	voter_name_label.text = "Очередь голосовать: " + str(current_player["name"])

func render_played_cards() -> void:
	for child in cards_container.get_children():
		child.queue_free()
		
	var current_player = GameManager.players[GameManager.current_player_index]
	var current_player_id = current_player["id"]
	
	for card_data in GameManager.played_cards:
		var card_instance = CARD_SCENE.instantiate()
		cards_container.add_child(card_instance)
		
		if card_instance.has_method("setup"):
			card_instance.setup(card_data["card_id"])
		
		# Запрещаем выбирать собственную карту
		if card_data["player_id"] == current_player_id:
			if card_instance.has_method("set_disabled"):
				card_instance.set_disabled(true)
			elif "disabled" in card_instance:
				card_instance.disabled = true
		else:
			if card_instance.has_signal("card_selected"):
				card_instance.card_selected.connect(_on_card_selected)

func _on_card_selected(id: int, card_node: Control) -> void:
	selected_card_id = id
	
	for child in cards_container.get_children():
		if child.has_method("deselect_card"):
			child.deselect_card()
			
	if card_node.has_method("select_card"):
		card_node.select_card()
	
	vote_button.disabled = false

func _on_vote_pressed() -> void:
	var current_player = GameManager.players[GameManager.current_player_index]
	
	# 1. Сохраняем голос текущего игрока
	GameManager.votes[current_player["id"]] = selected_card_id
	selected_card_id = -1
	vote_button.disabled = true
	
	# 2. Ищем следующий ID игрока по порядку (0, 1, 2...)
	var total_players = GameManager.players.size()
	var next_player_index = GameManager.current_player_index + 1
	
	# Пропускаем Ведущего, если следующий индекс указывает на него
	if next_player_index == GameManager.current_leader_index:
		next_player_index += 1
		
	# 3. Проверяем, закончили ли мы голосование
	# Голосование окончено, если проголосовали все обычные игроки (всего игроков минус 1)
	if GameManager.votes.size() >= (total_players - 1) or next_player_index >= total_players:
		print("Все игроки проголосовали! Переход к результатам...")
		GameManager.calculate_round_scores()
		get_tree().change_scene_to_file("res://RoundResults.tscn")
	else:
		# ОСТАЕМСЯ В ЭТОЙ ЖЕ СЦЕНЕ: просто переключаем индекс и обновляем UI для следующего игрока
		GameManager.current_player_index = next_player_index
		update_voter_ui()
		render_played_cards()
