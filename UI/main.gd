extends Control

@onready var money_label: Label = %MoneyLabel
@onready var day_label: Label = %DayLabel


func _ready() -> void:
	EventBus.currency_changed.connect(_on_currency_changed)
	EventBus.day_changed.connect(_on_day_changed)
	%PauseButton.pressed.connect(func(): Clock.speed = 0)
	%X1Button.pressed.connect(func(): Clock.speed = 1)
	%X2Button.pressed.connect(func(): Clock.speed = 2)
	%X4Button.pressed.connect(func(): Clock.speed = 4)
	_on_day_changed(Clock.day, Clock.days_left())
	
func _on_currency_changed(id: StringName, value: float) -> void:
	if id == &"money":
		money_label.text = "$ " + Format.format_number(value)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_M:
		GameState.add(&"money", 100)
	
func _on_day_changed(day: int, left: int) -> void:
	day_label.text = "Day %d (%d left)" % [day, left]
