
extends Node

const SAVE_PATH: String = "user://savegame.json"
const TEST_SAVE_PATH: String = "user://savegame_test.json"

const SCENE_ROUND_START: String = "res://LeaderTurnStart.tscn"
const SCENE_RESULTS: String = "res://RoundResults.tscn"

var resume_scene: String = SCENE_ROUND_START


func save_game(
	scene_path: String = SCENE_ROUND_START,
	path: String = SAVE_PATH
) -> bool:

	if scene_path != SCENE_ROUND_START and scene_path != SCENE_RESULTS:
		push_error("Недопустимый этап сохранения")
		return false

	var data: Dictionary = {
		"save_version": 2,
		"resume_scene": scene_path,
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

	var file := FileAccess.open(path, FileAccess.WRITE)

	if file == null:
		push_error("Не удалось создать сохранение")
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	resume_scene = scene_path

	print("Игра сохранена: ", scene_path)
	return true


func load_game(path: String = SAVE_PATH) -> bool:
	if not has_save(path):
		print("Сохранение отсутствует")
		return false

	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("Не удалось открыть сохранение")
		return false

	var json_text := file.get_as_text()
	file.close()

	var data = JSON.parse_string(json_text)

	if not data is Dictionary:
		push_error("Некорректный файл сохранения")
		return false

	var saved_scene: String = str(
		data.get("resume_scene", SCENE_ROUND_START)
	)

	if saved_scene != SCENE_ROUND_START and saved_scene != SCENE_RESULTS:
		push_error("Неизвестная сцена сохранения")
		return false

	GameManager.total_players_count = int(
		data.get("total_players_count", 3)
	)

	GameManager.is_full_game = bool(
		data.get("is_full_game", true)
	)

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

	GameManager.votes = _restore_int_keys(
		data.get("votes", {})
	)

	GameManager.last_round_score_changes = _restore_int_keys(
		data.get("last_round_score_changes", {})
	)

	resume_scene = saved_scene

	print("Игра загружена: ", resume_scene)
	return true


func has_save(path: String = SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false

	if path == TEST_SAVE_PATH:
		return true

	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		return false

	var data = JSON.parse_string(file.get_as_text())
	file.close()

	if not data is Dictionary:
		return false

	if int(data.get("save_version", 0)) < 2:
		return false

	var scene: String = str(data.get("resume_scene", ""))

	return scene == SCENE_ROUND_START or scene == SCENE_RESULTS


func delete_save(path: String = SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false

	var absolute_path := ProjectSettings.globalize_path(path)

	return DirAccess.remove_absolute(absolute_path) == OK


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


func _restore_int_keys(dictionary: Dictionary) -> Dictionary:
	var result: Dictionary = {}

	for key in dictionary:
		result[int(key)] = int(dictionary[key])

	return result
