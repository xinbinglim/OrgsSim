extends Control

var Money = 0
var tween: Tween

func _ready() -> void:
	$Clicker.pivot_offset = $Clicker.size / 2.0
	$Clicker.resized.connect(func(): $Clicker.pivot_offset = size / 2.0)
	$SIGN.pivot_offset = $SIGN.size / 2.0
	$SIGN.resized.connect(func(): $SIGN.pivot_offset = size / 2.0)

func _on_clicker_pressed() -> void:
	get_parent().get_node("AnimationPlayer").play("Clicked")
	Money = Money + 1
	$Top/Money.text = "$ " + str(Money)
	animate_scale(Vector2(1.0,1.0), $SIGN)
	await tween.finished
	await get_tree().create_timer(1.0).timeout
	animate_scale(Vector2(0.0,0.0), $SIGN)


func _on_clicker_mouse_entered() -> void:
	animate_scale(Vector2(1.1,1.1), $Clicker)


func _on_clicker_mouse_exited() -> void:
	animate_scale(Vector2(1.0,1.0), $Clicker)

func animate_scale(target_scale: Vector2, target: Node) -> void:
	if tween and tween.is_valid():
		tween.kill()
	
	tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "scale", target_scale, 0.12)
	
