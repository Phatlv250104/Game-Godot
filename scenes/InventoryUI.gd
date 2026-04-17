extends Control

@onready var slots = $Panel/GridContainer.get_children()

var items = []


# =====================
# ADD ITEM (GIỮ NGUYÊN)
# =====================
func add_item(texture: Texture2D):

	# 1. stack
	for slot in slots:
		if slot.can_stack(texture):
			slot.set_item(texture)
			return

	# 2. slot trống
	for slot in slots:
		if slot.is_empty():
			slot.set_item(texture)
			return

	print("Inventory đầy!")


# =====================
# SAVE (FIX quantity)
# =====================
func get_items():

	items.clear()

	for slot in slots:
		if slot.item_texture:

			items.append({
				"path": slot.item_texture.resource_path,
				"count": slot.quantity   # 🔥 FIX Ở ĐÂY
			})

	return items


# =====================
# LOAD (GIỮ NGUYÊN LOGIC)
# =====================
func load_items(data):

	for i in range(slots.size()):
		slots[i].clear_slot()

	for item_data in data:

		var tex = load(item_data["path"])
		var count = item_data["count"]

		for i in range(count):
			add_item(tex)
