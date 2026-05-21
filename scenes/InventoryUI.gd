extends Control

signal inventory_changed
@onready var slots = $Panel/GridContainer.get_children()

var items = []

func add_item(texture: Texture2D, custom_name: String = ""):
	if texture == null: return
	var item_id = custom_name if custom_name != "" else texture.resource_path.get_file().get_basename().to_lower()
	var item_path = texture.resource_path
	for slot in slots:
		if not slot.is_empty() and slot.item_texture.resource_path == item_path:
			if slot.quantity < slot.max_stack:
				slot.set_item(texture, 1) 
				slot.set_meta("item_name", item_id)
				_sync_and_save() 
				return
	for slot in slots:
		if slot.is_empty():
			slot.item_texture = texture
			slot.quantity = 1
			slot.set_meta("item_name", item_id)
			slot.update_ui()
			_sync_and_save() 
			return
	print("Inventory đầy!")

func _sync_and_save():
	inventory_changed.emit()
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("save_data"):
		player.save_data()

func get_items():
	var current_items = []
	for slot in slots:
		if slot.item_texture:
			current_items.append({
				"path": slot.item_texture.resource_path,
				"count": slot.quantity,
				"name": slot.get_meta("item_name") if slot.has_meta("item_name") else ""
			})
	return current_items

func load_items(data):
	for i in range(slots.size()):
		slots[i].clear_slot()
	for item_data in data:
		if FileAccess.file_exists(item_data["path"]):
			var tex = load(item_data["path"])
			var count = item_data["count"]
			var item_id = item_data["name"] if item_data.has("name") else item_data["path"].get_file().get_basename().to_lower()
			for slot in slots:
				if slot.is_empty():
					slot.item_texture = tex
					slot.quantity = count
					slot.set_meta("item_name", item_id)
					slot.update_ui()
					break
	inventory_changed.emit()
