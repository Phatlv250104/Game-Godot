extends Area2D

var speed: float = 250.0
var direction: Vector2 = Vector2.RIGHT

# --- ĐÂY LÀ 3 DÒNG BẠN CẦN THÊM ---
func _ready() -> void:
	var sprite = $AnimatedSprite2D
	sprite.play("fly")
	
	# Tắt vòng lặp bằng code cho chắc chắn (nếu bạn chưa tắt trong bảng SpriteFrames)
	# Tuy nhiên, cách tốt nhất là tắt biểu tượng Loop ở bảng SpriteFrames bên dưới
	
	# LỆNH XOAY ĐẠN: Giúp đầu viên đạn luôn hướng về phía mục tiêu
	# direction.angle() sẽ trả về góc của vector hướng bay
	rotation = direction.angle()

# -----------------------------------

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free() # Biến mất khi bay khỏi màn hình

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"): # Nếu trúng người chơi
		# body.take_damage(10)
		queue_free()
