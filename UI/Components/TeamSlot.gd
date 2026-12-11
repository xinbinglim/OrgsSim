extends PanelContainer

func setup(member: Variant, index: int) -> void:
	await ready
	if member == null:
		%SlotLabel.text = "+ Recruit" if index < Systems.get_node("Team").OPEN_SLOTS else "Locked"
	else:
		%SlotLabel.text = "%s\nSkill %d" % [member["name"], member["skill"]]
