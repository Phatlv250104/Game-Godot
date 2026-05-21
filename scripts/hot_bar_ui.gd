extends Control

@onready var hotbar_slots = $Panel/GridContainer.get_children()
@onready var grid_container = $Panel/GridContainer
@onready var selector = $Panel/Selector 

var active_slot_index = 0 

func update_hotbar(inventory_slots: Array):
	for i in range(10):
		if i < inventory_slots.size():
			var inv_slot = inventory_slots[i]
			var hot_slot = hotbar_slots[i]
			
			if inv_slot.item_texture != null:
				hot_slot.item_texture = inv_slot.item_texture
				hot_slot.quantity = inv_slot.quantity
				
				var i_name = inv_slot.get_meta("item_name") if inv_slot.has_meta("item_name") else ""
				hot_slot.set_meta("item_name", i_name)
				
				hot_slot.update_ui()
			else:
				hot_slot.clear_slot()
				hot_slot.set_meta("item_name", "")

func _process(_delta):
	if selector and hotbar_slots.size() > 0:
		var current_slot = hotbar_slots[active_slot_index]
		selector.position = grid_container.position + current_slot.position
		selector.position += Vector2(4, 4)

func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			active_slot_index = event.keycode - KEY_1
		elif event.keycode == KEY_0:
			active_slot_index = 9
			
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			active_slot_index = posmod(active_slot_index - 1, 10)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			active_slot_index = posmod(active_slot_index + 1, 10)

		var slot = hotbar_slots[active_slot_index]
		var item_id = slot.get_meta("item_name") if slot.has_meta("item_name") else ""
		var player = get_tree().get_first_node_in_group("player")
		if !player: return

		if event.button_index == MOUSE_BUTTON_LEFT:
			if item_id in ["axe", "rìu", "crowbar", "xà beng", "xabeng"]:
				player.use_tool(item_id, "attack")
			elif item_id in ["bandage", "băng gạc", "banggac1"]:
				if player.hp < player.max_hp:
					player.hp = min(player.hp + 2, player.max_hp)
					if player.hp_bar: player.hp_bar.value = player.hp
					consume_inventory_item(item_id)
			elif item_id in ["cola", "chocolate", "dohop"]:
				player.hunger = min(player.hunger + 25, player.max_hunger)
				if player.hunger_bar: player.hunger_bar.value = player.hunger
				consume_inventory_item(item_id)
			# 🔥 SỬA: Sử dụng mặt nạ và mất đồ
			elif item_id == "matna_oxi":
				if player.has_method("use_oxygen_mask"):
					player.use_oxygen_mask()
					consume_inventory_item(item_id) 

		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if item_id in ["axe", "rìu", "crowbar", "xà beng", "xabeng"]:
				player.use_tool(item_id, "interact")

func consume_inventory_item(item_id):
	var player = get_tree().get_first_node_in_group("player")
	if !player or !player.inventory_ui: return
	for slot in player.inventory_ui.slots:
		var slot_id = slot.get_meta("item_name") if slot.has_meta("item_name") else ""
		if slot_id == item_id:
			slot.quantity -= 1
			if slot.quantity <= 0:
				slot.clear_slot()
			else:
				slot.update_ui()
			break
	player.inventory_ui.inventory_changed.emit()
	if player.has_method("save_data"):
		player.save_data()
