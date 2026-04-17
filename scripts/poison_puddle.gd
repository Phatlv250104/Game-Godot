extends Area2D

var damage_tick := 1.0 # 1 giây trừ máu 1 lần
var next_damage_time := 0.0

func _ready():
	$AnimatedSprite2D.play("start")
	await get_tree().create_timer(5.0).timeout
	$AnimatedSprite2D.play("end")
	await $AnimatedSprite2D.animation_finished
	queue_free()

func _process(_delta):
	# Kiểm tra tất cả vật thể đang đứng trong vũng độc
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			# Dùng Time của hệ thống để đếm nhịp trừ máu
			if Time.get_unix_time_from_system() > next_damage_time:
				body.take_damage(1) # Đứng trong độc trừ 1 máu mỗi giây
				next_damage_time = Time.get_unix_time_from_system() + damage_tick
