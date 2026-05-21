extends Area2D

# 1. KHAI BÁO BIẾN ĐỂ THAY ĐỔI TRONG EDITOR
@export var fragment_id: String = "" # Nhập 'manh1', 'manh2', hoặc 'manh3'
@export var texture: Texture2D       # Kéo ảnh Manh1.jpg hoặc Manh2.jpg vào đây
@export var unique_id: String = ""   # 🔥 QUAN TRỌNG: Đặt tên riêng cho mỗi mảnh trên map (VD: manh2_map4)

@onready var sprite = $Sprite2D

# Biến để kiểm tra Player có đang đứng trong vùng không
var player_in_range = null

func _ready():
	# 🔥 KIỂM TRA WORLD STATE: Nếu mảnh này đã bị nhặt trước đó, tự xóa luôn
	var id_to_check = unique_id if unique_id != "" else fragment_id
	if Global.world_state.get(id_to_check) == "picked":
		queue_free()
		return

	# Cập nhật hình ảnh khi game chạy
	if texture != null and sprite != null:
		sprite.texture = texture
	
	# 🔥 KẾT NỐI TÍN HIỆU (Signals)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	# Khi Player vào vùng, lưu lại body
	if body.is_in_group("player"):
		player_in_range = body
		print("Đã đứng trên mảnh vỡ. Nhấn F để nhặt.")

func _on_body_exited(body):
	# Khi Player rời vùng, xóa body
	if body == player_in_range:
		player_in_range = null

func _process(_delta):
	# 🔥 KIỂM TRA NHẤN PHÍM F KHI ĐANG ĐỨNG TRONG VÙNG
	if player_in_range != null:
		if Input.is_key_pressed(KEY_F):
			_pick_up()

func _pick_up():
	# 🔥 THÊM AN TOÀN: Kiểm tra Global có tồn tại không
	if !Global:
		print("LỖI: Không tìm thấy Global!")
		return
			
	if fragment_id == "":
		print("CẢNH BÁO: Mảnh vỡ này chưa được đặt ID!")
		return
	
	# Nhặt vật phẩm (Sử dụng texture hiện tại và ID đã đặt)
	if player_in_range.inventory_ui:
		player_in_range.inventory_ui.add_item(sprite.texture, fragment_id)
		
		# 🔥 SỬA LỖI: Đánh dấu vào World State là đã nhặt để không hiện lại
		var id_to_save = unique_id if unique_id != "" else fragment_id
		Global.world_state[id_to_save] = "picked"
		
		print("Đã nhặt thành công: ", fragment_id)
		
		# Lưu dữ liệu ngay để tránh mất đồ
		player_in_range.save_data()
		
		# Xóa mảnh vỡ khỏi bản đồ
		queue_free()
