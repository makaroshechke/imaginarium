
extends Control

const CARD_SCENE = preload("res://Card.tscn")

@onready var association_label: Label = $VBoxContainer/AssociationText
@onready var cards_container: HBoxContainer = $VBoxContainer/ScrollContainer/HBoxContainer
@onready var confirm_button: Button = $VBoxContainer/ConfirmButton

var selected_card_id: int = -1


func _ready() -> void:
	confirm_button.disabled = true
	confirm_button.pressed.connect(_on_confirm_pressed)

	association_label.text = "Ассоциация: \"" + GameManager.current_association + "\""

	render_player_cards()


func render_player_cards() -> void:
	for child in cards_container.get_children():
		cards_container.remove_child(child)
		child.queue_free()

	var current_player = GameManager.players[GameManager.current_player_index]

	for card_id in current_player["cards"]:
		var card_instance = CARD_SCENE.instantiate()
		cards_container.add_child(card_instance)

		card_instance.setup(card_id)
		card_instance.card_selected.connect(_on_card_selected)


func _on_card_selected(id: int, card_node: Control) -> void:
	selected_card_id = id

	for child in cards_container.get_children():
		child.deselect_card()

	card_node.select_card()
	confirm_button.disabled = false


func _on_confirm_pressed() -> void:
	if selected_card_id == -1:
		return

	var current_player = GameManager.players[GameManager.current_player_index]

	# Записываем выбранную карту
	GameManager.played_cards.append({
		"player_id": current_player["id"],
		"card_id": selected_card_id
	})

	# Удаляем её из руки игрока
	current_player["cards"].erase(selected_card_id)

	# Определяем следующего игрока
	var next_player_index = (
		GameManager.current_player_index + 1
	) % GameManager.players.size()

	if next_player_index == GameManager.current_leader_index:
		# Все игроки выбрали карты
		GameManager.prepare_for_voting()

		# Первым голосует игрок после ведущего
		GameManager.current_player_index = (
			GameManager.current_leader_index + 1
		) % GameManager.players.size()

		print("Все карты выбраны. Начинается голосование.")

		get_tree().change_scene_to_file("res://VotingScene.tscn")
	else:
		GameManager.current_player_index = next_player_index

		get_tree().change_scene_to_file("res://PlayerTurnStart.tscn")
