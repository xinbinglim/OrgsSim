extends Node

const SYSTEMS := [
	"res://systems/economy/economy.gd",
	"res://systems/Team/Team.gd",
	"res://systems/sponsors/sponsors.gd"
]

func _ready() -> void:
	for path in SYSTEMS:
		var n: Node = load(path).new()
		n.name = path.get_file().get_basename().to_pascal_case()
		add_child(n)

func new_run() -> void:
	for n in get_tree().get_nodes_in_group(&"saveable"):
		n.reset_run()
	EventBus.run_reset.emit()
