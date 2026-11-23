extends Control

var tween: Tween
var latest_char: int

func _ready() -> void:
	await show_text($Center/Dialogue, "What's your name?",10.0)
	await get_tree().create_timer(1.0).timeout # Optional 1-second pause
	show_text($Center/Dialogue, "Once upon a time,
Xin Bing want to organize haven",10.0)

func show_text(label: Label ,next_line: String, chars_per_sec: float) -> void:
	label.text = next_line
	label.visible_characters = 0.0
	latest_char = 0
	
	if tween and tween.is_valid():
		tween.kill()
	
	var total_chars = label.text.length()
	if total_chars == 0 or chars_per_sec <= 0.0:
		label.visible_characters = -1
		return
	
	var duration = total_chars / chars_per_sec
	
	tween = create_tween()
	tween.tween_method(_on_type_step.bind(label), 0, total_chars, duration)
	await tween.finished

func _on_type_step(current_char:int, label: Label) ->void:
	label.visible_characters = current_char
	
	if current_char > latest_char:
		latest_char = current_char
		var char_just_typed: String = label.text[current_char-1]
		if char_just_typed != " ":
			$TypeSound.pitch_scale = randf_range(0.70,0.9)
			$TypeSound.play(0.02)
