
extends Control

@onready var players_container: VBoxContainer = $VBoxContainer/VBoxContainer
@onready var start_round_button: Button = $VBoxContainer/Button


func _ready() -> void:
	start_round_button.disabled = true
	start_round_button.pressed.connect(_on_start_round_pressed)

	generate_player_fields()


func generate_player_fields() -> void:
	for child in players_container.get_children():
		child.queue_free()

	for i in range(GameManager.total_players_count):
		var hbox = HBoxContainer.new()

		var line_edit = LineEdit.new()
		line_edit.placeholder_text = "Имя игрока " + str(i + 1)
		line_edit.custom_minimum_size = Vector2(300, 50)
		line_edit.name = "PlayerInput_" + str(i)

		line_edit.text_changed.connect(_check_all_names_entered)

		hbox.add_child(line_edit)
		players_container.add_child(hbox)


func _check_all_names_entered(_new_text: String = "") -> void:
	var all_valid: bool = true
	var index: int = 0

	for hbox in players_container.get_children():
		var input = hbox.get_node_or_null(
			"PlayerInput_" + str(index)
		) as LineEdit

		if input:
			if input.text.strip_edges().length() == 0:
				all_valid = false
				break

		index += 1

	start_round_button.disabled = not all_valid


func _on_start_round_pressed() -> void:
	var index: int = 0

	# Записываем имена игроков
	for hbox in players_container.get_children():
		var input = hbox.get_node_or_null(
			"PlayerInput_" + str(index)
		) as LineEdit

		if input:
			GameManager.players[index]["name"] = (
				input.text.strip_edges()
			)

		index += 1

	# Автоматическое сохранение перед первым раундом
	if not SaveManager.save_game(
		SaveManager.SCENE_ROUND_START
	):
		push_warning("Не удалось сохранить начало игры")

	# Переходим к ведущему
	get_tree().change_scene_to_file(
		"res://LeaderTurnStart.tscn"
	)
