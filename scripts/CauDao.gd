extends StaticBody2D

# Tín hiệu phát ra khi điện thực sự được bật
signal power_activated

# Khai báo biến để kéo thả ảnh trong Inspector
@export var texture_on: Texture2D 
@export var texture_off: Texture2D

var is_near = false
var is_on = false

@onready var sprite = $Sprite2D

# 🔥 Khóa để lưu trạng thái điện vào hệ thống Global (Khớp với MapKiThuat)
const POWER_KEY = "map_ki_thuat_power_on"

func _ready():
	# 🛠️ KIỂM TRA TRẠNG THÁI: Nếu trong Global báo đã bật điện rồi thì chuyển trạng thái On ngay
	if Global.world_state.get(POWER_KEY) == true:
		is_on = true
		if texture_on:
			sprite.texture = texture_on
		print("DEBUG_CAUDAO: Cầu dao này đã được gạt từ trước.")
	else:
		is_on = false
		if texture_off:
			sprite.texture = texture_off
	
	# Tự động kết nối vùng tương tác
	if has_node("InteractionArea"):
		$InteractionArea.body_entered.connect(_on_body_entered)
		$InteractionArea.body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Player" or body.is_in_group("player"):
		is_near = true
		print("DEBUG_CAUDAO: Dung gan Cau Dao. Nhan E de gat!")

func _on_body_exited(body):
	if body.name == "Player" or body.is_in_group("player"):
		is_near = false
		print("DEBUG_CAUDAO: Da di xa Cau Dao.")

func _input(event):
	if is_near and event.is_action_pressed("interact"):
		# KIỂM TRA XEM TỦ ĐIỆN ĐÃ SỬA XONG CHƯA (Lấy từ Global)
		# Lưu ý: "electric_fixed" là biến bạn dùng ở mini-game sửa điện
		if "world_state" in Global and Global.world_state.get("electric_fixed", false):
			if not is_on:
				_activate_power()
			else:
				print("DEBUG_CAUDAO: Dien da bat roi, khong can gat nua.")
		else:
			print("DEBUG_CAUDAO: Can gat bi kẹt! Phai ra sua tu dien truoc da!")

func _activate_power():
	is_on = true
	if texture_on:
		sprite.texture = texture_on # Đổi sang ảnh CauGiao_On.jpg
	
	print("DEBUG_CAUDAO: XOẠCH! CAU DAO DA GAT! CO DIEN TOAN MAP!")
	
	# 🔥 Phát tín hiệu để Map bật đèn
	emit_signal("power_activated")
