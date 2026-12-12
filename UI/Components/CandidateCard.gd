extends PanelContainer

var data: Dictionary
var index := 0
@onready var team := Systems.get_node("Team")

func setup(candidate: Dictionary, pool_index: int) -> void:
	data = candidate
	index = pool_index

func _ready() -> void:
	%NameLabel.text = data["name"]
	%InfoLabel.text = "%s | %s\nSkill %d | Connection %d\nChance %d%%\n%s" % [
		data["rarity_name"], data["role"], data["skill"], data["connection"],
		roundi(team.join_chance(data) * 100.0), data["trait"]]
	%AskButton.text = "Ask $%s" % Format.format_number(data["cost"])
	%AskButton.pressed.connect(func(): team.ask(index))
	EventBus.currency_changed.connect(func(_id, _v): _refresh_button())
	_refresh_button()

func _refresh_button() -> void:
	%AskButton.disabled = GameState.get_amount(&"money") < data["cost"]
