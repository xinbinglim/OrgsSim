extends Control

const CandidateCard := preload("res://UI/Components/CandidateCard.tscn")
const TeamSlot := preload("res://UI/Components/TeamSlot.tscn")

@onready var team := Systems.get_node("Team")

func _ready() -> void:
	team.pool_changed.connect(rebuild_candidates)
	team.team_changed.connect(rebuild_slots)
	EventBus.ticked.connect(func(dt):
		%TimerLabel.text = "New candidates in %ds" % ceili(team.seconds_left))
	team.ask_result.connect(func(candidate, success):
		%ResultLabel.text = "%s joined the team!" % candidate["name"] if success \
		else "%s said no. The money is gone." % candidate["name"])
	rebuild_slots()
	rebuild_candidates()

func rebuild_slots() -> void:
	for child in %SlotGrid.get_children():
		child.queue_free()
	for i in team.SLOT_COUNT:
		var slot := TeamSlot.instantiate()
		slot.setup(team.members[i], i)
		%SlotGrid.add_child(slot)
	print("members: ", team.members.size(), " slots: ", %SlotGrid.get_child_count())


func rebuild_candidates() -> void:
	for child in %CandidateRow.get_children():
		child.queue_free()
	for i in team.candidates.size():
		var card := CandidateCard.instantiate()
		card.setup(team.candidates[i], i)
		%CandidateRow.add_child(card)
