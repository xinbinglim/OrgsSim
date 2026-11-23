extends VBoxContainer

@export var UI: Control

func _ready() -> void:
	UI.show_text($Dialogue, "Once upon a time,
Xin Bing want to organize haven", 20.0)
