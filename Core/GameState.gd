extends Node

var player_name := ""

var currencies := {
	&"money": 0.0, &"connection": 0.0,
	&"lifetime_money": 0.0, &"lifetime_connection": 0.0,
}

func _ready() -> void:
	add_to_group(&"saveable")

func get_amount(id: StringName) -> float:
	return currencies.get(id, 0.0)

func add(id: StringName, amount: float) -> void:
	currencies[id] = get_amount(id) + amount
	EventBus.currency_changed.emit(id, currencies[id])

func spend(id: StringName, amount: float) -> bool:
	if get_amount(id) < amount:
		return false
	add(id, -amount)
	return true

func save_data() -> Dictionary:
	return {"currencies": currencies, "player_name": player_name}

func load_data(d: Dictionary) -> void:
	currencies.merge(d.get("currencies", {}), true)
	player_name = d.get("player_name", "")
	for id in currencies:
		EventBus.currency_changed.emit(id, currencies[id])

func reset_run() -> void:
	for id in currencies:
		currencies[id] = 0.0
		EventBus.currency_changed.emit(id, 0.0)
