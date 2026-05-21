extends Node2D

@onready var spawn_points = $SpawnPoints
@onready var clues = $Clues

var is_transitioning = false 
var can_detect = false 

func _ready():
	is_transitioning = false
	can_detect = false
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	var player = get_tree().current_scene.get_node_or_null("Player")
	
	if player and Global.target_spawn_id != "":
		var spawn_marker = spawn_points.get_node_or_null(Global.target_spawn_id)
		if spawn_marker:
			player.global_position = spawn_marker.global_position
			Global.target_spawn_id = "" # Xóa lệnh spawn ngay để tránh loop
			
	# 🦋 LUÔN CẬP NHẬT BƯỚM KHI VÀO MAP ẢO ẢNH
	_update_clues()

	# Chống spawn dính cổng
	await get_tree().create_timer(0.3).timeout
	can_detect = true

func _update_clues():
	# Ẩn tất cả bướm trước
	for clue in clues.get_children(): 
		clue.hide()
		
	var current_step_index = Global.current_maze_step - 1
	# Kiểm tra xem chuỗi mê cung có tồn tại và hợp lệ không
	if Global.maze_sequence.size() > 0 and current_step_index < Global.maze_sequence.size():
		var correct_dir = Global.maze_sequence[current_step_index]
		var clue_node = clues.get_node_or_null("Clue_" + correct_dir)
		if clue_node:
			clue_node.show()
			if clue_node.has_method("play"):
				clue_node.play()

func process_portal(portal_direction: String):
	if not can_detect or is_transitioning: return
	is_transitioning = true
	can_detect = false
	
	# Kiểm tra xem bước hiện tại có hợp lệ không
	var current_idx = Global.current_maze_step - 1
	if current_idx >= 0 and current_idx < Global.maze_sequence.size():
		var correct_dir = Global.maze_sequence[current_idx]
		
		if portal_direction == correct_dir:
			Global.current_maze_step += 1
			if Global.current_maze_step > Global.maze_sequence.size():
				_finish_maze()
			else:
				_reload_maze(portal_direction)
		else:
			_fail_maze()
	else:
		_fail_maze()

func _reload_maze(entered_door: String):
	Global.target_spawn_id = "Spawn_" + _get_opposite_direction(entered_door)
	Global.transition_to_scene("res://scenes/map_4_ao_anh.tscn", Vector2.ZERO)

func _fail_maze():
	Global.is_inside_maze = false
	Global.current_maze_step = 1
	Global.target_spawn_id = "" 
	Global.transition_to_scene(Global.maze_fail_scene, Global.maze_fail_pos)

func _finish_maze():
	Global.is_inside_maze = false
	Global.maze_completed = true # 🔥 Khóa mê cung, từ giờ đi vào cổng sẽ sang thẳng Map 4
	Global.current_maze_step = 1
	
	# KIỂM TRA NGUỒN VÀO ĐỂ ĐƯA PLAYER ĐẾN ĐÚNG TỌA ĐỘ Ở MAP 4
	if Global.maze_entry_source == "game":
		Global.transition_to_scene("res://scenes/map_4.tscn", Vector2(0, -200))
	elif Global.maze_entry_source == "map_3":
		Global.transition_to_scene("res://scenes/map_4.tscn", Vector2(-350, 0))
	else:
		Global.transition_to_scene("res://scenes/map_4.tscn", Vector2(100, 100))

func _get_opposite_direction(dir: String) -> String:
	match dir:
		"Up": return "Down"
		"Down": return "Up"
		"Left": return "Right"
		"Right": return "Left"
	return "Up"

func _on_portal_up_body_entered(body):
	if body.is_in_group("player"): process_portal("Up")
func _on_portal_down_body_entered(body):
	if body.is_in_group("player"): process_portal("Down")
func _on_portal_left_body_entered(body):
	if body.is_in_group("player"): process_portal("Left")
func _on_portal_right_body_entered(body):
	if body.is_in_group("player"): process_portal("Right")
