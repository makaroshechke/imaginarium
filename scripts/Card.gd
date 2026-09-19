extends TextureButton

@onready var card_image: TextureRect = $CardImage
@onready var border_rect: ReferenceRect = $ReferenceRect

var card_id: int = -1

signal card_selected(id: int, card_node: Control)

func _ready() -> void:
	pressed.connect(func(): card_selected.emit(card_id, self))

func setup(id: int) -> void:
	card_id = id
	
	# Гарантируем корректное отображение выделения
	if border_rect:
		border_rect.visible = false
	
	var path = GameManager.get_card_texture_path(id)
	
	if ResourceLoader.exists(path):
		var tex = load(path)
		if card_image:
			card_image.texture = tex
		else:
			# Если setup вызван до _ready
			$CardImage.texture = tex
	else:
		push_error("Не удалось найти текстуру по пути: " + str(path))

func select_card() -> void:
	if border_rect:
		border_rect.visible = true

func deselect_card() -> void:
	if border_rect:
		border_rect.visible = false
