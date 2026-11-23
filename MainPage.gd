extends Node

func changetoGame():
	$Game.visible = true
	$AnimationPlayer.play("ChangeToGame")
	$Story.visible = false
