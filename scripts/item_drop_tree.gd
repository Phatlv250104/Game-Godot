extends Area2D

@export var item_texture: Texture2D
@export var unique_id = ""

var player_in_range = null

func _ready():
	# Khúc gỗ rơi ra thường có ID được cây gán sẵn (ví dụ: "tree_1_drop")
	if unique_id == "":
		unique_id = "drop_" + str(global_position)

	# Nếu đã nhặt khúc gỗ này rồi thì xóa
	if Global.world_state.get(unique_id) == "picked":
		queue_free()
		return

	# Cập nhật hình ảnh hiển thị
	if item_texture and has_node("Sprite2D"):
		$Sprite2D.texture = item_texture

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
	if player_in_range.inventory_ui:
		player_in_range.inventory_ui.add_item(item_texture)

		# Cập nhật trạng thái Cây đã bị chặt
		var parent_id = unique_id.replace("_drop", "")
		
		# Chỉ cập nhật state 'cut' nếu ID gốc tồn tại
		if parent_id != unique_id:
			Global.world_state[parent_id] = "cut"
		
		# Đánh dấu khúc gỗ này đã bị nhặt
		Global.world_state[unique_id] = "picked"

		queue_free()
