extends Control

func show_tier(tier: SponsorTier) -> void:
	%ToastLabel.text = "Tier %d unlocked!\n%s" % [tier.tier, tier.display_name]
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.3)
	tween.tween_interval(2.0)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)
