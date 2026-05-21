extends Area2D

@export var item_texture : Texture2D 
# 🔥 Định danh riêng cho xà beng này để Global lưu lại trạng thái
@export var unique_id : String = "crowbar_map1_01" 

var is_player_near : bool = false
var player_node = null

func _ready():
	# Đảm bảo vào đúng group items
	if not is_in_group("items"):
		add_to_group("items")
	
	# =====================
	# KIỂM TRA TRẠNG THÁI TỪ GLOBAL
	# Nếu đã nhặt rồi thì xóa node ngay khi load map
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

func _on_body_exited(body):
	if body.is_in_group("player"):
		is_player_near = false
		player_node = null

func _input(event):
	# Nếu Player đang ở gần và nhấn phím F
	if is_player_near and event is InputEventKey and event.pressed:
		if event.keycode == KEY_F:
			pick_up_item()

func pick_up_item():
	if player_node and player_node.get("inventory_ui"):
		# 1. Thêm vào túi đồ
		player_node.inventory_ui.add_item(item_texture)
		
		# 🔥 Quan trọng: Gán meta để Hotbar nhận diện đây là xà beng
		# Tìm slot vừa thêm ảnh vào để set_meta
		for slot in player_node.inventory_ui.slots:
			if slot.item_texture == item_texture:
				slot.set_meta("item_name", "xabeng") # Khớp với ID trong hot_bar_ui của bạn
				break
				
		print("Đã nhặt: Xà beng (crowbar)")
		
		# 2. Cập nhật vào hệ thống Global để đánh dấu là ĐÃ NHẶT VĨNH VIỄN
		Global.world_state[unique_id] = {
			"state": "picked",
			"scene": Global.current_map
		}
		
		# 3. Xóa vật phẩm khỏi bản đồ
		queue_free()
