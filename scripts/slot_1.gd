extends Panel

@onready var icon = $ItemIcon
@onready var label = $QuantityLabel

var item_texture: Texture2D = null
var quantity: int = 0
var max_stack: int = 99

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
	update_ui()

func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if quantity > 0:
				drop_item_to_world()

func drop_item_to_world():
	if not item_texture: return

	var drop_scene = preload("res://scenes/item_drop.tscn")
	var drop_instance = drop_scene.instantiate()
	
	drop_instance.item_texture = item_texture
	# Gán ID mới hoàn toàn để không bao giờ bị dính state "picked"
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
