extends Control

@onready var money_label: Label = %MoneyLabel
@onready var day_label: Label = %DayLabel
@onready var income_label: Label = %IncomeLabel

func _ready() -> void:
	EventBus.currency_changed.connect(_on_currency_changed)
	EventBus.day_changed.connect(_on_day_changed)
	%PauseButton.pressed.connect(func(): Clock.speed = 0)
	%X1Button.pressed.connect(func(): Clock.speed = 1)
	%X2Button.pressed.connect(func(): Clock.speed = 2)
	%X4Button.pressed.connect(func(): Clock.speed = 4)
	_on_day_changed(Clock.day, Clock.days_left())
	EventBus.currency_changed.connect(func(_id, _v): refresh_income())
	refresh_income()
	EventBus.event_day_started.connect(func(): day_label.text = "EVENT DAY!")
	
func _on_currency_changed(id: StringName, value: float) -> void:
	if id == &"money":
		money_label.text = "$ " + Format.format_number(value)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_M:
		GameState.add(&"money", 100)
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_N:
		Clock.day = Clock.TOTAL_DAYS
		EventBus.day_changed.emit(Clock.day, Clock.days_left())
	
func _on_day_changed(day: int, left: int) -> void:
	day_label.text = "Day %d (%d left)" % [day, left]

func refresh_income() -> void:
	var economy := Systems.get_node("Economy")
	income_label.text = "+%s/s" % Format.format_rate(economy.passive_income())
