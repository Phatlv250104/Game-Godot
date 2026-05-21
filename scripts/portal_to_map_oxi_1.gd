extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		if Global.is_transitioning:
			return
		
		# SỬA ĐƯỜNG DẪN CHUẨN: Tìm node CauDao nằm cùng cấp trên cây Scene
		var cau_dao = get_node_or_null("../CauDao")
		
		# CHỈ CHO PHÉP QUA MAP KHI CẦU DAO ĐÃ BẬT (is_on == true)
		if cau_dao and cau_dao.is_on:
			# 🔥 GIỮ NGUYÊN CODE GỐC CỦA BẠN
			body.save_data()
			Global.transition_to_scene("res://scenes/map_oxi.tscn", Vector2(-440, 40))
		else:
			# Nếu chưa gạt cầu dao, chặn lại không cho chuyển map
			print("DEBUG_PORTAL: Cửa điện tử chưa có nguồn điện! Hãy gạt Cầu Dao tổng trước.")
