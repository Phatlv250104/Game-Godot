extends Area2D

var speed: float = 250.0
var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	var sprite = $AnimatedSprite2D
	sprite.play("fly")
	# Xoay đạn theo hướng bay
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	# Xóa đạn khi bay ra khỏi màn hình
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	# Nếu trúng Player
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(2)
		queue_free() # Xóa đạn ngay lập tức
	
	# Nếu trúng tường (TileMapLayer)
	elif body is TileMapLayer:
		queue_free() # Đụng tường cũng mất luôn cho chân thực
