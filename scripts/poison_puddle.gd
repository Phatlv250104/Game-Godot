extends Area2D

func _ready():
	$AnimatedSprite2D.play("start")
	# Sau 5 giây thì biến mất
	await get_tree().create_timer(5.0).timeout
	$AnimatedSprite2D.play("end")
	await $AnimatedSprite2D.animation_finished
	queue_free()

func _on_body_entered(body):
	if body.is_in_group("player"):
		# Gây sát thương liên tục hoặc làm chậm player ở đây
		pass
