extends Area2D

@export var item_texture: Texture2D

# 🔥 ĐÃ BỎ @export: Không cho phép nhập ID tay trên Inspector nữa
# Điều này chống lỗi copy/paste node làm trùng ID
var unique_id: String = ""

var player_in_range = null
var is_picked = false 

func _ready():
	# 1. Tự động sinh ID siêu độc quyền: Kết hợp "bandage_" + TÊN NODE + TỌA ĐỘ X + TỌA ĐỘ Y
	# Ví dụ: bandage_Bandage2_150_200 (Đảm bảo 100% không bao giờ trùng nhau)
	var x_int = int(global_position.x)
	var y_int = int(global_position.y)
	unique_id = "bandage_" + name + "_" + str(x_int) + "_" + str(y_int)

	# 2. Kiểm tra xem CÁI BANDAGE CỤ THỂ NÀY đã bị nhặt chưa
	var state = Global.world_state.get(unique_id)
	
	if typeof(state) == TYPE_STRING and state == "picked":
		queue_free()
		return
	elif typeof(state) == TYPE_DICTIONARY and state.get("state") == "picked":
		queue_free()
		return

	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)

func _on_enter(body):
	if body.is_in_group("player"):
		player_in_range = body

func _on_exit(body):
	if body == player_in_range:
		player_in_range = null

func _process(_delta):
	if is_picked: return
	
	if player_in_range and Input.is_action_just_pressed("pick_item"):
		pick_up()

func pick_up():
	if is_picked: return
	
	if item_texture == null and has_node("Sprite2D"):
		item_texture = $Sprite2D.texture
	
	if item_texture == null:
		return

	if player_in_range.inventory_ui:
		is_picked = true 
		
		player_in_range.inventory_ui.add_item(item_texture)
		
		# Đánh dấu ĐÚNG ID CỦA CÁI BANDAGE NÀY là đã nhặt
		Global.world_state[unique_id] = {
			"state": "picked"
		}
		
		print("DEBUG: Da nhat vat pham ID: ", unique_id)
		
		queue_free()
