class_name CandidateGenerator

const NAMES := ["Aiman", "Wei Jie", "Priya", "Sarah", "Xin Bing", "Jason", "Josh",
	"Daniel", "Nurul", "Jia Hao", "Siti", "Arjun", "Emily", "Farid", "Xin Yi", "Ravi"]

const TRAITS := ["Runs on coffee", "Replies in under a minute", "Has a cousin in every company",
"Never skips a meeting", "Collects stickers", "Types very fast"]

static func generate(rarities: Array, roles: Array) -> Dictionary:
	var total := 0.0
	for r: RarityData in rarities:
		total += r.weight
	var roll := randf() * total
	var picked: RarityData = rarities[0]
	for r: RarityData in rarities:
		roll -= r.weight
		if roll <= 0.0:
			picked = r
			break
	var role: RoleData = roles.pick_random()
	return {
		"name": NAMES.pick_random(),
		"rarity": str(picked.id),
		"rarity_name": picked.display_name,
		"skill": randi_range(picked.skill_min, picked.skill_max),
		"connection": randi_range(picked.connection_min, picked.connection_max),
		"cost": roundi(randf_range(picked.cost_min, picked.cost_max) / 10.0) * 10,
		"join_chance": picked.join_chance,
		"role": str(role.id),
		"role_name": role.display_name,
		"trait": TRAITS.pick_random(),
	}
