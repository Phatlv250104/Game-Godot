extends Control

@onready var btn_start = $VBoxContainer/BtnStart
@onready var btn_reset = $VBoxContainer/BtnReset
@onready var btn_exit = $VBoxContainer/BtnExit

func _ready():
	# 🔥 LOAD SAVE khi vừa vào menu để kiểm tra trạng thái
	Global.load_from_file() 

	_update_menu_text()

	btn_start.pressed.connect(_on_start)
	btn_reset.pressed.connect(_on_reset)
	btn_exit.pressed.connect(_on_exit)

# 🔥 Hàm bổ sung để cập nhật chữ trên nút bấm mà không làm đổi cấu trúc
func _update_menu_text():
	if Global.has_save:
		btn_start.text = "Continue"
	else:
		btn_start.text = "New Game"
		
	btn_reset.text = "Reset Game"
	btn_exit.text = "Exit Game"

func _on_start():
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_reset():
	# 🔥 SỬA: Gọi hàm xóa file vật lý đã thêm trong Global để xóa sạch 100%
	if Global.has_method("delete_save_file"):
		Global.delete_save_file()
	else:
		# Dự phòng nếu bạn chưa cập nhật Global.gd
		Global.reset_all()
		Global.save_to_file() 
		
	# Cập nhật lại chữ trên nút ngay lập tức
	_update_menu_text()
	print("Game đã được Reset về trạng thái ban đầu!")

func _on_exit():
	get_tree().quit()
