extends Label

var fall_speed = 100.0

func _process(delta):
	position.y += fall_speed * delta

	if position.y >= 500:
		queue_free()
