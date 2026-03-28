extends Control

@onready var slots = $Panel/GridContainer.get_children()

func add_item(texture: Texture2D):

	# 1. Tìm slot để stack
	for slot in slots:
		if slot.can_stack(texture):
			slot.set_item(texture)
			return

	# 2. Tìm slot trống
	for slot in slots:
		if slot.is_empty():
			slot.set_item(texture)
			return

	print("Inventory đầy!")
var items = []

func get_items():
	items.clear()
	for slot in slots:
		if slot.item_texture:
			items.append(slot.item_texture.resource_path)
	return items


func load_items(data):
	for i in range(slots.size()):
		slots[i].clear()
	
	for path in data:
		var tex = load(path)
		add_item(tex)
