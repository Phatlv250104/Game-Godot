extends StaticBody2D # Đã đồng bộ theo cấu trúc StaticBody2D của bạn

@export var unique_id: String = "chest_fix_cola_01"

# ===== CHEST TYPE =====
@export var use_puzzle := true
@export var require_crowbar := false
@export var hit_to_open := 3

# ===== PUZZLE =====
@export var puzzle_image: String = "res://assets/sprites/MatMa2.jpg"

# ===== DEFAULT ITEMS =====
@export var default_names: Array[String] = []
@export var default_textures: Array[Texture2D] = []

var player_near = false
var is_solved = false
var chest_inventory = []
var current_hits := 0

@onready var sprite = $Sprite2D 

func _ready():
	add_to_group("vending_machines") 
	
	var interact_area = get_node_or_null("InteractArea")
	if interact_area:
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)

	chest_inventory.resize(16)
	chest_inventory.fill(null)

	# 🔥 LOGIC NẠP DỮ LIỆU: Ưu tiên nạp từ Global nếu đã từng tác động
	if Global.world_state.has(unique_id):
		var state_data = Global.world_state[unique_id]
		is_solved = (state_data.get("state") == "solved")
		current_hits = state_data.get("current_hits", 0)
		
		# Nạp lại danh sách vật phẩm từ bộ nhớ Global
		if state_data.has("chest_inventory"):
			chest_inventory = state_data["chest_inventory"]
		else:
			_load_default_items()
	else:
		# Lần đầu tiên thấy rương này thì mới nạp đồ mặc định
		_load_default_items()
		save_chest_state()

func take_damage(amount):
	if is_solved: return
	
	if require_crowbar:
		var hotbar = get_tree().get_first_node_in_group("hotbar_ui")
		if hotbar:
			var item_id = hotbar.get_active_item_id() if hotbar.has_method("get_active_item_id") else ""
			if not item_id in ["crowbar", "xà beng", "xabeng", "axe", "rìu"]:
				return

	current_hits += amount
	apply_hit_effects()
	save_chest_state()

	if current_hits >= hit_to_open:
		mark_as_solved()

func apply_hit_effects():
	if !sprite: return
	var tween = create_tween()
	tween.tween_property(sprite, "position", Vector2(3, 0), 0.05)
	tween.tween_property(sprite, "position", Vector2(-3, 0), 0.05)
	tween.tween_property(sprite, "position", Vector2(0, 0), 0.05)
	sprite.modulate = Color(2, 2, 2)
	create_tween().tween_property(sprite, "modulate", Color(1, 1, 1), 0.1)

func _process(_delta):
	if !player_near: return
	if Input.is_action_just_pressed("interact"):
		var chest_ui = get_tree().get_first_node_in_group("chest_ui")
		if chest_ui and chest_ui.visible and chest_ui.current_chest == self:
			chest_ui.hide_ui()
			return
		interact_with_chest()

func _on_body_entered(body):
	if body.is_in_group("player"): player_near = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_near = false
		var chest_ui = get_tree().get_first_node_in_group("chest_ui")
		if chest_ui and chest_ui.current_chest == self:
			chest_ui.hide_ui()

func interact_with_chest():
	if is_solved:
		open_chest_ui()
		return
	if use_puzzle:
		open_puzzle()
	elif require_crowbar:
		print("Rương kẹt rồi, đập nó đi!")

func open_puzzle():
	var puzzle = get_tree().get_first_node_in_group("puzzle_ui")
	if puzzle:
		puzzle.set_image(puzzle_image)
		puzzle.set_current_chest(self)
		puzzle.open_puzzle()

func open_chest_ui():
	var chest_ui = get_tree().get_first_node_in_group("chest_ui")
	if chest_ui: chest_ui.open_chest(self)

func mark_as_solved():
	is_solved = true
	save_chest_state()
	open_chest_ui()

# 🔥 HÀM LƯU: Cập nhật liên tục danh sách items hiện tại vào Global
func save_chest_state():
	Global.world_state[unique_id] = {
		"state": "solved" if is_solved else "locked",
		"current_hits": current_hits,
		"chest_inventory": chest_inventory.duplicate(), # Dùng duplicate để tránh lỗi tham chiếu
		"scene": Global.current_map
	}

func _load_default_items():
	for i in range(default_textures.size()):
		if i < 16 and default_textures[i] != null:
			chest_inventory[i] = {
				"name": default_names[i] if i < default_names.size() else "",
				"texture_path": default_textures[i].resource_path
			}

func _sync_new_items():
	# Hàm này không cần thiết nữa vì ta đã nạp trực tiếp từ Global ở Ready
	pass
