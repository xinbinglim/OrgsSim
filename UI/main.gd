extends Control

@onready var money_label: Label = %MoneyLabel
@onready var day_label: Label = %DayLabel
@onready var income_label: Label = %IncomeLabel
@onready var multiplier_label: Label = %MultiplierLabel
@onready var connection_label: Label = $%ConnectionLabel
@onready var sponsors := Systems.get_node("Sponsors")

const TierToast := preload("res://UI/Overlays/TierToast.tscn")
const ResultsScene := preload("res://UI/Overlays/Results.tscn")

func _ready() -> void:
	SaveManager.load_game()
	EventBus.currency_changed.connect(on_currency_changed)
	EventBus.day_changed.connect(_on_day_changed)
	%PauseButton.pressed.connect(func(): Clock.speed = 0)
	%X1Button.pressed.connect(func(): Clock.speed = 1)
	%X2Button.pressed.connect(func(): Clock.speed = 2)
	%X4Button.pressed.connect(func(): Clock.speed = 4)
	_on_day_changed(Clock.day, Clock.days_left())
	EventBus.currency_changed.connect(func(_id, _v): refresh_income())
	refresh_income()
	build_tabs()
	EventBus.event_day_started.connect(_on_event_day_started)
	EventBus.run_reset.connect(func():
		for child in $OverlayLayer.get_children():
			child.queue_free()
		refresh_income()
		refresh_multiplier()
		refresh_background()
		_on_day_changed(Clock.day, Clock.days_left()))
	EventBus.stat_changed.connect(func(_stat): refresh_multiplier())
	sponsors.tier_unlocked.connect(on_tier_unlocked)
	on_currency_changed(&"connection", GameState.get_amount(&"connection"))
	refresh_background()
	refresh_multiplier()

func on_currency_changed(id: StringName, value: float) -> void:
	if id == &"money":
		money_label.text = "$ " + Format.format_number(value)
	elif id == &"connection":
		connection_label.text = "Conn %s (+%s/s)" % [Format.format_number(value), Format.format_rate(Systems.get_node("Economy").connection_rate())]

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_M:
		GameState.add(&"money", 100)
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_N:
		Clock.day = Clock.TOTAL_DAYS
		EventBus.day_changed.emit(Clock.day, Clock.days_left())
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_S:
		SaveManager.save_game()
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_R:
		Systems.new_run()
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_C:
		Systems.get_node("Team").refresh_pool()
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_K:
		GameState.add(&"money", 1000)
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_J:
		GameState.add(&"connection", 100)
		GameState.add(&"lifetime_connection", 100)

func _on_day_changed(day: int, left: int) -> void:
	day_label.text = "Day %d (%d left)" % [day, left]

func refresh_income() -> void:
	var economy := Systems.get_node("Economy")
	income_label.text = "+%s/s" % Format.format_rate(economy.passive_income())

func _on_event_day_started() -> void:
	day_label.text = "Event Day!"
	$OverlayLayer.add_child(ResultsScene.instantiate())

func build_tabs() -> void:
	var tabs: Array = Content.load_folder("res://Data/Tabs")
	tabs.sort_custom(func(a, b): return a.order < b.order)
	for data: TabData in tabs:
		var tab:= data.scene.instantiate()
		tab.name = data.title
		%Tabs.add_child(tab)

func refresh_multiplier() -> void:
	print("HUD refresh: ", Systems.get_node("Economy").multiplier(), " label: ", multiplier_label.text)
	multiplier_label.text = "x%.1f" % Systems.get_node("Economy").multiplier()

func refresh_background() -> void:
	$Background.color = sponsors.current_tier().color

func on_tier_unlocked(tier: SponsorTier) -> void:
	refresh_background()
	var toast := TierToast.instantiate()
	$OverlayLayer.add_child(toast)
	toast.show_tier(tier)
