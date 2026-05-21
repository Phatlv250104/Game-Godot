extends Area2D

var is_transitioning = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player") and not is_transitioning:
		if Global.is_transitioning:
			return
		if Global.maze_completed:
			# NẾU ĐÃ GIẢI XONG: Bay thẳng Map 4 thực
			Global.transition_to_scene("res://scenes/map_4.tscn", Vector2(-350, 0))
			return

		is_transitioning = true
		if body.has_method("save_data"): body.save_data()
		
		Global.is_inside_maze = true
		Global.maze_entry_source = "map_3"
		Global.target_spawn_id = "Spawn_Left"
		Global.maze_fail_scene = "res://scenes/map_3.tscn"
		Global.maze_fail_pos = Vector2(400, 35)
		
		Global.transition_to_scene("res://scenes/map_4_ao_anh.tscn", Vector2.ZERO)
