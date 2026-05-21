extends Control

@onready var item_list = $Panel/ItemList
@onready var craft_button = $Panel/Button

func _ready():
	item_list.clear()
	item_list.add_item("Mặt nạ Oxi")
	
	if not craft_button.pressed.is_connected(_on_craft_pressed):
		craft_button.pressed.connect(_on_craft_pressed)

func _on_craft_pressed():
	var selected = item_list.get_selected_items()
	if selected.size() == 0:
		print("Hãy chọn một món đồ để chế tạo!")
		return
	
	var item_name = item_list.get_item_text(selected[0])
	
	if item_name == "Mặt nạ Oxi":
		if not Global.has_learned_mask_recipe:
			print("Thông báo: Bạn chưa có công thức cho món này!")
			return
		
		# 🔥 SỬA: Kiểm tra nguyên liệu theo ID chuẩn
		var c_vai = Global.get_item_count("vai")
		var c_nhay = Global.get_item_count("dichnhay")
		var c_oxi = Global.get_item_count("binh_oxi")
		
		if c_vai >= 1 and c_nhay >= 1 and c_oxi >= 1:
			# 🔥 SỬA: Trừ nguyên liệu
			Global.remove_material("vai", 1)
			Global.remove_material("dichnhay", 1)
			Global.remove_material("binh_oxi", 1)
			
			# 🔥 SỬA CHỖ NÀY: Logic cộng dồn thay vì append trực tiếp
			var found = false
			for item in Global.inventory_data:
				if item != null and item.get("name") == "matna_oxi":
					item["count"] += 1
					found = true
					break
			
			# Nếu trong túi chưa có mặt nạ nào thì mới thêm ô mới
			if not found:
				var mask_data = {
					"name": "matna_oxi",
					"count": 1,
					"path": "res://assets/sprites/MatNa1.png"
				}
				Global.inventory_data.append(mask_data)
			
			# Cập nhật UI ngay lập tức
			var player = get_tree().get_first_node_in_group("player")
			if player and player.inventory_ui:
				player.inventory_ui.load_items(Global.inventory_data)
			
			print("Chế tạo Mặt nạ Oxi thành công!")
			hide()
		else:
			print("Thông báo: Không đủ nguyên liệu! (Cần 1 vải, 1 dịch nhầy, 1 bình oxi)")
