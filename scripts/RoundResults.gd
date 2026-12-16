extends Control

const RESULT_FONT_SIZE := 48

@onready var results_container: VBoxContainer = $VBoxContainer/VBoxContainer
@onready var next_round_button: Button = $VBoxContainer/Button
@onready var template_label: Label = $VBoxContainer/Label


func _ready() -> void:
	# Children of results_container inherit this theme
	if template_label.theme:
		results_container.theme = template_label.theme

	# Let the results area take the free vertical space
	results_container.size_flags_vertical = Control.SIZE_EXPAND_FILL

	next_round_button.pressed.connect(_on_next_round_pressed)

	display_round_results()

	# Сохраняем результаты завершённого раунда
	if not SaveManager.save_game(
		SaveManager.SCENE_RESULTS
	):
		push_warning("Не удалось сохранить результаты")


func _make_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Match the template's font resource if it has one
	if template_label.theme == null:
		l.add_theme_font_override("font", template_label.get_theme_font("font"))
		l.add_theme_color_override("font_color", template_label.get_theme_color("font_color"))

	# Always force the size explicitly — theme inheritance isn't reliable for
	# nodes created in code.
	l.add_theme_font_size_override("font_size", RESULT_FONT_SIZE)

	return l


func display_round_results() -> void:
	for child in results_container.get_children():
		results_container.remove_child(child)
		child.queue_free()

	var leader_id = GameManager.players[
		GameManager.current_leader_index
	]["id"]

	var leader_name = GameManager.players[
		GameManager.current_leader_index
	]["name"]

	var info_label := _make_label(
		"Ведущий: " + str(leader_name)
		+ "\nАссоциация: \""
		+ GameManager.current_association + "\""
	)

	results_container.add_child(info_label)
	results_container.add_child(HSeparator.new())

	# Отображаем очки каждого игрока
	for player in GameManager.players:
		var p_id = player["id"]

		var added_score = GameManager.last_round_score_changes.get(
			p_id, 0
		)

		var result_text = (
			str(player["name"])
			+ ": "
			+ str(player["score"])
			+ " очков ("
		)

		if added_score >= 0:
			result_text += "+" + str(added_score)
		else:
			result_text += str(added_score)

		result_text += " за раунд)"

		if p_id == leader_id:
			result_text += " — [Ведущий]"
		else:
			var voted_card = GameManager.votes.get(p_id, -1)

			if voted_card == GameManager.leader_selected_card:
				result_text += " — [Угадал карту!]"
			else:
				result_text += " — [Не угадал]"

		results_container.add_child(_make_label(result_text))

	# Проверяем завершение игры
	if GameManager.is_game_over():
		next_round_button.text = "Главное меню"


func _on_next_round_pressed() -> void:
	if GameManager.is_game_over():
		# Удаляем сохранение завершённой партии
		if SaveManager.has_save():
			if not SaveManager.delete_save():
				push_warning("Не удалось удалить сохранение")

		get_tree().change_scene_to_file(
			"res://MainMenu.tscn"
		)
	else:
		# Подготавливаем новый раунд
		GameManager.prepare_next_round()

		# Автоматически сохраняем новый раунд
		if not SaveManager.save_game(
			SaveManager.SCENE_ROUND_START
		):
			push_warning("Не удалось сохранить новый раунд")

		get_tree().change_scene_to_file(
			"res://LeaderTurnStart.tscn"
		)
