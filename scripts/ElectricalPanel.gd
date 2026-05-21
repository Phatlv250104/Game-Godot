extends Control

signal puzzle_finished 

var is_drawing = false
var current_line: Line2D = null
var start_node: Button = null
var current_level = 1
var connections_done = 0
# THÊM BIẾN NÀY ĐỂ KHÓA TỦ
var is_finished = false 

var level_requirements = {
	1: 3,
	2: 3, 
	3: 5  
}

func _ready():
	add_to_group("electrical_panel")
	visible = false
	
	# Kiểm tra xem đố này đã được giải chưa (ví dụ: khi load lại map)
	if "world_state" in Global and Global.world_state.get("electric_fixed", false):
		_lock_panel()
	else:
		setup_level(1)
	
	if has_node("WireGameUI/ExitButton"):
		var exit_btn = $WireGameUI/ExitButton
		exit_btn.pressed.connect(_on_exit_pressed)
		
		# =========================================================
		# 🔥 TẠO CHỮ "THOÁT" ĐẬM NỔI BẬT CHO NÚT EXIT
		# =========================================================
		var lbl = Label.new()
		lbl.text = "THOÁT"
		
		# Căn chữ vào chính giữa nút Exit
		lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		
		# Cài đặt độ đậm và viền cho chữ (Sử dụng các thuộc tính Theme mặc định của Godot 4)
		lbl.add_theme_color_override("font_color", Color.WHITE) # Chữ màu trắng
		lbl.add_theme_color_override("font_outline_color", Color.BLACK) # Viền chữ màu đen
		lbl.add_theme_constant_override("outline_size", 6) # Độ dày viền (Càng to chữ càng đậm)
		lbl.add_theme_font_size_override("font_size", 16) # Kích thước chữ (Có thể chỉnh lại 14, 18 tùy bạn)
		
		# Vô hiệu hóa chuột của Label để nó không chắn chuột click của nút ExitButton
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		# Add chữ vào làm con của nút Exit
		exit_btn.add_child(lbl)
		# =========================================================

func _lock_panel():
	is_finished = true
	visible = false # Ẩn bảng đi khi đã hoàn thành
	# Bạn có thể hiển thị một thông báo hoặc chỉ đơn giản là không cho nó visible nữa
	#print("DEBUG_PANEL: Tủ điện đã được sửa xong. Sẽ không mở được nữa.")

func setup_level(lv_idx):
	if is_finished: return # Không thiết lập nếu đã xong
	
	current_level = lv_idx
	connections_done = 0
	is_drawing = false
	current_line = null
	start_node = null
	
	for child in $WireGameUI/WiresContainer.get_children():
		child.queue_free()
		
	$WireGameUI/PortsContainer/Level1.visible = (lv_idx == 1)
	$WireGameUI/PortsContainer/Level2.visible = (lv_idx == 2)
	$WireGameUI/PortsContainer/Level3.visible = (lv_idx == 3)

func _input(event):
	if not visible or is_finished: return # KHÓA HOẠT ĐỘNG
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var clicked_btn = _get_button_under_mouse()
			if clicked_btn and "_L" in clicked_btn.name:
				is_drawing = true
				start_node = clicked_btn
				current_line = Line2D.new()
				current_line.width = 8.0 
				var color_rect = clicked_btn.get_node_or_null("ColorRect")
				if color_rect: current_line.default_color = color_rect.color
				$WireGameUI/WiresContainer.add_child(current_line)
				var container = $WireGameUI/WiresContainer
				current_line.add_point(container.to_local(clicked_btn.global_position + clicked_btn.size / 2))
				current_line.add_point(container.to_local(get_global_mouse_position()))
				
		elif not event.pressed and is_drawing:
			is_drawing = false
			var end_node = _get_button_under_mouse()
			if end_node == null:
				if current_line: current_line.queue_free()
				return
			
			var is_correct = false
			if "_R" in end_node.name:
				var start_color = start_node.name.split("_")[0]
				var end_color = end_node.name.split("_")[0]
				if start_color == end_color:
					is_correct = true
					
			if is_correct:
				var container = $WireGameUI/WiresContainer
				current_line.set_point_position(1, container.to_local(end_node.global_position + end_node.size / 2))
				connections_done += 1
				check_status()
			else:
				if current_line: current_line.queue_free()

func _process(_delta):
	if is_drawing and current_line:
		current_line.set_point_position(1, $WireGameUI/WiresContainer.to_local(get_global_mouse_position()))

func _get_button_under_mouse() -> Button:
	if not visible or is_finished: return null
	var port_node = get_node("WireGameUI/PortsContainer/Level" + str(current_level))
	var mouse_pos = get_global_mouse_position()
	for btn in port_node.get_children():
		if btn is Button and btn.visible:
			if btn.get_global_rect().has_point(mouse_pos):
				return btn
	return null

func check_status():
	if connections_done >= level_requirements[current_level]:
		await get_tree().create_timer(0.5).timeout 
		if current_level < 3:
			setup_level(current_level + 1)
		else:
			print("DEBUG_PANEL: Hoàn thành toàn bộ đố!")
			_finish_puzzle() # Gọi hàm kết thúc

func _finish_puzzle():
	# LƯU TRẠNG THÁI VÀO GLOBAL
	if "world_state" in Global:
		Global.world_state["electric_fixed"] = true
		print("DEBUG_PANEL: Đã lưu trạng thái electric_fixed = true vào Global.")
	
	emit_signal("puzzle_finished") # Phát tín hiệu (nếu có ai đang lắng nghe)
	_lock_panel() # Khóa tủ ngay lập tức
	hide() # Ẩn bảng

func _on_exit_pressed():
	if is_finished: return
	hide()
