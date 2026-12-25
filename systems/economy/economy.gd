extends Node

var levels := {}
var upgrades := []
var connection_upgrades := []
var owned := {}

func _ready() -> void:
	upgrades = Content.load_folder("res://Data/Upgrades")
	connection_upgrades = Content.load_folder("res://Data/ConnectionUpgrades")
	connection_upgrades.sort_custom(func(a,b): return a.cost < b.cost)
	apply_click_upgrades()
	EventBus.ticked.connect(_on_tick)
	add_to_group(&"saveable")

func save_data() -> Dictionary:
	return {"levels": levels}

func load_data(d: Dictionary) -> void:
	levels.clear()
	var saved: Dictionary = d.get("levels", {})
	for id in saved:
		levels[StringName(id)] = int(saved[id])

func reset_run() -> void:
	levels.clear()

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
	return Stats.get_value(&"passive_income", total) * multiplier()

func _on_tick(dt: float) -> void:
	var amount := passive_income() * dt
	if amount > 0:
		GameState.add(&"money", amount)
		GameState.add(&"lifetime_money", amount)
	var c := connection_rate() * dt
	if c > 0:
		GameState.add(&"connection", c)
		GameState.add(&"lifetime_connection", c)

func multiplier() -> float:
	return Stats.get_value(&"multiplier", 1.0)

func click_income() -> float:
	return Stats.get_value(&"click_income", 1.0) * multiplier()

func connection_rate() -> float:
	return Stats.get_value(&"connection_rate", 0.0)

func buy_connection_upgrade(u: ConnectionUpgradeData) -> bool:
	
