
extends Control

var word_list = []
var collected_jamo = []
var collected_indices = []
var needed_jamo = []

var cho = [
	"ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ",
	"ㄹ", "ㅁ", "ㅂ", "ㅃ", "ㅅ",
	"ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ",
	"ㅋ", "ㅌ", "ㅍ", "ㅎ"
]

var jung = [
	"ㅏ", "ㅐ", "ㅑ", "ㅒ", "ㅓ",
	"ㅔ", "ㅕ", "ㅖ", "ㅗ", "ㅘ",
	"ㅙ", "ㅚ", "ㅛ", "ㅜ", "ㅝ",
	"ㅞ", "ㅟ", "ㅠ", "ㅡ", "ㅢ",
	"ㅣ"
]

var jong = [
	"", "ㄱ", "ㄲ", "ㄳ", "ㄴ",
	"ㄵ", "ㄶ", "ㄷ", "ㄹ", "ㄺ",
	"ㄻ", "ㄼ", "ㄽ", "ㄾ", "ㄿ",
	"ㅀ", "ㅁ", "ㅂ", "ㅄ", "ㅅ",
	"ㅆ", "ㅇ", "ㅈ", "ㅊ", "ㅋ",
	"ㅌ", "ㅍ", "ㅎ"
]


func _ready():
	$LetterSpawner.letter_collected.connect(_on_letter_collected)
	load_words()


func load_words():
	var file = FileAccess.open("res://game_words.json", FileAccess.READ)

	if file == null:
		print("단어 파일을 찾을 수 없어요!")
		return

	var json_text = file.get_as_text()
	var data = JSON.parse_string(json_text)

	if data == null:
		print("단어 파일을 읽지 못했어요!")
		return

	word_list = data
	print("단어 불러오기 성공! 총 ", word_list.size(), "개")

	var random_word = word_list.pick_random()

	$TargetWordLabel.text = random_word["word"]

	var english_meaning = str(random_word.get("english", ""))
	english_meaning = english_meaning.split(":")[0].split(";")[0].strip_edges()
	$MeaningLabel.text = english_meaning

	split_word(random_word["word"])


func split_word(word):
	needed_jamo.clear()
	collected_jamo.clear()
	collected_indices.clear()

	for i in range(word.length()):
		var code = word.unicode_at(i) - 44032

		if code < 0 or code > 11171:
			continue

		var cho_index = int(code / 588)
		var jung_index = int((code % 588) / 28)
		var jong_index = code % 28

		needed_jamo.append(cho[cho_index])
		needed_jamo.append(jung[jung_index])

		if jong_index > 0:
			needed_jamo.append(jong[jong_index])

	print("필요한 자모: ", needed_jamo)

	$LetterSpawner.set_needed_jamo(needed_jamo)


func _on_letter_collected(letter_text):
	for i in range(needed_jamo.size()):
		if needed_jamo[i] == letter_text and not collected_indices.has(i):
			collected_jamo.append(letter_text)
			collected_indices.append(i)

			print("자모 획득: ", letter_text)
			print("획득한 자모: ", collected_jamo)

			break

	# 필요한 자모가 아니면 dazed 애니메이션 재생
	if not needed_jamo.has(letter_text):
		$Control/Sheep.play_dazed()

	if collected_indices.size() == needed_jamo.size():
		show_success()
		print("획득 완료! 말풍선 표시 시도")


func show_success():
	$LetterSpawner.stop_letters()
	$SuccessSound.play()

	$TargetWordLabel.hide()
	$MeaningLabel.hide()

	$Control/SuccessBubble.visible = true

	await get_tree().create_timer(1.0).timeout

	$Control/SuccessBubble.visible = false
	load_words()

	$TargetWordLabel.show()
	$MeaningLabel.show()

	$LetterSpawner.start_letters()


func stop_letters():
	set_process(false)

	for child in get_children():
		if child is Area2D:
			child.queue_free()
