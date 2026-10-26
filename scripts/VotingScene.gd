
extends Control

const CARD_SCENE = preload("res://Card.tscn")

@onready var voter_name_label: Label = $VBoxContainer/VoterNameText
@onready var association_label: Label = $VBoxContainer/AssociationText
@onready var cards_container: HBoxContainer = $VBoxContainer/ScrollContainer/HBoxContainer
@onready var vote_button: Button = $VBoxContainer/Button

var selected_card_id: int = -1

var pass_overlay: ColorRect
var pass_label: Label


func _ready() -> void:
	vote_button.disabled = true
	vote_button.pressed.connect(_on_vote_pressed)

	association_label.text = (
		"Ассоциация: \"" +
		GameManager.current_association +
		"\""
	)

	_create_pass_screen()
	_show_pass_screen()


# Создаём экран передачи телефона
func _create_pass_screen() -> void:
	pass_overlay = ColorRect.new()
	pass_overlay.color = Color(0.08, 0.09, 0.13, 1.0)

	add_child(pass_overlay)
	pass_overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var center = CenterContainer.new()
	pass_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 40)
	center.add_child(column)

	pass_label = Label.new()
	pass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pass_label.add_theme_font_size_override("font_size", 48)
	column.add_child(pass_label)

	var ready_button = Button.new()
	ready_button.text = "Начать голосование"
	ready_button.add_theme_font_size_override("font_size", 36)
	ready_button.custom_minimum_size = Vector2(500, 100)
	ready_button.pressed.connect(_on_ready_to_vote)
	column.add_child(ready_button)


# Показываем экран передачи устройства
func _show_pass_screen() -> void:
	var current_player = GameManager.players[
		GameManager.current_player_index
	]

	pass_label.text = (
		"Передайте телефон игроку\n" +
		str(current_player["name"]) +
		"\n\nВаша очередь голосовать"
	)

	pass_overlay.show()


# Игрок подтверждает, что телефон у него
func _on_ready_to_vote() -> void:
	update_voter_ui()
	render_played_cards()
	pass_overlay.hide()


func update_voter_ui() -> void:
	var current_player = GameManager.players[
		GameManager.current_player_index
	]

	voter_name_label.text = (
		"Голосует: " +
		str(current_player["name"])
	)


func render_played_cards() -> void:
	selected_card_id = -1
	vote_button.disabled = true

	for child in cards_container.get_children():
		cards_container.remove_child(child)
		child.queue_free()

	var current_player = GameManager.players[
		GameManager.current_player_index
	]

	var current_player_id = current_player["id"]

	for card_data in GameManager.played_cards:
		var card_instance = CARD_SCENE.instantiate()
		cards_container.add_child(card_instance)

		card_instance.setup(card_data["card_id"])

		# За свою карту голосовать нельзя
		var is_own_card = (
			card_data["player_id"] == current_player_id
		)

		card_instance.set("disabled", is_own_card)

		if not is_own_card:
			card_instance.card_selected.connect(
				_on_card_selected
			)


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

	var current_player_id = GameManager.players[
		GameManager.current_player_index
	]["id"]

	# Ведущий не голосует
	if GameManager.current_player_index == GameManager.current_leader_index:
		push_warning("Ведущий не может голосовать")
		return

	# Нельзя голосовать за собственную карту
	if GameManager.get_card_owner_id(selected_card_id) == current_player_id:
		push_warning("Нельзя голосовать за свою карту")
		return

	# Сохраняем голос
	GameManager.votes[current_player_id] = selected_card_id

	print(
		"Игрок ",
		current_player_id,
		" проголосовал"
	)

	selected_card_id = -1
	vote_button.disabled = true

	var total_players = GameManager.players.size()

	# Голосуют все, кроме ведущего
	if GameManager.votes.size() >= total_players - 1:
		print("Голосование завершено")

		GameManager.calculate_round_scores()

		get_tree().change_scene_to_file(
			"res://RoundResults.tscn"
		)
		return

	# Переходим к следующему голосующему
	var next_player_index = (
		GameManager.current_player_index + 1
	) % total_players

	# Пропускаем ведущего
	if next_player_index == GameManager.current_leader_index:
		next_player_index = (
			next_player_index + 1
		) % total_players

	GameManager.current_player_index = next_player_index

	# Скрываем карты до передачи телефона
	_show_pass_screen()
