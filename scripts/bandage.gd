extends Area2D

@export var item_texture: Texture2D
@export var unique_id: String = ""

var player_in_range = null

func _ready():
	# 1. Tự tạo ID dựa trên vị trí nếu chưa có
	if unique_id == "":
		unique_id = "static_item_" + str(global_position)

	# 2. Quan trọng: Kiểm tra trạng thái lưu
	if Global.world_state.get(unique_id) == "picked":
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
	if player_in_range and Input.is_action_just_pressed("pick_item"):
		pick_up()

func pick_up():
	# Lấy texture từ Sprite2D nếu quên gán trong Inspector
	if item_texture == null and has_node("Sprite2D"):
		item_texture = $Sprite2D.texture
	
	if item_texture == null:
		return

	if player_in_range.inventory_ui:
		player_in_range.inventory_ui.add_item(item_texture)
		
		# Đánh dấu đã nhặt để không hồi lại
		Global.world_state[unique_id] = "picked"
		queue_free()
