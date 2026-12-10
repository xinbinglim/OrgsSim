extends Control

@onready var clicker: Button = %Clicker
var tween: Tween
const UpgradeButton := preload("res://UI/Components/UpgradeButton.tscn")

func _ready() -> void:
	var m := Stats.Modifier.new()
	m.stat = &"click_income"
	m.kind = &"mult"
	m.value = 5.0
	Stats.add_modifier(m)
	clicker.pressed.connect(_on_clicked)
	var economy := Systems.get_node("Economy")
	for upgrade in economy.upgrades:
		var button := UpgradeButton.instantiate()
		button.setup(upgrade)
		%UpgradeList.add_child(button)
		

func _on_clicked() -> void:
	var amount: float = Systems.get_node("Economy").click()
	show_floating_text(amount)
	if tween:
		tween.kill()
	clicker.pivot_offset = clicker.size / 2.0
	clicker.scale = Vector2(1.2, 1.2)
	tween = create_tween()
	tween.tween_property(clicker, "scale", Vector2.ONE, 0.12)

func show_floating_text(amount: float) -> void:
	var floating_label := Label.new()
	floating_label.text = "+$ " + Format.format_number(amount)
	add_child(floating_label)
	floating_label.global_position = get_global_mouse_position()
	var tween := floating_label.create_tween()
	tween.tween_property(floating_label, "position:y", floating_label.position.y - 60, 0.6)
	tween.parallel().tween_property(floating_label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(floating_label.queue_free)
