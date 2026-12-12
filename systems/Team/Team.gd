extends Node

signal pool_changed
signal team_changed

const SLOT_COUNT := 8
const OPEN_SLOTS := 3
const POOL_SIZE := 3
const REFRESH_SECONDS := 60.0

var members: Array = []
var candidates: Array = []
var seconds_left := REFRESH_SECONDS
var rarities: Array = []

func _ready() -> void:
	add_to_group(&"saveable")
	rarities = Content.load_folder("res://Data/rarities")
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
		candidates.append(CandidateGenerator.generate(rarities))
	seconds_left = REFRESH_SECONDS
	pool_changed.emit()

func save_data() -> Dictionary:
	return {"members": members, "candidates": candidates, "seconds_left": seconds_left}
	
func load_data(d: Dictionary) -> void:
	members = d.get("members", [])
	members.resize(SLOT_COUNT)
	candidates = d.get("candidates", [])
	seconds_left = d.get("seconds_left", REFRESH_SECONDS)
	if candidates.is_empty():
		refresh_pool()
	pool_changed.emit()
	team_changed.emit()

func reset_run() -> void:
	members.clear()
	members.resize(SLOT_COUNT)
	refresh_pool()
	team_changed.emit()
