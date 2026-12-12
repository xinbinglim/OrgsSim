extends Node

class Modifier:
	var stat: StringName
	var kind: StringName
	var value: float
	var source: StringName

var mods := {}

func add_modifier(m: Modifier) -> void:
	if not mods.has(m.stat):
		mods[m.stat] = []
	mods[m.stat].append(m)
	EventBus.stat_changed.emit(m.stat)

func remove_source(source: StringName) -> void:
	for stat in mods:
		mods[stat] = mods[stat].filter(func(m): return m.source != source)
		EventBus.stat_changed.emit(stat)

func get_value(stat: StringName, base: float = 0.0) -> float:
	var bonus := 0.0
	var mult := 1.0
	for m in mods.get(stat, []):
		if m.kind == &"add":
			bonus += m.value
		else:
			mult *= m.value
	return (base + bonus) * mult
