extends Control

const CARD_SCENE = preload("res://Card.tscn")

@onready var cards_container: HBoxContainer = $VBoxContainer/ScrollContainer/HBoxContainer
@onready var association_edit: LineEdit = $VBoxContainer/AssociationInput
@onready var confirm_button: Button = $VBoxContainer/ConfirmButton

var selected_card_id: int = -1
var selected_card_node: Control = null

func _ready() -> void:
	confirm_button.disabled = true
	confirm_button.pressed.connect(_on_confirm_pressed)
	association_edit.text_changed.connect(_on_text_changed)
	
	render_leader_cards()

func render_leader_cards() -> void:
	# Безопасная очистка контейнера
	for child in cards_container.get_children():
		cards_container.remove_child(child)
		child.queue_free()
		
	var leader = GameManager.players[GameManager.current_leader_index]
	
	# Проверка: есть ли у ведущего карты
	if not leader.has("cards") or leader["cards"].is_empty():
		push_warning("У ведущего нет карт в руке!")
		return

	for card_id in leader["cards"]:
		var card_instance = CARD_SCENE.instantiate()
		cards_container.add_child(card_instance)
		
		# Задаем настройки после добавления в дерево сцены
		card_instance.setup(card_id)
		card_instance.card_selected.connect(_on_card_selected)

func _on_card_selected(id: int, card_node: Control) -> void:
	selected_card_id = id
	selected_card_node = card_node
	
	# Снимаем выделение со всех карт и подсвечиваем выбранную
	for child in cards_container.get_children():
		if child.has_method("deselect_card"):
			child.deselect_card()
			
	if card_node.has_method("select_card"):
		card_node.select_card()
	
	_validate_form()

func _on_text_changed(_new_text: String) -> void:
	_validate_form()

func _validate_form() -> void:
	var has_text = association_edit.text.strip_edges().length() > 0
	confirm_button.disabled = !(selected_card_id != -1 and has_text)

func _on_confirm_pressed() -> void:
	var leader = GameManager.players[GameManager.current_leader_index]
	
	# Сохраняем ассоциацию и карту ведущего
	GameManager.current_association = association_edit.text.strip_edges()
	GameManager.leader_selected_card = selected_card_id
	
	# Добавляем карту ведущего в выложенные и удаляем из его руки
	GameManager.played_cards.append({
		"player_id": leader["id"],
		"card_id": selected_card_id
	})
	leader["cards"].erase(selected_card_id)
	
	# Выбираем первого обычного игрока для передачи хода
	GameManager.current_player_index = (GameManager.current_leader_index + 1) % GameManager.players.size()
	
	get_tree().change_scene_to_file("res://PlayerTurnStart.tscn")
