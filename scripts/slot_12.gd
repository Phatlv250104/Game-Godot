extends Panel

@onready var icon = $ItemIcon
@onready var label = $QuantityLabel

var item_texture: Texture2D = null
var quantity: int = 0
var max_stack: int = 99

func set_item(texture: Texture2D, amount: int = 1):
	if is_empty() or (item_texture and item_texture.resource_path != texture.resource_path):
		item_texture = texture
		quantity = amount
	else:
		if quantity + amount <= max_stack:
			quantity += amount
		else:
			quantity = max_stack
	update_ui()

func can_stack(texture: Texture2D) -> bool:
	if is_empty(): return false
	return item_texture.resource_path == texture.resource_path and quantity < max_stack

func is_empty() -> bool:
	return item_texture == null

func update_ui():
	if item_texture:
		icon.texture = item_texture
		icon.visible = true
		label.text = str(quantity)
		label.visible = quantity > 1
	else:
		icon.visible = false
		label.visible = false

func clear_slot():
	item_texture = null
	quantity = 0
	if has_meta("item_name"):
		set_meta("item_name", "") 
	update_ui()

func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if quantity > 0:
				drop_item_to_world()

func drop_item_to_world():
	if not item_texture: return

	# 🔥 SỬA: Kiểm tra xem Chest UI có đang mở không
	var chest_ui = get_tree().get_first_node_in_group("chest_ui")
	if chest_ui and chest_ui.visible:
		var item_name = get_meta("item_name") if has_meta("item_name") else ""
		var success = chest_ui.add_item_to_chest(item_texture.resource_path, item_name)
		
		if success:
			if quantity > 1:
				quantity -= 1
				update_ui()
			else:
				clear_slot()
			
			# Đồng bộ Inventory
			var inventory = get_tree().get_first_node_in_group("inventory")
			if inventory and inventory.has_method("_sync_and_save"):
				inventory._sync_and_save()
			return # Cất vào rương thành công thì thoát, không vứt ra đất nữa

	# --- Logic vứt ra đất giữ nguyên ---
	var drop_scene = preload("res://scenes/item_drop.tscn")
	var drop_instance = drop_scene.instantiate()
	drop_instance.item_texture = item_texture
	drop_instance.unique_id = "p_drop_" + str(Time.get_ticks_msec()) + "_" + str(randi())
	
	var main_scene = get_tree().current_scene
	var player = main_scene.get_node_or_null("Player")
	var spawn_pos = get_global_mouse_position()
	
	if player:
		var offset = Vector2(randf_range(-20, 20), randf_range(-20, 20))
		spawn_pos = player.global_position + offset

	var map_container = main_scene.get_node_or_null("MapContainer")
	if map_container and map_container.get_child_count() > 0:
		map_container.get_child(0).add_child(drop_instance)
	else:
		main_scene.add_child(drop_instance)
	
	drop_instance.global_position = spawn_pos
	
	if quantity > 1:
		quantity -= 1
		update_ui()
	else:
		clear_slot()
		
	var inventory = get_tree().get_first_node_in_group("inventory")
	if inventory and inventory.has_method("_sync_and_save"):
		inventory._sync_and_save()

# --- Giữ nguyên các hàm kéo thả bên dưới ---
func _get_drag_data(_at_position):
	if is_empty(): return null
	var preview_texture = TextureRect.new()
	preview_texture.texture = item_texture
	preview_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_texture.custom_minimum_size = Vector2(40, 40)
	preview_texture.modulate = Color(1, 1, 1, 0.7)
	var preview = Control.new()
	preview.add_child(preview_texture)
	preview_texture.position = -preview_texture.custom_minimum_size / 2
	set_drag_preview(preview)
	return self

func _can_drop_data(_at_position, data):
	return typeof(data) == TYPE_OBJECT and data.has_method("is_empty")

func _drop_data(_at_position, data):
	var origin_slot = data
	var temp_tex = item_texture
	var temp_qty = quantity
	var temp_name = get_meta("item_name") if has_meta("item_name") else ""
	item_texture = origin_slot.item_texture
	quantity = origin_slot.quantity
	if origin_slot.has_meta("item_name"):
		set_meta("item_name", origin_slot.get_meta("item_name"))
	else:
		remove_meta("item_name")
	origin_slot.item_texture = temp_tex
	origin_slot.quantity = temp_qty
	if temp_name != "":
		origin_slot.set_meta("item_name", temp_name)
	else:
		origin_slot.remove_meta("item_name")
	update_ui()
	origin_slot.update_ui()
	var inventory = get_tree().get_first_node_in_group("inventory")
	if inventory and inventory.has_method("_sync_and_save"):
		inventory._sync_and_save()
