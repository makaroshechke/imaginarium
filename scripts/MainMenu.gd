
extends Control

@onready var btn_3: Button = $VBoxContainer/HBoxContainer/Button_3P
@onready var btn_4: Button = $VBoxContainer/HBoxContainer/Button_4P
@onready var btn_5: Button = $VBoxContainer/HBoxContainer/Button_5P
@onready var full_game_checkbox: CheckBox = $VBoxContainer/CheckBox
@onready var start_button: Button = $VBoxContainer/Button_Start
@onready var continue_button: Button = $VBoxContainer/Button_Continue

var selected_player_count: int = 0


func _ready() -> void:
	start_button.disabled = true

	btn_3.pressed.connect(func(): _select_player_count(3))
	btn_4.pressed.connect(func(): _select_player_count(4))
	btn_5.pressed.connect(func(): _select_player_count(5))

	start_button.pressed.connect(_on_start_pressed)
	continue_button.pressed.connect(_on_continue_pressed)

	continue_button.disabled = not SaveManager.has_save()


func _select_player_count(count: int) -> void:
	selected_player_count = count
	start_button.disabled = false

	btn_3.modulate = Color(1, 1, 1, 0.5) if count != 3 else Color(1, 1, 1, 1)
	btn_4.modulate = Color(1, 1, 1, 0.5) if count != 4 else Color(1, 1, 1, 1)
	btn_5.modulate = Color(1, 1, 1, 0.5) if count != 5 else Color(1, 1, 1, 1)


func _on_start_pressed() -> void:
	if not GameManager.start_new_game(
		selected_player_count,
		full_game_checkbox.button_pressed
	):
		push_warning("Выберите от 3 до 5 игроков.")
		return

	get_tree().change_scene_to_file("res://PlayerSetup.tscn")


func _on_continue_pressed() -> void:
	print("Нажата кнопка продолжения")

	if not SaveManager.load_game():
		push_warning("Не удалось загрузить сохранение")
		return

	var scene_path: String = SaveManager.resume_scene
	get_tree().change_scene_to_file(scene_path)
