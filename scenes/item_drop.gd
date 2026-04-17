extends Area2D

@export var item_texture: Texture2D
@export var unique_id = ""

var player_in_range = null

func _ready():
	# Hiển thị hình ảnh
	if item_texture and has_node("Sprite2D"):
		$Sprite2D.texture = item_texture

	# Tạo ID ngẫu nhiên nếu chưa có để tránh trùng state "picked" cũ
	if unique_id == "":
		unique_id = "drop_" + str(Time.get_ticks_msec()) + "_" + str(randi())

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
		if player_in_range.inventory_ui:
			player_in_range.inventory_ui.add_item(item_texture)

		# Cập nhật trạng thái cho Slime hoặc Tree nếu cần
		var parent_id = unique_id.replace("_drop", "")
		if Global.world_state.has(parent_id):
			if "slime" in unique_id: Global.world_state[parent_id] = "dead"
			if "tree" in unique_id: Global.world_state[parent_id] = "cut"
		
		# Lưu ID này đã nhặt
		Global.world_state[unique_id] = "picked"
		queue_free()
