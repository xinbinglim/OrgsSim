extends Node

signal ticked(dt: float)
signal day_changed(day: int, days_left: int)
signal currency_changed(id: StringName, value: float)
signal stat_changed(stat: StringName)
signal event_day_started()
signal run_reset()
