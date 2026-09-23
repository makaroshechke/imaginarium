extends Control

@onready var results_container: VBoxContainer = $VBoxContainer/VBoxContainer
@onready var next_round_button: Button = $VBoxContainer/Button

func _ready() -> void:
	next_round_button.pressed.connect(_on_next_round_pressed)
	display_round_results()

func display_round_results() -> void:
	for child in results_container.get_children():
		child.queue_free()
		
	var leader_id = GameManager.players[GameManager.current_leader_index]["id"]
	var leader_name = GameManager.players[GameManager.current_leader_index]["name"]
	
	var info_label = Label.new()
	info_label.text = "Ведущий: " + leader_name + "\nАссоциация: \"" + GameManager.current_association + "\""
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	results_container.add_child(info_label)
	
	results_container.add_child(HSeparator.new())
	
	for player in GameManager.players:
		var p_id = player["id"]
		var added_score = GameManager.last_round_score_changes.get(p_id, 0)
		
		var player_info = Label.new()
		var text = str(player["name"]) + ": " + str(player["score"]) + " очков ("
		if added_score >= 0:
			text += "+" + str(added_score)
		else:
			text += str(added_score)
		text += " за раунд)"
		
		if p_id == leader_id:
			text += " — [Ведущий]"
		else:
			var voted_card = GameManager.votes.get(p_id, -1)
			if voted_card == GameManager.leader_selected_card:
				text += " — [Угадал карту!]"
			else:
				text += " — [Не угадал]"
				
		player_info.text = text
		results_container.add_child(player_info)

	# Если игра окончена — меняем текст кнопки на "Главное меню"
	if GameManager.is_game_over():
		next_round_button.text = "Главное меню"

func _on_next_round_pressed() -> void:
	if GameManager.is_game_over():
		# Игра завершена: переходим в главное меню
		get_tree().change_scene_to_file("res://MainMenu.tscn")
	else:
		# Игра продолжается: подготавливаем следующий раунд
		GameManager.prepare_next_round()
		get_tree().change_scene_to_file("res://LeaderTurnStart.tscn")
