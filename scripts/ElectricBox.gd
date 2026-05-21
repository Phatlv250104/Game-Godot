extends StaticBody2D

var is_near = false

func _ready():
	if not $InteractionArea.body_entered.is_connected(_on_interaction_area_body_entered):
		$InteractionArea.body_entered.connect(_on_interaction_area_body_entered)
	if not $InteractionArea.body_exited.is_connected(_on_interaction_area_body_exited):
		$InteractionArea.body_exited.connect(_on_interaction_area_body_exited)

func _on_interaction_area_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		is_near = true
		# Kiểm tra trực tiếp trạng thái từ Global để hiển thị thông báo chuẩn
		if "world_state" in Global and Global.world_state.get("electric_fixed", false):
			print("DEBUG_ELECTRICBOX: Tủ điện đã được sửa xong. Không thể tương tác nữa.")
		else:
			print("DEBUG_ELECTRICBOX: Player đã vào vùng. Nhấn E để mở.")

func _on_interaction_area_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		is_near = false
		var ui = _get_electrical_panel_ui()
		if ui and ui.visible:
			ui.visible = false
			print("DEBUG_ELECTRICBOX: Tự động đóng do đi xa.")

func _get_electrical_panel_ui():
	var ui_nodes = get_tree().get_nodes_in_group("electrical_panel")
	if ui_nodes.size() > 0:
		return ui_nodes[0]
	return null

func _input(event):
	if is_near and event.is_action_pressed("interact"):
		# KHÓA KHÔNG CHO PHÉP MỞ LÊN NẾU ĐÃ SỬA XONG
		if "world_state" in Global and Global.world_state.get("electric_fixed", false):
			print("DEBUG_ELECTRICBOX: Tủ điện đã được sửa, không thể mở lại.")
			return
			
		var ui = _get_electrical_panel_ui()
		
		if ui:
			# FIX LỖI: Sử dụng visible trực tiếp thay vì gọi hàm không tồn tại
			if not ui.visible:
				ui.visible = true
				if ui.has_method("setup_level"):
					ui.setup_level(ui.current_level) # Mở lại đúng level đang chơi
				print("DEBUG_ELECTRICBOX: Mở Bảng Điện.")
			else:
				ui.visible = false
				print("DEBUG_ELECTRICBOX: Đóng Bảng Điện.")
		else:
			print("DEBUG_ELECTRICBOX: Lỗi - Không tìm thấy UI.")
