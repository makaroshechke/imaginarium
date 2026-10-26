
extends Control

@onready var btn_3: Button = $VBoxContainer/HBoxContainer/Button_3P
@onready var btn_4: Button = $VBoxContainer/HBoxContainer/Button_4P
@onready var btn_5: Button = $VBoxContainer/HBoxContainer/Button_5P

@onready var full_game_checkbox: CheckBox = $VBoxContainer/CheckBox
@onready var start_button: Button = $VBoxContainer/Button_Start
@onready var continue_button: Button = $VBoxContainer/Button_Continue

@onready var confirm_dialog: ConfirmationDialog = $ConfirmNewGame

var selected_player_count: int = 0


func _ready() -> void:
	start_button.disabled = true

	btn_3.pressed.connect(
		func(): _select_player_count(3)
	)

	btn_4.pressed.connect(
		func(): _select_player_count(4)
	)

	btn_5.pressed.connect(
		func(): _select_player_count(5)
	)

	start_button.pressed.connect(_on_start_pressed)
	continue_button.pressed.connect(_on_continue_pressed)

	# Продолжение доступно только при наличии сохранения
	continue_button.disabled = not SaveManager.has_save()

	# Настраиваем предупреждение о замене сохранения
	confirm_dialog.title = "Начать новую игру?"

	confirm_dialog.dialog_text = (
		"У вас есть сохранённая партия.\n"
		+ "При начале новой игры её прогресс будет удалён.\n"
		+ "Продолжить?"
	)

	confirm_dialog.ok_button_text = "Начать новую игру"
	confirm_dialog.confirmed.connect(_start_new_game)


func _select_player_count(count: int) -> void:
	selected_player_count = count
	start_button.disabled = false

	btn_3.modulate = (
		Color.WHITE if count == 3
		else Color(1, 1, 1, 0.5)
	)

	btn_4.modulate = (
		Color.WHITE if count == 4
		else Color(1, 1, 1, 0.5)
	)

	btn_5.modulate = (
		Color.WHITE if count == 5
		else Color(1, 1, 1, 0.5)
	)


func _on_start_pressed() -> void:
	if SaveManager.has_save():
		confirm_dialog.popup_centered()
	else:
		_start_new_game()


func _start_new_game() -> void:
	# Удаляем предыдущее сохранение
	if SaveManager.has_save():
		if not SaveManager.delete_save():
			push_error("Не удалось удалить старое сохранение")
			return

	GameManager.start_new_game(
		selected_player_count,
		full_game_checkbox.button_pressed
	)

	GameManager.current_association = ""
	GameManager.leader_selected_card = -1

	get_tree().change_scene_to_file(
		"res://PlayerSetup.tscn"
	)


func _on_continue_pressed() -> void:
	# Восстанавливаем игровое состояние
	if not SaveManager.load_game():
		push_error("Не удалось загрузить сохранение")
		continue_button.disabled = true
		return

	# Проверяем количество игроков
	if GameManager.players.is_empty():
		push_error("В сохранении нет игроков")
		return

	if GameManager.players.size() != GameManager.total_players_count:
		push_error("Количество игроков не совпадает")
		return

	# Открываем нужную сцену
	get_tree().change_scene_to_file(
		SaveManager.resume_scene
	)
