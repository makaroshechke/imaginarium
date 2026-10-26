
extends Node

const SAVE_PATH := "user://savegame.json"


func save_game() -> bool:
	var data := {
		"save_version": 1,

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

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_error("Не удалось создать файл сохранения")
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	print("Игра успешно сохранена")
	return true


func load_game() -> bool:
	if not has_save():
		print("Сохранение отсутствует")
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		push_error("Не удалось открыть файл сохранения")
		return false

	var json_text := file.get_as_text()
	file.close()

	var data = JSON.parse_string(json_text)

	if data == null or not data is Dictionary:
		push_error("Файл сохранения повреждён")
		return false

	GameManager.total_players_count = int(
		data.get("total_players_count", 3)
	)

	GameManager.is_full_game = bool(
		data.get("is_full_game", true)
	)

	# Восстанавливаем целочисленные значения внутри массивов
	GameManager.players = _restore_integer_values(
		data.get("players", [])
	)

	GameManager.card_deck = _restore_integer_values(
		data.get("card_deck", [])
	)

	GameManager.current_leader_index = int(
		data.get("current_leader_index", 0)
	)

	GameManager.current_player_index = int(
		data.get("current_player_index", 0)
	)

	GameManager.rounds_played = int(
		data.get("rounds_played", 0)
	)

	GameManager.current_association = str(
		data.get("current_association", "")
	)

	GameManager.leader_selected_card = int(
		data.get("leader_selected_card", -1)
	)

	GameManager.played_cards = _restore_integer_values(
		data.get("played_cards", [])
	)

	# Восстанавливаем числовые ключи и значения словарей
	GameManager.votes = _restore_int_keys(
		data.get("votes", {})
	)

	GameManager.last_round_score_changes = _restore_int_keys(
		data.get("last_round_score_changes", {})
	)

	print("Игра успешно загружена")
	return true


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func delete_save() -> bool:
	if not has_save():
		return false

	var absolute_path := ProjectSettings.globalize_path(SAVE_PATH)
	var result := DirAccess.remove_absolute(absolute_path)

	return result == OK


# Рекурсивно восстанавливаем целые числа после JSON
func _restore_integer_values(value: Variant) -> Variant:
	if value is float:
		if value == floor(value):
			return int(value)
		return value

	if value is Array:
		var restored_array: Array = []

		for item in value:
			restored_array.append(
				_restore_integer_values(item)
			)

		return restored_array

	if value is Dictionary:
		var restored_dict: Dictionary = {}

		for key in value.keys():
			restored_dict[key] = _restore_integer_values(
				value[key]
			)

		return restored_dict

	return value


# Восстанавливаем целочисленные ключи и значения
func _restore_int_keys(dictionary: Dictionary) -> Dictionary:
	var result: Dictionary = {}

	for key in dictionary:
		result[int(key)] = int(dictionary[key])

	return result
