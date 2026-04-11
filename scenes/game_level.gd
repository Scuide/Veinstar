extends Node2D

var credits: float = 500.0
var tank_current: float = 0.0
var tank_max: float = 1000.0
var market_price: float = 12.0
var current_tool: String = "none"
var ground_y: float = 300.0
var pockets: Array = []
var rigs: Array = []
var is_dragging: bool = false
var drag_start_pos: Vector2 = Vector2.ZERO
var drag_line: Line2D = null

@onready var lbl_credits = $HUD/HBoxContainer/Lbl_Credits
@onready var lbl_price = $HUD/HBoxContainer/Lbl_Price
@onready var entities = $Entities
@onready var event_manager = preload("res://autoloads/event_manager.gd") # Not a real preload, but for logic reference

func _ready():
	update_hud()
	generate_pockets(5)
	# Connect to EventManager signals (assuming it's an Autoload/Singleton in Godot)
	EventManager.price_crash.connect(_on_event_price_crash)
	EventManager.pipe_burst.connect(_on_event_pipe_burst)
	
	var timer = Timer.new()
	timer.wait_time = 4.0
	timer.timeout.connect(_on_price_timer)
	timer.autostart = true
	add_child(timer)

	# Difficulty Scaling Loop: Check every 30s to update difficulty based on credits
	var diff_timer = Timer.new()
	diff_timer.wait_time = 30.0
	diff_timer.autostart = true
	diff_timer.timeout.connect(_update_difficulty_logic)
	add_child(diff_timer)

func _on_event_price_crash(new_price: float):
	market_price = new_price
	update_hud()
	# Visual feedback for price crash could be added here (e.g., screen shake or red flash)

func _on_event_pipe_burst(_pos: Vector2):
	print("Game Level: Pipe burst event received!")
	# Visual feedback for the burst
	var burst_indicator = ColorRect.new()
	burst_indicator.size = Vector2(100, 100)
	burst_indicator.position = _pos - Vector2(50, 50)
	burst_indicator.color = Color(1, 0, 0, 0.4) # Transparent Red
	entities.add_child(burst_indicator)
	
	# Animate the burst effect (fade out)
	var tween = create_tween()
	tween.tween_property(burst_indicator, "modulate:a", 0.0, 1.5)
	tween.finished.connect(func(): burst_indicator.queue_free())

	# Logic to temporarily disable extraction or increase costs
	# For now, we just simulate the visual/log impact.


func update_hud():
	lbl_credits.text = "Credits: $%d" % credits
	lbl_price.text = "Price: $%.2f" % market_price
	if lbl_tank != null:
		lbl_tank.text = "Tank: %d / %d" % [tank_current, tank_max]


func _on_price_timer():
	market_price = clampf(market_price + randf_range(-1.5, 1.5), 6.0, 25.0)
	update_hud()

func generate_pockets(count: int = 5):
	for i in count:
		var pocket_data = {
			"x": randf_range(100, 1050),
			"y": randf_range(ground_y + 60, 600),
			"radius": randf_range(20, 45),
			"amount": randf_range(200, 800),
			"max_amount": 0.0,
			"discovered": false
		}
		pocket_data.max_amount = pocket_data.amount
		pockets.append(pocket_data)

		var visual = ColorRect.new()
		visual.size = Vector2(pocket_data.radius * 2, pocket_data.radius * 2)
		visual.position = Vector2(pocket_data.x - pocket_data.radius, pocket_data.y - pocket_data.radius)
		visual.color = Color(0, 0.82, 1, 0.6)
		visual.visible = false
		visual.name = "Pocket%d" % i
		entities.add_child(visual)
		pocket_data["visual"] = visual

func _on_btn_douser_pressed():
	current_tool = "douser"

func _on_btn_rig_pressed():
	current_tool = "rig"

func _on_btn_pipe_pressed():
	current_tool = "pipe"

func _on_btn_sell_pressed():
	if credits >= 250 and tank_current > 0:
		credits -= 250
		await get_tree().create_timer(2.0).timeout
		credits += tank_current * market_price
		tank_current = 0
		update_hud()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position

		if event.pressed:
			if current_tool == "douser" and pos.y < ground_y and credits >= 50:
				credits -= 50
				place_douser(pos)
				update_hud()

			elif current_tool == "rig" and pos.y <= ground_y and credits >= 150:
				credits -= 150
				place_rig(Vector2(pos.x, ground_y))
				update_hud()

			elif current_tool == "pipe":
				for rig in rigs:
					if pos.distance_to(rig.pos) < 30:
						is_dragging = true
						drag_start_pos = rig.pos
						drag_line = Line2D.new()
						drag_line.width = 4
						drag_line.default_color = Color.WHITE
						drag_line.add_point(drag_start_pos)
						drag_line.add_point(pos)
						entities.add_child(drag_line)
						break

		else:
			if is_dragging and drag_line:
				var end_pos = pos
				var length = drag_start_pos.distance_to(end_pos)
				var cost = int(length * 0.1)

				if end_pos.y > ground_y and credits >= cost and length > 15:
					credits -= cost
					drag_line.default_color = Color(0.4, 0.4, 0.4)
					check_pipe_hits(drag_start_pos, end_pos)
					update_hud()
				else:
					drag_line.queue_free()

				is_dragging = false
				drag_line = null

	if event is InputEventMouseMotion and is_dragging and drag_line:
		drag_line.set_point_position(1, event.position)

func place_douser(pos: Vector2):
	var marker = ColorRect.new()
	marker.size = Vector2(16, 16)
	marker.position = pos - Vector2(8, 16)
	marker.color = Color.RED
	entities.add_child(marker)

	await get_tree().create_timer(2.0).timeout

	var found = false
	for pocket in pockets:
		var dist = pos.distance_to(Vector2(pocket.x, pocket.y))
		if dist < pocket.radius + 80 and not pocket.discovered:
			pocket.discovered = true
			pocket.visual.visible = true
			found = true

	marker.color = Color.GREEN if found else Color.GRAY

func place_rig(pos: Vector2):
	var rig = ColorRect.new()
	rig.size = Vector2(20, 30)
	rig.position = pos - Vector2(10, 30)
	rig.color = Color.ORANGE
	entities.add_child(rig)
	rigs.append({"node": rig, "pos": pos})

func check_pipe_hits(start: Vector2, end: Vector2):
	for pocket in pockets:
		if not pocket.discovered:
			continue
		var pocket_pos = Vector2(pocket.x, pocket.y)
		if end.distance_to(pocket_pos) < pocket.radius + 20:
			start_extraction(pocket)

func start_extraction(pocket: Dictionary):
	var timer = Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	add_child(timer)
	timer.timeout.connect(func():
		if pocket.amount > 0 and tank_current < tank_max:
			var extract = minf(10.0, pocket.amount)
			extract = minf(extract, tank_max - tank_current)
			pocket.amount -= extract
			tank_current += extract
			update_hud()

			var scale_val = pocket.amount / pocket.max_amount
			pocket.visual.scale = Vector2(scale_val, scale_val)

			if pocket.amount <= 0:
				timer.queue_free()
				pocket.visual.color = Color(0.3, 0.3, 0.3, 0.4)
		else:
			timer.queue_free()
	);
