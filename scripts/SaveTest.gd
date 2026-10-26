
extends Node


func _ready() -> void:
	print("=== ТЕСТ SAVE MANAGER ===")

	# Создаём тестовые данные
	_create_test_data()

	# Сохраняем исходное состояние
	var expected_data: Dictionary = {
		"total_players_count": GameManager.total_players_count,
		"is_full_game": GameManager.is_full_game,
		"players": GameManager.players.duplicate(true),
		"card_deck": GameManager.card_deck.duplicate(true),
		"current_leader_index": GameManager.current_leader_index,
		"current_player_index": GameManager.current_player_index,
		"rounds_played": GameManager.rounds_played,
		"current_association": GameManager.current_association,
		"leader_selected_card": GameManager.leader_selected_card,
		"played_cards": GameManager.played_cards.duplicate(true),
		"votes": GameManager.votes.duplicate(true),
		"last_round_score_changes":
			GameManager.last_round_score_changes.duplicate(true)
	}

	print("\nДо сохранения:")
	_print_game_data()

	# Сохраняем игру
	if not SaveManager.save_game():
		push_error("ТЕСТ НЕ ПРОЙДЕН: ошибка сохранения")
		return

	# Очищаем данные перед загрузкой
	_clear_data()

	print("\nПосле очистки:")
	_print_game_data()

	# Загружаем сохранённую игру
	if not SaveManager.load_game():
		push_error("ТЕСТ НЕ ПРОЙДЕН: ошибка загрузки")
		return

	print("\nПосле загрузки:")
	_print_game_data()

	# Получаем восстановленные данные
	var actual_data: Dictionary = {
		"total_players_count": GameManager.total_players_count,
		"is_full_game": GameManager.is_full_game,
		"players": GameManager.players,
		"card_deck": GameManager.card_deck,
		"current_leader_index": GameManager.current_leader_index,
		"current_player_index": GameManager.current_player_index,
		"rounds_played": GameManager.rounds_played,
		"current_association": GameManager.current_association,
		"leader_selected_card": GameManager.leader_selected_card,
		"played_cards": GameManager.played_cards,
		"votes": GameManager.votes,
		"last_round_score_changes": GameManager.last_round_score_changes
	}

	# Сравниваем все поля
	var all_match: bool = true

	for key in expected_data.keys():
		if actual_data[key] != expected_data[key]:
			print("\nНЕСОВПАДЕНИЕ: ", key)
			print("Ожидалось: ", expected_data[key])
			print("Получено: ", actual_data[key])
			all_match = false

	if all_match:
		print("\nТЕСТ ПРОЙДЕН: данные восстановлены корректно")
	else:
		push_error("ТЕСТ НЕ ПРОЙДЕН: проверь поля выше")


func _create_test_data() -> void:
	GameManager.total_players_count = 3
	GameManager.is_full_game = true

	GameManager.current_leader_index = 1
	GameManager.current_player_index = 2
	GameManager.rounds_played = 4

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

	GameManager.card_deck = [2, 3, 5, 8, 9, 10]

	GameManager.played_cards = [
		{"player_id": 0, "card_id": 14},
		{"player_id": 1, "card_id": 15},
		{"player_id": 2, "card_id": 27}
	]

	GameManager.votes = {
		0: 15,
		2: 15
	}

	GameManager.last_round_score_changes = {
		0: 2,
		1: -1,
		2: 0
	}


func _clear_data() -> void:
	GameManager.total_players_count = 0
	GameManager.is_full_game = false

	GameManager.players.clear()
	GameManager.card_deck.clear()

	GameManager.current_leader_index = -1
	GameManager.current_player_index = -1
	GameManager.rounds_played = 0

	GameManager.current_association = ""
	GameManager.leader_selected_card = -1

	GameManager.played_cards.clear()
	GameManager.votes.clear()
	GameManager.last_round_score_changes.clear()


func _print_game_data() -> void:
	print("Количество игроков: ", GameManager.total_players_count)
	print("Полная игра: ", GameManager.is_full_game)
	print("Раунд: ", GameManager.rounds_played)
	print("Ведущий: ", GameManager.current_leader_index)
	print("Текущий игрок: ", GameManager.current_player_index)
	print("Игроки: ", GameManager.players)
	print("Колода: ", GameManager.card_deck)
	print("Ассоциация: ", GameManager.current_association)
	print("Карта ведущего: ", GameManager.leader_selected_card)
	print("Сыгранные карты: ", GameManager.played_cards)
	print("Голоса: ", GameManager.votes)
	print("Изменения очков: ", GameManager.last_round_score_changes)
