extends Node2D

@onready var inventory_ui = $CanvasLayer/UI/InventoryUI
@onready var hotbar_ui = $CanvasLayer/UI/HotBarUI # Nhớ check đúng tên node HotBarUI

# KẾT NỐI CÁC THANH ĐIỀU KHIỂN HUD TOÀN DIỆN (BỔ SUNG)
@onready var hp_bar = $CanvasLayer/HUD/HPContainer/HPBar
@onready var hunger_bar = $CanvasLayer/HUD/HungerContainer/HungerBar
@onready var oxygen_container = $CanvasLayer/HUD/OxygenContainer
@onready var oxygen_bar = $CanvasLayer/HUD/OxygenContainer/OxygenBar
@onready var oxygen_time_label = $CanvasLayer/HUD/OxygenContainer/OxygenTimeLabel

# Tự động tìm kiếm nhãn chữ cảnh báo nguy hiểm độc lập
@onready var oxygen_warning_label = find_child("OxygenWarningLabel", true, false)

func _ready():
	# KẾT NỐI HOTBAR (THÊM ĐOẠN NÀY)
	if inventory_ui and hotbar_ui:
		inventory_ui.inventory_changed.connect(_on_inventory_updated)

	if Global.has_loaded_scene:
		_check_oxygen_visibility()
		_setup_player_hud_connections()
		return

	Global.has_loaded_scene = true
	Global.load_from_file()

	print("SAVE MAP:", Global.current_map)

	if Global.has_save and Global.current_map != "":
		await Global.transition_to_scene(Global.current_map, Vector2.ZERO)
	else:
		# Đăng ký chuẩn đường dẫn mặc định ban đầu vào Global
		var map_path = "res://scenes/map_tiep_tan.tscn"
		Global.current_map = map_path
		
		var map = load(map_path).instantiate()
		$MapContainer.add_child(map)
	
	# Kiểm tra ẩn hiện oxi và đồng bộ kết nối HUD chỉ số
	_check_oxygen_visibility()
	_setup_player_hud_connections()
	
	# Cập nhật hotbar lần đầu sau khi load dữ liệu Global
	_on_inventory_updated()

# 🔥 HÀM ĐÃ SỬA: TỰ ĐỘNG HIỆN CẢNH BÁO NẾU MÁY OXI CHƯA SỬA (BẤT KỂ MAP NÀO)
func _check_oxygen_visibility():
	if not oxygen_container: return
	if Global.current_map == null or Global.current_map == "": return
	var current_map_name = Global.current_map.get_file()
	var player = get_node_or_null("Player")
	
	# 🛠️ 1. KIỂM TRA TRẠNG THÁI MÁY OXI TOÀN CẦU
	# Nếu chưa sửa máy Oxi VÀ (đang ở map oxi HOẶC thảm họa đã được kích hoạt từ trước)
	if not Global.is_oxygen_machine_fixed and ("oxi" in current_map_name or Global.world_state.get("oxygen_disaster_active") == true):
		
		# Đánh dấu thảm họa bắt đầu (để khi thoát map oxi sang map khác vẫn dính)
		Global.world_state["oxygen_disaster_active"] = true
		
		oxygen_container.visible = true
		if oxygen_warning_label: oxygen_warning_label.visible = true
		
		if player and "oxygen" in player:
			player.max_oxygen = 300.0 # Ép giới hạn 5 phút
			if oxygen_bar: oxygen_bar.max_value = 300.0
			# Nếu mới kích hoạt thảm họa hoặc chuyển map mà oxi đang ở mức 10s thường, nạp lại 300s
			if player.oxygen <= 10.0:
				player.oxygen = 300.0
		return # Ưu tiên hiển thị cảnh báo máy hỏng lên hàng đầu

	# 🛠️ 2. XỬ LÝ NHÓM MAP GAME SINH TỒN THƯỜNG (Khi không có thảm họa máy hỏng)
	if "game" in current_map_name or "map_2" in current_map_name or "map_3" in current_map_name or "map_4" in current_map_name:
		oxygen_container.visible = true
		if oxygen_warning_label: oxygen_warning_label.visible = false
		
		if player and "oxygen" in player:
			player.max_oxygen = 300.0 if Global.has_oxygen_mask else 10.0
			if oxygen_bar: oxygen_bar.max_value = player.max_oxygen
			
	# 🛠️ 3. CÁC MAP KHÁC (HOẶC MÁY OXI ĐÃ SỬA XONG)
	else:
		oxygen_container.visible = false
		if oxygen_warning_label: oxygen_warning_label.visible = false

# HÀM KẾT NỐI ĐỒNG BỘ CHỈ SỐ PLAYER VÀO HUD
func _setup_player_hud_connections():
	var player = get_node_or_null("Player")
	if player:
		if player.has_signal("hp_changed") and not player.hp_changed.is_connected(_on_player_hp_changed):
			player.hp_changed.connect(_on_player_hp_changed)
		if player.has_signal("hunger_changed") and not player.hunger_changed.is_connected(_on_player_hunger_changed):
			player.hunger_changed.connect(_on_player_hunger_changed)
		if player.has_signal("oxygen_changed") and not player.oxygen_changed.is_connected(_on_player_oxygen_changed):
			player.oxygen_changed.connect(_on_player_oxygen_changed)
			
		if hp_bar and "hp" in player:
			if "max_hp" in player: hp_bar.max_value = player.max_hp
			hp_bar.value = player.hp
		if hunger_bar and "hunger" in player:
			if "max_hunger" in player: hunger_bar.max_value = player.max_hunger
			hunger_bar.value = player.hunger
		if oxygen_bar and "oxygen" in player:
			if "max_oxygen" in player: oxygen_bar.max_value = player.max_oxygen
			oxygen_bar.value = player.oxygen
			if oxygen_time_label:
				oxygen_time_label.text = str(int(player.oxygen)) + "s"

# CÁC HÀM XỬ LÝ ĐỔI GIÁ TRỊ TRÊN MÀN HÌÌNH HUD
func _on_player_hp_changed(new_hp):
	if hp_bar: hp_bar.value = new_hp

func _on_player_hunger_changed(new_hunger):
	if hunger_bar: hunger_bar.value = new_hunger

func _on_player_oxygen_changed(new_oxygen):
	if oxygen_bar: oxygen_bar.value = new_oxygen
	if oxygen_time_label:
		oxygen_time_label.text = str(int(new_oxygen)) + "s"
		
	# 🔥 CẬP NHẬT CHỮ CẢNH BÁO TOÀN CẢNH
	if oxygen_warning_label and oxygen_warning_label.visible:
		oxygen_warning_label.text = "HỆ THỐNG OXI TỔNG ĐANG HỎNG! CÒN LẠI: " + str(int(new_oxygen)) + "s"

# HÀM CẬP NHẬT (THÊM ĐOẠN NÀY)
func _on_inventory_updated():
	if hotbar_ui and inventory_ui:
		hotbar_ui.update_hotbar(inventory_ui.slots)
