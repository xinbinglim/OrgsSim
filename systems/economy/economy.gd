extends Node

var levels := {}
var upgrades := []

func _ready() -> void:
	upgrades = Content.load_folder("res://Data/Upgrades")
	EventBus.ticked.connect(_on_tick)

func click_income() -> float:
	return Stats.get_value(&"click_income", 1.0)

func click() -> float:
	var amount := click_income()
	GameState.add(&"money", amount)
	GameState.add(&"lifetime_money", amount)
	return amount

func cost(u: UpgradeData) -> float:
	return ceilf(u.base_cost * pow(u.cost_growth, levels.get(u.id, 0)))

func buy(u: UpgradeData) -> void:
	if GameState.spend(&"money", cost(u)):
		levels[u.id] = levels.get(u.id, 0) + 1

func passive_income() -> float:
	var total := 0.0
	for u in upgrades:
		total += u.base_income * levels.get(u.id, 0)
	return Stats.get_value(&"passive_income", total)

func _on_tick(dt: float) -> void:
	var amount := passive_income() * dt
	if amount > 0:
		GameState.add(&"money", amount)
		GameState.add(&"lifetime_money", amount)
	
