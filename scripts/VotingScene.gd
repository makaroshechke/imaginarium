extends Control

const CARD_SCENE = preload("res://Card.tscn")

@onready var voter_name_label: Label = $VBoxContainer/VoterNameText
@onready var association_label: Label = $VBoxContainer/AssociationText
@onready var cards_container: HBoxContainer = $VBoxContainer/ScrollContainer/HBoxContainer
@onready var vote_button: Button = $VBoxContainer/Button

var selected_card_id: int = -1

var pass_overlay: ColorRect
var pass_name_label: Label
var pass_hint_label: Label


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


func _make_rounded_style(
	fill: Color,
	border: Color,
	border_width: int = 3,
	radius: int = 32
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 24
	s.content_margin_bottom = 24
	return s


# Создаём экран передачи телефона
func _create_pass_screen() -> void:
	pass_overlay = ColorRect.new()
	pass_overlay.color = Color(0.08, 0.07, 0.20, 1.0)
	pass_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(pass_overlay)
	pass_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center = CenterContainer.new()
	pass_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel = PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel",
		_make_rounded_style(
			Color(0.16, 0.14, 0.34, 1.0),     # deep purple fill
			Color("#bf94e4"),                  # lavender border
			3,
			36
		)
	)
	panel.custom_minimum_size = Vector2(760, 0)
	center.add_child(panel)

	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 30)
	panel.add_child(column)

	# Small caption
	var caption = Label.new()
	caption.text = "Передайте телефон игроку"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 58)
	caption.add_theme_color_override("font_color", Color(0.78, 0.74, 0.95, 0.9))
	column.add_child(caption)

	# Big player name
	pass_name_label = Label.new()
	pass_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pass_name_label.add_theme_font_size_override("font_size", 54)
	pass_name_label.add_theme_color_override("font_color", Color("#fff8e8"))
	column.add_child(pass_name_label)

	# Subtle hint
	pass_hint_label = Label.new()
	pass_hint_label.text = "Ваша очередь голосовать"
	pass_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pass_hint_label.add_theme_font_size_override("font_size", 50)
	pass_hint_label.add_theme_color_override("font_color", Color(0.85, 0.82, 0.95, 0.85))
	column.add_child(pass_hint_label)

	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	column.add_child(spacer)

	# Styled button matching the rest of the UI
	var ready_button = Button.new()
	ready_button.text = "Начать голосование"
	ready_button.custom_minimum_size = Vector2(0, 96)
	ready_button.add_theme_font_size_override("font_size", 54)

	var btn_normal := _make_rounded_style(
		Color(0.18, 0.14, 0.40, 1.0),
		Color("#bf94e4"),          # light lavender at rest
		3, 48
	)
	var btn_hover := _make_rounded_style(
		Color(0.16, 0.13, 0.36, 1.0),
		Color("#6874ca"),          # darker periwinkle on hover
		3, 48
	)
	var btn_pressed := _make_rounded_style(
		Color(0.12, 0.09, 0.28, 1.0),
		Color("#4d57a6"),          # deeper still on press
		3, 48
	)
	ready_button.add_theme_stylebox_override("normal", btn_normal)
	ready_button.add_theme_stylebox_override("hover", btn_hover)
	ready_button.add_theme_stylebox_override("pressed", btn_pressed)
	ready_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	ready_button.pressed.connect(_on_ready_to_vote)
	column.add_child(ready_button)


# Показываем экран передачи устройства
func _show_pass_screen() -> void:
	var current_player = GameManager.players[
		GameManager.current_player_index
	]

	pass_name_label.text = str(current_player["name"])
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
