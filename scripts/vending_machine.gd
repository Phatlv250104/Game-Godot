extends StaticBody2D

@export var unique_id: String = "vending_machine_map1_01"
@export var hp: int = 3 
@export var is_broken: bool = false
@export var default_names: Array[String] = ["chocolate", "chocolate", "chocolate", "cola", "cola", "dohop", "dohop"]
@export var default_textures: Array[Texture2D] = [] 

var player_near = false
var chest_inventory = []

@onready var sprite = $Sprite2D
@onready var particles = $CPUParticles2D

func _ready():
	add_to_group("vending_machines")
	chest_inventory.resize(16)
	chest_inventory.fill(null)
	
	# 🔥 LOGIC NẠP DỮ LIỆU: Ưu tiên nạp từ Global nếu đã từng hỏng hoặc bị lấy đồ
	if Global.world_state.has(unique_id):
		var data = Global.world_state[unique_id]
		is_broken = data.get("is_broken", false)
		# Nạp lại danh sách vật phẩm từ bộ nhớ Global
		chest_inventory = data.get("inventory", [])
		
		if is_broken:
			if particles: particles.emitting = true
			sprite.modulate = Color(0.6, 0.6, 0.6)
	else:
		# Lần đầu tiên nạp map thì nạp đồ mặc định
		_load_default_items()
		save_state()

func _load_default_items():
	for i in range(default_textures.size()):
		if i < 16 and i < default_textures.size() and default_textures[i] != null:
			chest_inventory[i] = {
				"name": default_names[i] if i < default_names.size() else "",
				"texture_path": default_textures[i].resource_path
			}

func take_damage(amount):
	if is_broken: return
	hp -= amount
	apply_hit_effects()
	if hp <= 0: break_machine()

func apply_hit_effects():
	var tween = create_tween()
	tween.tween_property(sprite, "position", Vector2(3, 0), 0.05)
	tween.tween_property(sprite, "position", Vector2(-3, 0), 0.05)
	tween.tween_property(sprite, "position", Vector2(0, 0), 0.05)
	sprite.modulate = Color(2, 2, 2)
	var flash_tween = create_tween()
	flash_tween.tween_property(sprite, "modulate", Color(1, 1, 1), 0.1)

func break_machine():
	is_broken = true
	if particles: particles.emitting = true
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(0.5, 0.5, 0.5), 0.5)
	save_state()

func _process(_delta):
	if player_near and is_broken and Input.is_action_just_pressed("interact"):
		var chest_ui = get_tree().get_first_node_in_group("chest_ui")
		if chest_ui:
			# Nếu đang mở chính máy này -> Đóng
			if chest_ui.visible and chest_ui.current_chest == self:
				chest_ui.hide_ui()
			else:
				# Nếu đang đóng hoặc mở cái khác -> Mở máy này
				open_vending_inventory()
			get_viewport().set_input_as_handled()

func open_vending_inventory():
	var chest_ui = get_tree().get_first_node_in_group("chest_ui")
	if chest_ui: chest_ui.open_chest(self) 

# 🔥 HÀM LƯU: Phải duplicate mảng để tránh lỗi tham chiếu và lưu vào bộ nhớ Global
func save_state():
	Global.world_state[unique_id] = {
		"is_broken": is_broken,
		"inventory": chest_inventory.duplicate(), # 🔥 PHẢI DUPLICATE để lưu trạng thái hòm đồ hiện tại
		"scene": Global.current_map
	}

func _on_interact_area_body_entered(body):
	if body.is_in_group("player"): player_near = true

func _on_interact_area_body_exited(body):
	if body.is_in_group("player"): 
		player_near = false
		var chest_ui = get_tree().get_first_node_in_group("chest_ui")
		if chest_ui and chest_ui.current_chest == self:
			chest_ui.hide_ui()
