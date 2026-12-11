extends PanelContainer

var data: Dictionary

func setup(candidate: Dictionary) -> void:
	data = candidate

func _ready() -> void:
	%NameLabel.text = data["name"]
	%InfoLabel.text = "%s | %s\nSkill %d | Connection %d\n%s" % [
		data["rarity_name"], data["role"], data["skill"], data["connection"], data['trait']]
	%AskButton.text = "Ask $%s" % Format.format_number(data["cost"])
