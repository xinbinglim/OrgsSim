extends Control

var tween: Tween

func show_text(label: Label ,next_line: String, chars_per_sec: float) -> void:
	label.text = next_line
	label.visible_ratio = 0.0
	
	if tween and tween.is_valid():
		tween.kill()
	
	var duration = label.text.length() / chars_per_sec
	
	tween = create_tween()
	tween.tween_property(label, "visible_ratio", 1.0, duration)
