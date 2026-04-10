extends Control

@onready var background = $Background
@onready var stars = $stars
@onready var title_label = $VBoxContainer/title
@onready var subtitle_label = $VBoxContainer/subtitle
@onready var btn_new = $VBoxContainer/Button_New
@onready var btn_load = $VBoxContainer/Button_LoadGame
@onready var vbox = $VBoxContainer

func _ready():
	for i in 120:
		var star = ColorRect.new()
		var star_size = randf_range(1, 3)
		star.size = Vector2(star_size, star_size)
		star.position = Vector2(
			randf_range(0, get_viewport().get_visible_rect().size.x),
			randf_range(0, get_viewport().get_visible_rect().size.y)
		)
		star.color = Color(1, 1, 1, randf_range(0.3, 1.0))
		stars.add_child(star)

	background.color = Color("#0a0e14")

	title_label.text = "VEINSTAR"
	title_label.add_theme_color_override("font_color", Color("#00d2ff"))
	title_label.add_theme_font_size_override("font_size", 48)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	subtitle_label.text = "Galactic Resource Management"
	subtitle_label.add_theme_color_override("font_color", Color("#8899aa"))
	subtitle_label.add_theme_font_size_override("font_size", 16)
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	vbox.add_theme_constant_override("separation", 15)

	btn_new.text = "NEW EXPEDITION"
	btn_load.text = "LOAD GAME"
	style_button(btn_new, Color("#3a47d5"), Color("#00d2ff"))
	style_button(btn_load, Color("#2a2a3a"), Color("#6a7a8a"))

func style_button(btn: Button, color_left: Color, color_right: Color):
	var style = StyleBoxFlat.new()
	style.bg_color = color_left
	style.border_width_bottom = 2
	style.border_width_top = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_color = color_right
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	style.content_margin_left = 20
	style.content_margin_right = 20
	btn.add_theme_stylebox_override("normal", style)

	var hover = style.duplicate()
	hover.bg_color = color_left.lightened(0.15)
	btn.add_theme_stylebox_override("hover", hover)

	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_font_size_override("font_size", 18)

func _on_button_new_pressed():
	get_tree().change_scene_to_file("res://scenes/galaxy_map.tscn")

func _on_button_load_game_pressed():
	get_tree().change_scene_to_file("res://scenes/galaxy_map.tscn")
