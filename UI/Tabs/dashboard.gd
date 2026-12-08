extends Control

@onready var clicker: Button = %Clicker
var tween: Tween

func _ready() -> void:
	clicker.pressed.connect(_on_clicked)

func _on_clicked() -> void:
	GameState.add(&"money", 1)
	if tween:
		tween.kill()
	clicker.pivot_offset = clicker.size / 2.0
	clicker.scale = Vector2(1.2, 1.2)
	tween = create_tween()
	tween.tween_property(clicker, "scale", Vector2.ONE, 0.12)
