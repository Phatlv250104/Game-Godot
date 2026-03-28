extends Panel

@onready var icon = $ItemIcon
@onready var label = $QuantityLabel

var item_texture: Texture2D = null
var quantity: int = 0
var max_stack: int = 99

func set_item(texture: Texture2D):
	# Nếu cùng item → cộng stack
	if item_texture == texture and quantity < max_stack:
		quantity += 1
	else:
		item_texture = texture
		quantity = 1
	
	update_ui()

func update_ui():
	if item_texture:
		icon.texture = item_texture
		icon.visible = true
		
		label.text = str(quantity)
		label.visible = quantity > 1
	else:
		icon.visible = false
		label.visible = false

func can_stack(texture: Texture2D) -> bool:
	return item_texture == texture and quantity < max_stack

func is_empty() -> bool:
	return item_texture == null
