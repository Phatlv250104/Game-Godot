extends Area2D

@export var move_offset := Vector2(-2024, 0)
# 1024 = chiều ngang 1 map (bạn chỉnh theo map của bạn)

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.global_position += move_offset
