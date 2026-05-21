extends Node2D

@onready var canvas_modulate = $CanvasModulate

# 🔥 Khóa để lưu trạng thái điện vào hệ thống Global
const POWER_KEY = "map_ki_thuat_power_on"

func _ready():
	# 🛠️ KIỂM TRA TRẠNG THÁI: Nếu Global báo đã bật điện rồi thì sáng đèn ngay
	if Global.world_state.get(POWER_KEY) == true:
		if canvas_modulate:
			canvas_modulate.color = Color.WHITE
		print("DEBUG_MAP: Điện đã bật từ trước, giữ đèn sáng.")
	
	# SỬA TÊN NODE CHUẨN: Kết nối lắng nghe tín hiệu từ node CauDao
	if has_node("CauDao"): 
		var cau_dao = get_node("CauDao")
		if not cau_dao.power_activated.is_connected(_on_cau_dao_power_activated):
			cau_dao.power_activated.connect(_on_cau_dao_power_activated)
		print("DEBUG_MAP: Đã kết nối lấy tín hiệu từ Cầu Dao thành công!")

# Hàm tự động chạy khi gạt cầu dao thành công
func _on_cau_dao_power_activated():
	print("DEBUG_MAP: Có điện! Đang bật đèn toàn map...")
	
	# 🔥 LƯU TRẠNG THÁI VÀO GLOBAL ĐỂ KHÔNG BỊ MẤT KHI ĐỔI MAP
	Global.world_state[POWER_KEY] = true
	Global.save_to_file()
	
	# Hiệu ứng làm map sáng bừng lên từ từ từ tối sang trắng trong 1.5 giây
	if canvas_modulate:
		var tween = create_tween()
		tween.tween_property(canvas_modulate, "color", Color.WHITE, 1.5)
