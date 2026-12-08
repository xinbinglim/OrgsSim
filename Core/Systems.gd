extends Node

const SYSTEMS := ["res://systems/economy/economy.gd"]

func _ready() -> void:
	for path in SYSTEMS:
		var n: Node = load(path).new()
		n.name = path.get_file().get_basename().to_pascal_case()
		add_child(n)
