extends Node

var Main = preload("res://UI/Main.tscn")

func _ready() -> void:
	if SaveManager.has_save():
		changetoGame.call_deferred()

func changetoGame():
	get_tree().change_scene_to_file("res://ui/main.tscn")
