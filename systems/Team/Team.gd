extends Node

signal pool_changed
signal team_changed
signal ask_result(candidate: Dictionary, success: bool)

const SLOT_COUNT := 8
const OPEN_SLOTS := 3
const POOL_SIZE := 3
const REFRESH_SECONDS := 60.0
const PITY_AFTER :=3
const PITY_BONUS := 0.2
const FULL_SET_BONUS := 0.5
const CONNECTION_PER_POINT := 0.05

var failed_asks := 0
var members: Array = []
var candidates: Array = []
var seconds_left := REFRESH_SECONDS
var rarities: Array = []
var roles: Array = []

func _ready() -> void:
	add_to_group(&"saveable")
	rarities = Content.load_folder("res://Data/rarities")
	roles = Content.load_folder("res://Data/Roles/")
	members.resize(SLOT_COUNT)
	EventBus.ticked.connect(on_tick)
	refresh_pool()

func on_tick(dt: float) -> void:
	seconds_left -= dt
	if seconds_left <= 0.0:
		refresh_pool()

func refresh_pool() -> void:
	candidates.clear()
	for i in POOL_SIZE:
		candidates.append(CandidateGenerator.generate(rarities, roles))
	seconds_left = REFRESH_SECONDS
	pool_changed.emit()

func save_data() -> Dictionary:
	return {"members": members, "candidates": candidates, "seconds_left": seconds_left, "failed_asks": failed_asks}
	
func load_data(d: Dictionary) -> void:
	members = d.get("members", [])
	members.resize(SLOT_COUNT)
	candidates = d.get("candidates", [])
	seconds_left = d.get("seconds_left", REFRESH_SECONDS)
	failed_asks = int(d.get("failed_asks", 0))
	failed_asks = 0
	if candidates.is_empty():
		refresh_pool()
	pool_changed.emit()
	team_changed.emit()

func reset_run() -> void:
	members.clear()
	members.resize(SLOT_COUNT)
	refresh_pool()
	team_changed.emit()

func total_skill() -> float:
	var total := 0.0
	for m in members:
		if m != null:
			total += m["skill"]
	return total
	
func team_connection() -> float:
	var total := 0.0
	for m in members:
		if m != null:
			total += m ["connection"]
	return total

func join_chance(candidate: Dictionary) -> float:
	var pity := PITY_BONUS if failed_asks >= PITY_AFTER else 0.0
	return clampf(candidate["join_chance"] + team_connection() / 2000.0 + pity, 0.05, 0.95)

func first_free_slot() -> int:
	for i in OPEN_SLOTS:
		if members[i] == null:
			return i
	return -1

func ask(index: int) -> StringName:
	if index < 0 or index >= candidates.size():
		return &"invalid"
	var candidate: Dictionary = candidates[index]
	if first_free_slot() == -1:
		return &"full"
	if not GameState.spend(&"money", candidate["cost"]):
		return &"no_money"
	var success := randf() < join_chance(candidate)
	print("ask: ", candidate["name"], " chance ", join_chance(candidate), " success ", success)
	candidates.remove_at(index)
	if success:
		members[first_free_slot()] = candidate
		failed_asks = 0
		apply_modifiers()
		team_changed.emit()
	else:
		failed_asks += 1
	ask_result.emit(candidate, success)
	pool_changed.emit()
	return &"joined" if success else &"declined"

func apply_modifiers() -> void:
	Stats.remove_source(&"team")
	Stats.remove_source(&"roles")
	add_mod(&"multiplier", &"add", total_skill() / 100.0, &"team")
	add_mod(&"connection_rate", &"add", team_connection() * CONNECTION_PER_POINT, &"team")
	var present := {}
	for m in members:
		if m != null:
			present[m["role"]] = true
	for role: RoleData in roles:
		if present.has(str(role.id)):
			add_mod(role.stat, role.kind, role.value, &"roles")
	if not roles.is_empty() and present.size() >= roles.size():
		add_mod(&"multiplier", &"add", FULL_SET_BONUS, &"roles")
	
func add_mod(stat: StringName, kind: StringName, value: float, source: StringName) -> void:
	var mod := Stats.Modifier.new()
	mod.stat = stat
	mod.kind = kind
	mod.value = value
	mod.source = source
	Stats.add_modifier(mod)

func member_count() -> int:
	var count := 0
	for m in members:
		if m != null:
			count += 1
	return count
