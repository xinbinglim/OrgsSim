extends PanelContainer

var _member: Variant = null
var _index := 0

func setup(member: Variant, index: int) -> void:
	_member = member
	_index = index

func _ready() -> void:
	if _member == null:
		var open_slots: int = Systems.get_node("Team").OPEN_SLOTS
		%SlotLabel.text = "+ Recruit" if _index < open_slots else "Locked"
	else:
		%SlotLabel.text = "%s\nSkill %d" % [_member["name"], _member["skill"]]
