extends Area2D

@export var item_texture : Texture2D 
# Cực kì quan trọng: Định danh riêng cho chiếc rìu này trên map để Global lưu lại
@export var unique_id : String = "axe_map1_01" 

var is_player_near : bool = false
var player_node = null

func _ready():
	# Đảm bảo vào đúng group
	if not is_in_group("items"):
		add_to_group("items")
	
	# =====================
	# KIỂM TRA TRẠNG THÁI TỪ GLOBAL
	# Nếu trước đó đã nhặt rồi thì tự động biến mất luôn khi load map
	# =====================
	if Global.world_state.has(unique_id):
		var state_data = Global.world_state[unique_id]
		if typeof(state_data) == TYPE_DICTIONARY and state_data.get("state") == "picked":
			queue_free()
			return
	
	# Kết nối tín hiệu va chạm
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		is_player_near = true
		player_node = body
		# Mẹo: Ở đây bạn có thể gọi một hàm bật UI hiển thị dòng chữ "Nhấn E để nhặt"

func _on_body_exited(body):
	if body.is_in_group("player"):
		is_player_near = false
		player_node = null
		# Mẹo: Ẩn dòng chữ "Nhấn E để nhặt" đi

func _input(event):
	# Nếu Player đang ở gần và có phím được nhấn
	if is_player_near and event is InputEventKey and event.pressed:
		# Kiểm tra xem đó có phải là phím E không
		if event.keycode == KEY_F:
			pick_up_item()

func pick_up_item():
	if player_node and player_node.get("inventory_ui"):
		# 1. Thêm vào túi đồ
		player_node.inventory_ui.add_item(item_texture)
		print("Đã nhặt: Rìu (axe)")
		
		# 2. Cập nhật vào hệ thống Global để đánh dấu là ĐÃ NHẶT VĨNH VIỄN
		Global.world_state[unique_id] = {
			"state": "picked",
			"scene": Global.current_map
		}
		
		# 3. Xóa vật phẩm khỏi bản đồ
		queue_free()
