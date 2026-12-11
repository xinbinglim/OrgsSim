extends Button

var data: UpgradeData
@onready var economy := Systems.get_node("Economy")

func _ready() -> void:
	pressed.connect(func():
		print("button pressed")
		economy.buy(data)
		refresh())
	EventBus.currency_changed.connect(func(_id, _value): refresh())
	EventBus.run_reset.connect(refresh)
	refresh()
	
func setup(upgrade: UpgradeData) -> void:
	data = upgrade

func refresh() -> void:
	var price: float = economy.cost(data)
	text = "%s Lv%d\n$%s | +%s/s" % [data.display_name,
		economy.levels.get(data.id, 0), Format.format_number(price), data.base_income]
	disabled = GameState.get_amount(&"money") < price
