extends Node


func _ready() -> void:
	print("=== ТЕСТ SAVE MANAGER ===")

	_create_test_data()

	print("До сохранения:")
	_print_game_data()

	SaveManager.save_game()

	_clear_data()

	print("После очистки:")
	_print_game_data()

	SaveManager.load_game()

	print("После загрузки:")
	_print_game_data()


func _create_test_data() -> void:
	GameManager.total_players_count = 3
	GameManager.rounds_played = 4
	GameManager.current_leader_index = 1
	GameManager.current_player_index = 2

	GameManager.current_association = "Космос"
	GameManager.leader_selected_card = 15

	GameManager.players = [
		{
			"id": 0,
			"name": "Саша",
			"score": 8,
			"cards": [1, 7, 12, 25]
		},
		{
			"id": 1,
			"name": "Маша",
			"score": 12,
			"cards": [4, 16, 20, 30]
		},
		{
			"id": 2,
			"name": "Дима",
			"score": 5,
			"cards": [6, 11, 18, 35]
		}
	]

	GameManager.card_deck = [
		2, 3, 5, 8, 9, 10
	]

	GameManager.played_cards = [
		{
			"player_id": 0,
			"card_id": 14
		},
		{
			"player_id": 1,
			"card_id": 15
		},
		{
			"player_id": 2,
			"card_id": 27
		}
	]

	GameManager.votes = {
		0: 15,
		2: 15
	}


func _clear_data() -> void:
	GameManager.players.clear()
	GameManager.card_deck.clear()
	GameManager.played_cards.clear()
	GameManager.votes.clear()

	GameManager.rounds_played = 0
	GameManager.current_association = ""


func _print_game_data() -> void:
	print("Раунд: ", GameManager.rounds_played)
	print("Ведущий: ", GameManager.current_leader_index)
	print("Игроки: ", GameManager.players)
	print("Колода: ", GameManager.card_deck)
	print("Ассоциация: ", GameManager.current_association)
	print("Голоса: ", GameManager.votes)
