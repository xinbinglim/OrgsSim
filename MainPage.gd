extends Node

var Main = preload("res://UI/Main.tscn")

func changetoGame():
	get_tree().change_scene_to_file("res://ui/main.tscn")
