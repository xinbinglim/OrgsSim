extends Node

func format_number(x: float) -> String:
	if x >= 1_000_000:
		return "%.1fM" % (x / 1_000_000)
	if x >= 10_000:
		return "%.1fK" % (x / 1_000)
	return str(int(x))
