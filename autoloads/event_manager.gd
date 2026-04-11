extends Node

signal price_crash(new_price: float)
signal pipe_burst(location: Vector2)
signal rich_vein_found(position: Vector2)

var event_timer: Timer
var difficulty_factor: float = 1.0

func _ready():
	event_timer = Timer.new()
	event_timer.wait_time = 15.0  # Start with 15s
	event_timer.autostart = true
	event_timer.timeout.connect(_on_event_roll)
	add_child(event_timer)

func update_difficulty(factor: float):
	difficulty_factor = clampf(factor, 1.0, 5.0)
	# Faster timer as difficulty increases (down to 3 seconds)
	var new_wait_time = max(3.0, 15.0 / difficulty_factor)
	event_timer.wait_time = new_wait_time
	print("EVENT_MANAGER: Difficulty updated. New interval: ", new_wait_time)

func _on_event_roll():
	var roll = randf()
	
	# Higher difficulty increases the chance of an event per roll
	var event_chance = 0.2 * difficulty_factor
	if roll < clampf(event_chance, 0.1, 0.8): 
		_trigger_random_event()

func _trigger_random_event():
	var event_type = ["price_crash", "pipe_burst", "rich_vein"].pick_random()
	
	match event_type:
		"price_crash":
			var crash_price = randf_range(5.0, 8.0)
			print("EVENT: Price Crash! New price: ", crash_price)
			price_crash.emit(crash_price)
			
		"pipe_burst":
			# Simulates a burst at a random location (bottom part of screen)
			var burst_pos = Vector2(randf_range(100, 1000), 400)
			print("EVENT: Pipe Burst at ", burst_pos)
			pipe_burst.emit(burst_pos)
			
		"rich_vein":
			var vein_pos = Vector2(randf_range(100, 1000), randf_range(400, 600))
			print("EVENT: Rich Vein Found at ", vein_pos)
			rich_vein_found.emit(vein_pos)
