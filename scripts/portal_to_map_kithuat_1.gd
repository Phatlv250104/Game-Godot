extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		if Global.is_transitioning:
			return
		# 🔥 LƯU TRẠNG THÁI
		body.save_data()
		# Chỉ cần gọi hàm từ Global, Global sẽ lo hết phần còn lại
		Global.transition_to_scene("res://scenes/map_ki_thuat.tscn", Vector2(-300, 40))
