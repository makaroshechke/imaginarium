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
		
		# Отключаем собственную карту текущего голосующего игрока
		if card_data["player_id"] == current_player_id:
			if card_instance.has_method("set_disabled"):
				card_instance.set_disabled(true)
			elif "disabled" in card_instance:
				card_instance.disabled = true
		else:
			if card_instance.has_method("set_disabled"):
				card_instance.set_disabled(false)
			elif "disabled" in card_instance:
				card_instance.disabled = false
				
			if card_instance.has_signal("card_selected"):
				if card_instance.card_selected.is_connected(_on_card_selected):
					card_instance.card_selected.disconnect(_on_card_selected)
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
	if selected_card_id == -1:
		return
		
	var current_player = GameManager.players[GameManager.current_player_index]
	
	# Сохраняем голос игрока
	GameManager.votes[current_player["id"]] = selected_card_id
	selected_card_id = -1
	vote_button.disabled = true
	
	var total_players = GameManager.players.size()
		
	# Главное условие: если количество проголосовавших равно числу всех игроков
	if GameManager.votes.size() >= total_players:
		print("Все игроки проголосовали!")
		GameManager.calculate_round_scores()
		get_tree().change_scene_to_file("res://RoundResults.tscn")
	else:
		# Переходим к следующему игроку ПО КРУГУ
		GameManager.current_player_index = (GameManager.current_player_index + 1) % total_players
		update_voter_ui()
		render_played_cards()
