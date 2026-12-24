extends Node

signal tier_unlocked(tier: SponsorTier)

var tiers: Array = []
var current := 0

func _ready() -> void:
	add_to_group(&"saveable")
	tiers = Content.load_folder("res://Data/Tiers")
	tiers.sort_custom(func(a, b): return a.tier < b.tier)
	EventBus.currency_changed.connect(on_currency_changed)
	Systems.get_node("Team").team_changed.connect(check)
	apply_tier()
	
func current_tier() -> SponsorTier:
	return tiers[current]
	
func on_currency_changed(id: StringName, value: float) -> void:
	if id == &"lifetime_connection":
		check()

func check() -> void:
	var members: int = Systems.get_node("Team").member_count()
	var lifetime:= GameState.get_amount(&"lifetime_connection")
	var best := current
	for i in range(current + 1, tiers.size()):
		var t: SponsorTier = tiers[i]
		if lifetime >= t.req_lifetime_connection and members >= t.req_members:
			best = i
	if best != current:
		current = best
		apply_tier()
		tier_unlocked.emit(tiers[current])

func apply_tier() -> void:
	Stats.remove_source(&"tier")
	var mod := Stats.Modifier.new()
	mod.stat = &"click_income"
	mod.kind = &"add"
	mod.value = tiers[current].click_base
	mod.source = &"tier"
	Stats.add_modifier(mod)

func save_data() -> Dictionary:
	return {"current": current}

func load_data(d: Dictionary) -> void:
	current = clampi(int(d.get("current", 0)), 0, tiers.size() - 1)
	apply_tier()

func reset_run() -> void:
	current = 0
	apply_tier()
