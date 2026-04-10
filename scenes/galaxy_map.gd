extends Control

@onready var background = $Background
@onready var stars = $stars
@onready var title_label = $VBoxContainer/title
@onready var lbl_credits = $VBoxContainer/LblCredits
@onready var btn_p1 = $VBoxContainer/HBoxContainer/BtnPlanet1
@onready var btn_p2 = $VBoxContainer/HBoxContainer/BtnPlanet2
@onready var btn_p3 = $VBoxContainer/HBoxContainer/BtnPlanet3
@onready var btn_back = $VBoxContainer/BtnBack
@onready var vbox = $VBoxContainer
@onready var hbox = $VBoxContainer/HBoxContainer

var planet_data = [
	{"name": "Kryon Prime", "color": Color("#ff6b35"), "difficulty": "Easy"},
	{"name": "Nefaria", "color": Color("#c44dff"), "difficulty": "Medium"},
	{"name": "Zyphos IX", "color": Color("#00e5ff"), "difficulty": "Hard"}
]

func _ready():
	background.color = Color("#0a0e14")

	for i in 150:
		var star = ColorRect.new()
		var star_size = randf_range(1, 3)
		star.size = Vector2(star_size, star_size)
		star.position = Vector2(
			randf_range(0, get_viewport().get_visible_rect().size.x),
			randf_range(0, get_viewport().get_visible_rect().size.y)
		)
		star.color = Color(1, 1, 1, randf_range(0.2, 1.0))
		stars.add_child(star)

	title_label.text = "STARMAP - SECTOR 7G"
	title_label.add_theme_color_override("font_color", Color("#00d2ff"))
	title_label.add_theme_font_size_override("font_size", 32)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	lbl_credits.text = "Credits: $0"
	lbl_credits.add_theme_color_override("font_color", Color("#4cd137"))
	lbl_credits.add_theme_font_size_override("font_size", 20)
	lbl_credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	vbox.add_theme_constant_override("separation", 20)
	hbox.add_theme_constant_override("separation", 30)

	var buttons = [btn_p1, btn_p2, btn_p3]
	for i in buttons.size():
		style_planet_button(buttons[i], planet_data[i])

	btn_back.text = "BACK"
	var style_bk = StyleBoxFlat.new()
	style_bk.bg_color = Color("#1c2636")
	style_bk.border_color = Color("#3d4b5f")
	style_bk.border_width_bottom = 1
	style_bk.border_width_top = 1
	style_bk.border_width_left = 1
	style_bk.border_width_right = 1
	style_bk.corner_radius_top_left = 8
	style_bk.corner_radius_top_right = 8
	style_bk.corner_radius_bottom_left = 8
	style_bk.corner_radius_bottom_right = 8
	style_bk.content_margin_top = 12
	style_bk.content_margin_bottom = 12
	btn_back.add_theme_stylebox_override("normal", style_bk)
	btn_back.add_theme_color_override("font_color", Color("#8899aa"))

func style_planet_button(btn: Button, data: Dictionary):
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#161d27")
	style.border_color = data.color
	style.border_width_bottom = 2
	style.border_width_top = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	style.content_margin_top = 30
	style.content_margin_bottom = 30
	style.content_margin_left = 25
	style.content_margin_right = 25
	btn.add_theme_stylebox_override("normal", style)

	var hover = style.duplicate()
	hover.bg_color = Color(data.color, 0.15)
	btn.add_theme_stylebox_override("hover", hover)

	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_font_size_override("font_size", 16)
	btn.text = data.name + "\n" + data.difficulty

func _on_btn_planet_1_pressed():
	get_tree().change_scene_to_file("res://scenes/game_level.tscn")

func _on_btn_planet_2_pressed():
	get_tree().change_scene_to_file("res://scenes/game_level.tscn")

func _on_btn_planet_3_pressed():
	get_tree().change_scene_to_file("res://scenes/game_level.tscn")

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
