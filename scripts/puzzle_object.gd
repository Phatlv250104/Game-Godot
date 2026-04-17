extends Area2D

var player_in_range = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Player":
		player_in_range = true

func _on_body_exited(body):
	if body.name == "Player":
		player_in_range = false

func _process(delta):
	if player_in_range and Input.is_action_just_pressed("interact"):
		open_puzzle()

func open_puzzle():
	# 🔥 LẤY PuzzleUI bằng group (chuẩn nhất)
	var puzzle = get_tree().get_first_node_in_group("puzzle_ui")
	
	if puzzle == null:
		print("❌ Không tìm thấy PuzzleUI (quên add group rồi!)")
		return
	
	# 👉 ĐỔI ẢNH Ở ĐÂY
	puzzle.set_image("res://assets/sprites/MatMa2.jpg")
	
	puzzle.open_puzzle()
