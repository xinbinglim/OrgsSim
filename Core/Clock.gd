extends Node

const TICK:= 0.1
const SECONDS_PER_DAY:= 30.0
const TOTAL_DAYS := 120

var speed := 1
var day := 1
var _accumulator := 0.0
var _day_time := 0.0
var finished := false

func _ready() -> void:
	add_to_group(&"saveable")

func save_data()-> Dictionary:
	return {"day": day, "day_time": _day_time}

func load_data(d:Dictionary) -> void:
	day = d.get("day", 1)
	_day_time = d.get("day_time", 0.0)
	EventBus.day_changed.emit(day, days_left())

func reset_run() -> void:
	day = 1
	_day_time = 0.0
	_accumulator = 0.0
	finished = false
	speed = 1

func _process(delta: float) -> void:
	_accumulator += delta * speed
	while _accumulator >= TICK and not finished:
		_accumulator -= TICK
		_tick()

func days_left() -> int:
	return TOTAL_DAYS - day + 1

func _tick() -> void:
	EventBus.ticked.emit(TICK)
	_day_time += TICK
	if _day_time >= SECONDS_PER_DAY - 0.001:
		_day_time = 0.0
		day += 1
		if day > TOTAL_DAYS:
			day = TOTAL_DAYS
			finished = true
			speed = 0
			EventBus.event_day_started.emit()
			return
		EventBus.day_changed.emit(day, days_left())
