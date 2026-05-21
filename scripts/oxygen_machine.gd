extends StaticBody2D

@onready var machine_sprite: Sprite2D = $MachineSprite
@onready var interaction_area: Area2D = $InteractionArea

var img_broken = preload("res://assets/sprites/MayOxi_Hu.png")
var img_fixed = preload("res://assets/sprites/MayOxi_Lanh.png")
var can_interact = false

func _ready():
	if not "is_oxygen_machine_fixed" in Global:
		Global.set("is_oxygen_machine_fixed", false)

	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)
	
	_update_machine_look()

func _on_body_entered(body):
	if body.is_in_group("player"): can_interact = true

func _on_body_exited(body):
	if body.is_in_group("player"): can_interact = false

func _process(_delta):
	if can_interact:
		if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("ui_accept"):
			_interact_with_machine()

func _interact_with_machine():
	if not Global.is_oxygen_machine_fixed:
		# SỬA: Kiểm tra nguyên liệu sửa máy
		var has_sat = Global.get_item_count("satvun") >= 1
		var has_loi = Global.get_item_count("loinangluong") >= 1
		var has_loc = Global.get_item_count("bolockhi") >= 1
		
		if has_sat and has_loi and has_loc:
			# 🔥 SỬA: Trừ nguyên liệu sửa máy
			Global.remove_material("satvun", 1)
			Global.remove_material("loinangluong", 1)
			Global.remove_material("bolockhi", 1)
			
			Global.is_oxygen_machine_fixed = true
			_update_machine_look()
			
			# Cập nhật UI/Hòm đồ ngay sau khi trừ
			var main = get_tree().current_scene
			var player = get_tree().get_first_node_in_group("player")
			if player and player.inventory_ui:
				player.inventory_ui.load_items(Global.inventory_data)
			if main and main.has_method("_check_oxygen_visibility"):
				main._check_oxygen_visibility()
			print("Sửa máy thành công!")
		else:
			print("Thiếu linh kiện! (Cần 1 sắt vụn, 1 lõi, 1 bộ lọc)")
	else:
		# Lấy bình oxi
		var player = get_tree().get_first_node_in_group("player")
		if player and player.inventory_ui:
			var o2_tex = preload("res://assets/sprites/Binh_Oxi.png") 
			player.inventory_ui.add_item(o2_tex, "binh_oxi")
			print("Đã nhận 1 Bình Oxi.")

func _update_machine_look():
	if machine_sprite:
		machine_sprite.texture = img_fixed if Global.is_oxygen_machine_fixed else img_broken
