extends Control

@onready var btn_start = $VBoxContainer/BtnStart
@onready var btn_reset = $VBoxContainer/BtnReset
@onready var btn_exit = $VBoxContainer/BtnExit

func _ready():

	Global.load_from_file() # 🔥 LOAD SAVE

	if Global.has_save:
		btn_start.text = "Continue"
	else:
		btn_start.text = "New Game"
		
	btn_reset.text = "Reset Game"
	btn_exit.text = "Exit Game"

	btn_start.pressed.connect(_on_start)
	btn_reset.pressed.connect(_on_reset)
	btn_exit.pressed.connect(_on_exit)


func _on_start():
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_reset():
	Global.reset_all()
	Global.save_to_file() # 🔥 xóa luôn file save
	btn_start.text = "New Game"


func _on_exit():
	get_tree().quit()
