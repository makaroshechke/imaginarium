extends Node

# Настройки игры
var total_players_count: int = 3
var is_full_game: bool = true

# Данные игроков: [{"id": 0, "name": "Игрок 1", "score": 0, "cards": []}]
var players: Array = [] 
var card_deck: Array = [] # Оставшиеся карты в колоде (от 1 до 36)

# Управление ходом
var current_leader_index: int = 0
var current_player_index: int = 0
var rounds_played: int = 0 # Счетчик сыгранных раундов

# Состояние текущего раунда
var current_association: String = ""
var leader_selected_card: int = -1

# Выложенные карты: [{"player_id": 0, "card_id": 5}, ...]
var played_cards: Array = [] 

# Голоса игроков: { voter_player_id: voted_card_id }
var votes: Dictionary = {} 

# Результаты последнего раунда для отображения
var last_round_score_changes: Dictionary = {} # { player_id: added_points }

var scores_calculated_for_current_round: bool = false

func start_new_game(players_count: int, full_game_mode: bool) -> bool:
	if players_count < 3 or players_count > 5:
		push_error("Количество игроков должно быть от 3 до 5.")
		return false
		
	total_players_count = players_count
	is_full_game = full_game_mode
	
	current_leader_index = 0
	current_player_index = 0
	rounds_played = 0
	
	players.clear()
	played_cards.clear()
	votes.clear()
	last_round_score_changes.clear()
	
	# 1. Генерация и перемешивание колоды (36 карт)
	card_deck.clear()
	for i in range(1, 37):
		card_deck.append(i)
	card_deck.shuffle()
	
	# 2. Создание игроков
	for i in range(total_players_count):
		players.append({
			"id": i,
			"name": "Игрок " + str(i + 1),
			"score": 0,
			"cards": []
		})
	
	# 3. Начальная раздача по 6 карт
	deal_cards_to_all(6)
	return true


func deal_cards_to_all(cards_per_player: int = 1) -> void:
	for player in players:
		for i in range(cards_per_player):
			if card_deck.size() > 0:
				player["cards"].append(card_deck.pop_back())


func get_card_owner_id(card_id: int) -> int:
	for card_data in played_cards:
		if card_data["card_id"] == card_id:
			return card_data["player_id"]
	return -1


func prepare_for_voting() -> void:
	played_cards.shuffle()
	votes.clear()
	current_player_index = 0


func calculate_round_scores() -> void:
	if scores_calculated_for_current_round:
		push_warning("Очки этого раунда уже подсчитаны.")
		return

	if players.is_empty():
		push_error("Нельзя считать очки без игроков.")
		return

	scores_calculated_for_current_round = true

	last_round_score_changes.clear()
	for p in players:
		last_round_score_changes[p["id"]] = 0

	var leader_id = players[current_leader_index]["id"]
	var normal_voters_count = players.size() - 1 
	var correct_votes_count = 0

	# 1. Считаем, сколько ОППОНЕНТОВ отгадало карту Ведущего
	for voter_id in votes:
		if voter_id != leader_id and votes[voter_id] == leader_selected_card:
			correct_votes_count += 1

	# 2. Очки Ведущему и угадавшим
	if correct_votes_count == 0 or correct_votes_count == normal_voters_count:
		for p in players:
			if p["id"] != leader_id:
				last_round_score_changes[p["id"]] += 2
	else:
		last_round_score_changes[leader_id] += 3
		for voter_id in votes:
			if voter_id != leader_id and votes[voter_id] == leader_selected_card:
				last_round_score_changes[voter_id] += 3

	# 3. Бонус за «обман»
	for voter_id in votes:
		var voted_card = votes[voter_id]
		if voted_card != leader_selected_card:
			var card_owner_id = get_card_owner_id(voted_card)
			if card_owner_id != -1 and card_owner_id != voter_id:
				last_round_score_changes[card_owner_id] += 1

	# 4. Применяем изменения к общему счёту
	for p in players:
		p["score"] += last_round_score_changes[p["id"]]
		
	# Увеличиваем счетчик сыгранных раундов
	rounds_played += 1


func prepare_next_round() -> void:
	played_cards.clear()
	votes.clear()
	current_association = ""
	leader_selected_card = -1
	
	# Добор карт (если колода не пуста)
	deal_cards_to_all(1)
	
	# Переход роли Ведущего
	current_leader_index = (current_leader_index + 1) % players.size()
	current_player_index = current_leader_index

	scores_calculated_for_current_round = false

func get_card_texture_path(card_id: int) -> String:
	var path = "res://cards/" + str(card_id) + ".png"
	if ResourceLoader.exists(path):
		return path
	return "res://icon.svg"

func is_game_over() -> bool:
	if not is_full_game:
		# В неполной игре играем столько раундов, сколько игроков
		return rounds_played >= players.size()
	else:
		# В полной игре играем до тех пор, пока у игроков на руках есть карты для хода.
		# Если в колоде 0 карт и у Ведущего (или у игроков) в руке меньше 2 карт — 
		# следующий раунд сыграть невозможно, игра окончена!
		if card_deck.size() == 0:
			var leader_cards_count = players[current_leader_index]["cards"].size()
			if leader_cards_count < 2:
				return true
				
		return false
