extends StaticBody2D

# KẾT NỐI ĐẾN CÁC NODE CON
@onready var portal_sprite: Sprite2D = $Sprite2D 
@onready var interaction_area: Area2D = $InteractionArea

# KHAI BÁO CÁC BIẾN ẢNH ĐỂ KÉO THẢ TRONG INSPECTOR
@export var img_hu: Texture2D    # Cong_Hu.jpg
@export var img_manh1: Texture2D # Manh1.jpg
@export var img_manh2: Texture2D # Manh2.jpg
@export var img_manh3: Texture2D # Manh3.jpg
@export var img_lanh: Texture2D  # Cong_Lanh.jpg

var can_interact = false

func _ready():
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)
	
	_update_portal_look()

func _on_body_entered(body):
	if body.is_in_group("player"):
		can_interact = true
		print("DEBUG_PORTAL: Đứng gần cổng.")

func _on_body_exited(body):
	if body.is_in_group("player"):
		can_interact = false

func _process(_delta):
	if can_interact and Input.is_action_just_pressed("interact"):
		_interact_with_portal()

func _interact_with_portal():
	# 🏆 TRƯỜNG HỢP 1: CỔNG ĐÃ LÀNH -> CHIẾN THẮNG & RESET
	if Global.is_portal_fixed:
		print("VICTORY: Chúc mừng phá đảo!")
		
		# Hiện dòng chữ thông báo (Tìm Label trong Group victory_label)
		for label in get_tree().get_nodes_in_group("victory_label"):
			label.visible = true
			if "text" in label:
				label.text = "CHÚC MỪNG! BẠN ĐÃ PHÁ ĐẢO GAME!"

		# Đợi 3 giây để người chơi tận hưởng chiến thắng
		await get_tree().create_timer(3.0).timeout
		
		# Xóa dữ liệu cũ và reset biến
		Global.delete_save_file()
		
		# Quay về Menu chính
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn") 
		return

	# 🛠️ TRƯỜNG HỢP 2: LẮP MẢNH VỠ
	var fragment_installed = false
	for i in range(1, 4):
		var item_id = "manh" + str(i)
		if Global.get_item_count(item_id) >= 1:
			Global.remove_material(item_id, 1)
			Global.portal_fragments_installed += 1
			fragment_installed = true
			
			var player = get_tree().get_first_node_in_group("player")
			if player and player.inventory_ui:
				player.inventory_ui.load_items(Global.inventory_data)
			break 

	if fragment_installed:
		if Global.portal_fragments_installed >= 3:
			Global.is_portal_fixed = true
		
		_update_portal_look()
		Global.save_to_file() 
	else:
		print("DEBUG_PORTAL: Bạn không có mảnh vỡ nào!")

func _update_portal_look():
	if not portal_sprite: return
	var count = Global.portal_fragments_installed
	if Global.is_portal_fixed:
		portal_sprite.texture = img_lanh
	elif count == 1:
		portal_sprite.texture = img_manh1
	elif count == 2:
		portal_sprite.texture = img_manh2
	elif count == 3: 
		portal_sprite.texture = img_manh3
	else:
		portal_sprite.texture = img_hu
