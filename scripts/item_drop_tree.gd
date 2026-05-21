extends Area2D

@export var item_texture: Texture2D
@export var unique_id = ""

var player_in_range = null

func _ready():

	# =====================
	# TẠO ID
	# =====================
	if unique_id == "":
		unique_id = "drop_" + str(global_position)

	# =====================
	# ĐÃ NHẶT -> XOÁ
	# =====================
	var state = Global.world_state.get(unique_id)

	if typeof(state) == TYPE_DICTIONARY:
		if state.get("state") == "picked":
			queue_free()
			return

	elif state == "picked":
		queue_free()
		return

	# =====================
	# HIỂN THỊ HÌNH
	# =====================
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

	# =====================
	# UPDATE WORLD STATE
	# =====================
	var parent_id = unique_id.replace("_drop", "")

	if parent_id != unique_id:

		Global.world_state[parent_id] = {
			"state": "cut"
		}

	# =====================
	# ĐÁNH DẤU ĐÃ NHẶT
	# =====================
	Global.world_state[unique_id] = {
		"state": "picked"
	}

	queue_free()
