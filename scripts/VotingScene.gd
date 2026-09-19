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
	
	var is_leader = (GameManager.current_player_index == GameManager.current_leader_index)
	if is_leader:
		voter_name_label.text = "Очередь голосовать: " + str(current_player["name"]) + " (Ведущий)"
	else:
		voter_name_label.text = "Очередь голосовать: " + str(current_player["name"])

func render_played_cards() -> void:
	selected_card_id = -1
	vote_button.disabled = true
	
	for child in cards_container.get_children():
		child.queue_free()
		
	var current_player = GameManager.players[GameManager.current_player_index]
	var current_player_id = current_player["id"]
	
	for card_data in GameManager.played_cards:
		var card_instance = CARD_SCENE.instantiate()
		cards_container.add_child(card_instance)
		
		if card_instance.has_method("setup"):
			card_instance.setup(card_data["card_id"])
		
		# Если эта карта принадлежит текущему голосующему (в т.ч. Ведущему) — отключаем её
		if card_data["player_id"] == current_player_id:
			if card_instance.has_method("set_disabled"):
				card_instance.set_disabled(true)
			elif "disabled" in card_instance:
				card_instance.disabled = true
		else:
			# Для всех ЧУЖИХ карт разблокируем выбор и подключаем клик
			if card_instance.has_method("set_disabled"):
				card_instance.set_disabled(false)
			elif "disabled" in card_instance:
				card_instance.disabled = false
				
			if card_instance.has_signal("card_selected"):
				# Отключаем старые соединения, если они были, чтобы не дублировать
				if card_instance.card_selected.is_connected(_on_card_selected):
					card_instance.card_selected.disconnect(_on_card_selected)
				card_instance.card_selected.connect(_on_card_selected)

func _on_card_selected(id: int, card_node: Control) -> void:
	selected_card_id = id
	
	# Снимаем выделение со всех карт в контейнере
	for child in cards_container.get_children():
		if child.has_method("deselect_card"):
			child.deselect_card()
			
	# Выделяем нажатую карту
	if card_node.has_method("select_card"):
		card_node.select_card()
	
	vote_button.disabled = false

func _on_vote_pressed() -> void:
	if selected_card_id == -1:
		return
		
	var current_player = GameManager.players[GameManager.current_player_index]
	
	# 1. Записываем голос
	GameManager.votes[current_player["id"]] = selected_card_id
	selected_card_id = -1
	vote_button.disabled = true
	
	# 2. Следующий игрок строго по очереди
	var total_players = GameManager.players.size()
	var next_player_index = GameManager.current_player_index + 1
		
	# 3. Если все игроки (включая Ведущего) проголосовали
	if GameManager.votes.size() >= total_players or next_player_index >= total_players:
		print("Все игроки проголосовали! Переход к результатам...")
		GameManager.calculate_round_scores()
		get_tree().change_scene_to_file("res://RoundResults.tscn")
	else:
		# Переключаем игрока и перерисовываем карту прямо в этой сцене
		GameManager.current_player_index = next_player_index
		update_voter_ui()
		render_played_cards()
