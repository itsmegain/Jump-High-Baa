
extends Node

signal letter_collected(letter_text)
@onready var sheep_sound = $"../small sheep"
var needed_jamo = []
var required_index = 0

var random_jamo = [
	"ㄱ", "ㄴ", "ㄷ", "ㄹ", "ㅁ", "ㅂ",
	"ㅅ", "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ",
	"ㅍ", "ㅎ", "ㄲ", "ㄸ", "ㅃ", "ㅆ", "ㅉ",
	"ㅏ", "ㅐ", "ㅑ", "ㅒ", "ㅓ", "ㅔ",
	"ㅕ", "ㅖ", "ㅗ", "ㅘ", "ㅙ", "ㅚ",
	"ㅛ", "ㅜ", "ㅝ", "ㅞ", "ㅟ", "ㅠ",
	"ㅡ", "ㅢ", "ㅣ"
]

var random_remaining = 0
var spawn_timer = 0.0
var spawn_interval = 1.3


func set_needed_jamo(jamo_list):
	needed_jamo = jamo_list.duplicate()
	required_index = 0
	random_remaining = 0
	spawn_timer = 0.0
	spawn_required_letter()


func _process(delta):
	if needed_jamo.is_empty():
		return

	spawn_timer += delta

	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_required_letter()


func spawn_required_letter():
	if needed_jamo.is_empty():
		return

	if random_remaining > 0:
		var random_letter = random_jamo.pick_random()
		spawn_letter(random_letter)
		random_remaining -= 1
		return

	var letter_text = needed_jamo[required_index]
	spawn_letter(letter_text)

	required_index += 1

	if required_index >= needed_jamo.size():
		required_index = 0

	random_remaining = randi_range(1, 2)


func spawn_letter(letter_text):
	var letter_area = Area2D.new()

	var letter = Label.new()
	letter.text = letter_text
	letter.add_theme_font_size_override("font_size", 80)

	var font = load("res://Jua,Press_Start_2P/Jua/Jua-Regular.ttf")
	letter.add_theme_font_override("font", font)

	letter_area.add_child(letter)

	var collision = CollisionShape2D.new()
	var rectangle = RectangleShape2D.new()
	rectangle.size = Vector2(80, 80)
	collision.shape = rectangle
	letter_area.add_child(collision)

	letter_area.area_entered.connect(
		_on_letter_area_entered.bind(letter_area, letter_text)
	)

	var screen_width = get_viewport().get_visible_rect().size.x

	letter_area.position = Vector2(
		randf_range(50, screen_width - 100),
		-50
	)

	add_child(letter_area)

	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	tween.tween_property(letter_area, "position:y", 500.0, 4.0)
	tween.tween_callback(letter_area.queue_free)

func _on_letter_area_entered(area, letter_area, letter_text):
	if area.is_in_group("player"):
		sheep_sound.play()
		print("자모 획득: ", letter_text)
		letter_collected.emit(letter_text)
		letter_area.queue_free()

func stop_letters():
	set_process(false)

	for child in get_children():
		if child is Area2D:
			child.queue_free()


func start_letters():
	set_process(true)
