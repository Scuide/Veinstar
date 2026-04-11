extends Node

var current_price: float = 100.0
var volatility: float = 0.05 # Standard-Schwankung (5%)

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	# Simuliere leichte Preisänderungen über Zeit
	_update_market_price(delta)

func _update_market_price(delta: float) -> void:
	var change_percent = (randf() - 0.5) * volatility * delta * 10.0
	current_price += current_price * change_percent
	if current_price < 1.0:
		current_price = 1.0
