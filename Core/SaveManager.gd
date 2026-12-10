extends Node

const SAVE_PATH := "user://save.json"
const VERSION := 1

func _ready() -> void:
	var timer := Timer.new()
	timer.wait_time = 30.0
	timer.autostart = true
	timer.timeout.connect(save_game)
	add_child(timer)

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> void:
	var data := {"version": VERSION}
	for node in get_tree().get_nodes_in_group(&"saveable"):
		var key := str(node.name)
		data[key] = node.save_data()
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func load_game() -> bool:
	if not has_save():
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		return false
	for node in get_tree().get_nodes_in_group(&"saveable"):
		var key := str(node.name)
		if data.has(key):
			node.load_data(data[key])
	return true

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
