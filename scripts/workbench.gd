extends StaticBody2D

@onready var interaction_area = $InteractionArea
var is_player_near = false
var craft_ui = null

func _ready():
	# Tự động kết nối tín hiệu nếu chưa làm bằng tay trong Editor
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	
	# Tìm UI CraftingMenu trong Scene chính
	craft_ui = get_tree().root.find_child("CraftingMenu", true, false)

func _input(event):
	# Sử dụng hành động 'interact' (phím E) bạn đã thiết lập
	if is_player_near and event.is_action_pressed("interact"):
		if craft_ui:
			craft_ui.visible = !craft_ui.visible
			

func _on_body_entered(body):
	if body.name == "Player":
		is_player_near = true

func _on_body_exited(body):
	if body.name == "Player":
		is_player_near = false
		if craft_ui:
			craft_ui.hide()
			
