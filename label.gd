
extends Label

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing_right = true
var move_speed = 400.0
var jump_power = -600.0
var gravity = 1500.0
var jump_count = 0
var max_jumps = 3

var vertical_speed = 0.0
var ground_y = 0.0
var jumping = false

var is_dazed = false
var dazed_timer = 0.0
var dazed_duration = 1.0


func _ready():
	ground_y = position.y
	animated_sprite.play("walk_right")


func _process(delta):
	var direction = Input.get_axis("ui_left", "ui_right")

	# 좌우 이동
	position.x += direction * move_speed * delta
	position.x = clamp(
		position.x,
		40.0,
		get_viewport_rect().size.x - 150.0
	)

	# 바라보는 방향 기억
	if direction < 0:
		facing_right = false
	elif direction > 0:
		facing_right = true

	# 점프
	if Input.is_action_just_pressed("ui_accept") and jump_count < max_jumps:
		vertical_speed = jump_power
		jumping = true
		jump_count += 1

	# 중력과 착지
	if jumping:
		vertical_speed += gravity * delta
		position.y += vertical_speed * delta

		if position.y >= ground_y:
			position.y = ground_y
			vertical_speed = 0.0
			jumping = false
			jump_count = 0

	# dazed 시간 처리
	if is_dazed:
		dazed_timer -= delta

		if dazed_timer <= 0.0:
			is_dazed = false

	# 애니메이션
	if is_dazed:
		pass
	elif jumping:
		animated_sprite.play("jump")
	elif facing_right:
		animated_sprite.play("walk_right")
	else:
		animated_sprite.play("walk_left")


func play_dazed():
	if is_dazed:
		return

	is_dazed = true
	dazed_timer = dazed_duration
	animated_sprite.play("dazed")
