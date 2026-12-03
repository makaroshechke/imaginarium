extends Control

@onready var players_container: VBoxContainer = $VBoxContainer/VBoxContainer
@onready var start_round_button: Button = $VBoxContainer/Button
@onready var row_template: HBoxContainer = $VBoxContainer/VBoxContainer/HBoxContainer

func _ready() -> void:
	start_round_button.disabled = true # Изначально заблокирована
	start_round_button.pressed.connect(_on_start_round_pressed)
	generate_player_fields()

func generate_player_fields() -> void:
	# Прячем сам шаблон, чтобы он не отображался как лишнее поле
	row_template.visible = false
	
	# Удаляем все старые копии, но НЕ трогаем сам шаблон
	for child in players_container.get_children():
		if child != row_template:
			child.queue_free()
		
	# Клонируем ваш красивый шаблон для каждого игрока
	for i in range(GameManager.total_players_count):
		var hbox = row_template.duplicate() as HBoxContainer
		hbox.visible = true
		
		# Находим LineEdit внутри копии (учитывая, что рядом лежит TextureRect)
		var line_edit = hbox.get_node("LineEdit") as LineEdit
		line_edit.placeholder_text = "Имя игрока " + str(i + 1)
		line_edit.name = "PlayerInput_" + str(i)
		
		# Подключаем сигнал изменения текста
		line_edit.text_changed.connect(_check_all_names_entered)
		
		players_container.add_child(hbox)

func _check_all_names_entered(_new_text: String = "") -> void:
	var all_valid: bool = true
	var index = 0
	
	# Проверяем, что каждое поле содержит хотя бы один символ
	for hbox in players_container.get_children():
		var input = hbox.get_node_or_null("PlayerInput_" + str(index)) as LineEdit
		if input:
			if input.text.strip_edges().length() == 0:
				all_valid = false
				break
		index += 1
		
	# Разблокируем кнопку "Начать раунд", когда все имена введены
	start_round_button.disabled = !all_valid

func _on_start_round_pressed() -> void:
	var names: Array[String] = []

	for hbox in players_container.get_children():
		# Пропускаем скрытый шаблон
		if not hbox.visible:
			continue
			
		# Находим LineEdit внутри видимой строки (независимо от его имени)
		var input: LineEdit = null
		for child in hbox.get_children():
			if child is LineEdit:
				input = child
				break

		if input == null:
			push_error("Не найдено поле имени игрока.")
			return

		var player_name := input.text.strip_edges()
		if player_name.is_empty():
			push_warning("Введите имя каждого игрока.")
			return

		names.append(player_name)

	for i in range(names.size()):
		GameManager.players[i]["name"] = names[i]

	get_tree().change_scene_to_file("res://LeaderTurnStart.tscn")
