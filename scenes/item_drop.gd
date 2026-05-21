extends Area2D

@export var item_texture: Texture2D
@export var unique_id = ""

var player_in_range = null

func _ready():
	if item_texture and has_node("Sprite2D"):
		$Sprite2D.texture = item_texture

	if unique_id == "":
		unique_id = "drop_" + str(global_position)

	if Global.world_state.has(unique_id):
		var state = Global.world_state[unique_id]
		if typeof(state) == TYPE_DICTIONARY:
			if state.get("state") == "picked":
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
		if player_in_range.inventory_ui:
			# 🔥 Lấy tên ID từ meta nếu có (dành cho slime drop), không thì để trống
			var custom_name = get_meta("item_id") if has_meta("item_id") else ""
			player_in_range.inventory_ui.add_item(item_texture, custom_name)

		Global.world_state[unique_id] = {"state": "picked"}
		queue_free()
