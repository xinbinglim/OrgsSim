extends Node

func click_income() -> float:
	return Stats.get_value(&"click_income", 1.0)

func click() -> float:
	var amount := click_income()
	GameState.add(&"money", amount)
	GameState.add(&"lifetime_money", amount)
	return amount
