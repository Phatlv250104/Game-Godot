extends Control

@onready var grid = $Panel/GridContainer
var current_chest = null 

func _ready():
	if not is_in_group("chest_ui"):
		add_to_group("chest_ui")
	for slot in grid.get_children():
		slot.gui_input.connect(_on_slot_clicked.bind(slot))
	hide()

func open_chest(chest_node):
	current_chest = chest_node
	update_chest_ui()
	show() 

func update_chest_ui():
	if not current_chest: return
	var slots = grid.get_children()
	for i in range(slots.size()):
		var slot = slots[i]
		var icon = slot.get_node("TextureRect")
		slot.set_meta("slot_index", i)
		
		# 🔥 KIỂM TRA: Nếu ô đó trong rương là null thì xóa hình ảnh hiển thị
		if i < current_chest.chest_inventory.size() and current_chest.chest_inventory[i] != null:
			var item_data = current_chest.chest_inventory[i]
			icon.texture = load(item_data["texture_path"])
			slot.set_meta("item_name", item_data["name"])
		else:
			icon.texture = null
			if slot.has_meta("item_name"): slot.remove_meta("item_name")

func _on_slot_clicked(event, slot):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var icon = slot.get_node("TextureRect")
		if icon.texture != null:
			var player = get_tree().get_first_node_in_group("player")
			if player and player.get("inventory_ui"):
				var item_name = slot.get_meta("item_name") if slot.has_meta("item_name") else ""
				
				# 1. Thêm vào túi đồ người chơi
				player.inventory_ui.add_item(icon.texture, item_name)
				
				# 2. Xóa khỏi dữ liệu rương ngay lập tức
				var idx = slot.get_meta("slot_index")
				current_chest.chest_inventory[idx] = null
				
				# 3. 🔥 QUAN TRỌNG: Gọi rương lưu lại trạng thái mới (đã mất đồ) vào Global
				if current_chest.has_method("save_chest_state"):
					current_chest.save_chest_state()
				elif current_chest.has_method("save_state"):
					current_chest.save_state()
				
				# 4. Làm mới giao diện
				update_chest_ui()

func hide_ui():
	current_chest = null
	hide()

func _input(event):
	if visible and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()

func add_item_to_chest(tex_path: String, item_name: String) -> bool:
	if not current_chest: return false
	for i in range(current_chest.chest_inventory.size()):
		if current_chest.chest_inventory[i] == null:
			current_chest.chest_inventory[i] = {"name": item_name, "texture_path": tex_path}
			if current_chest.has_method("save_chest_state"): current_chest.save_chest_state()
			update_chest_ui()
			return true
	return false
