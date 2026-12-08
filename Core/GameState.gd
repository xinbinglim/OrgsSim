extends Node

var player_name := ""

var currencies: = {
	&'money': 0.0, &'connection': 0.0,
	&'lifetime_money': 0.0, &'lifetime_connection': 0.0
	}

func get_amount(id: StringName) -> float:
	return currencies.get(id, 0.0)

func add(id: StringName, amount: float) -> void:
	currencies[id] = get_amount(id) + amount
	EventBus.currency_changed.emit(id, currencies[id])

func spend(id, amount) -> bool:
	if currencies[id] >= amount:
		currencies[id] -= amount
		return true
	else:
		return false
