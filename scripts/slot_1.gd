extends Panel

@onready var icon = $ItemIcon
@onready var label = $QuantityLabel

var item_texture: Texture2D = null
var quantity: int = 0
var max_stack: int = 99

# ========================
# SET ITEM / STACK
# ========================
func set_item(texture: Texture2D, amount: int = 1):
	if item_texture == texture and quantity < max_stack:
		quantity += amount
	else:
		item_texture = texture
		quantity = amount
	
	update_ui()

func can_stack(texture: Texture2D) -> bool:
	return item_texture == texture and quantity < max_stack

func is_empty() -> bool:
	return item_texture == null

# ========================
# UI
# ========================
func update_ui():
	if item_texture:
		icon.texture = item_texture
		icon.visible = true
		
		label.text = str(quantity)
		label.visible = quantity > 1
	else:
		icon.visible = false
		label.visible = false

# ========================
# CLEAR
# ========================
func clear_slot():
	item_texture = null
	quantity = 0
	update_ui()

# ========================
# INPUT (CLICK)
# ========================
func _gui_input(event):

	if event is InputEventMouseButton:

		# 🖱️ CLICK PHẢI → VỨT ITEM
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if quantity > 0:
				drop_item_to_world()

# ========================
# VỨT ITEM RA MAP
# ========================
func drop_item_to_world():
	var scene = preload("res://scenes//item_drop.tscn") # sửa path nếu khác
	
	var item = scene.instantiate()
	item.item_texture = item_texture
	
	get_tree().current_scene.add_child(item)
	
	# spawn tại vị trí chuột
	item.global_position = get_global_mouse_position()
	
	clear_slot()
