extends Control

func _ready() -> void:
	var money := GameState.get_amount(&"lifetime_money")
	%Stats.text = "Money raised: $%s" % Format.format_number(money)
