extends Control

const STAGES: Array[Dictionary] = [
	{
		"number":  1,
		"name":    "HOLLOW EARTH",
		"sub":     "Stage 1",
		"color":   Color(0.55, 0.15, 0.05),   # deep red-orange rock
		"accent":  Color(0.0,  0.85, 0.90),   # cyan crystal
		"scene":   "res://game_singleplayer.tscn",
	},
	{
		"number":  2,
		"name":    "DESTROYED TOKYO",
		"sub":     "Stage 2",
		"color":   Color(0.10, 0.10, 0.12),   # dark concrete
		"accent":  Color(1.0,  0.00, 0.47),   # neon pink
		"scene":   "res://scenes/Stage2.tscn",
	},
	{
		"number":  3,
		"name":    "ARCTIC WASTELAND",
		"sub":     "Stage 3",
		"color":   Color(0.22, 0.42, 0.72),   # ice blue
		"accent":  Color(0.78, 0.94, 1.00),   # crystal white
		"scene":   "res://scenes/Stage3.tscn",
	},
]

var _cards: Array = []


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	# Dark background
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.04, 0.07)
	add_child(bg)

	# Title
	var title := Label.new()
	title.text = "SELECT STAGE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.9, 0.9, 1.0))
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top  = 40.0
	title.offset_bottom = 100.0
	add_child(title)

	# Cards in a VBoxContainer (portrait — stack vertically)
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 28)
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left   = -480.0
	vbox.offset_right  =  480.0
	vbox.offset_top    = -550.0
	vbox.offset_bottom =  600.0
	add_child(vbox)

	for i in STAGES.size():
		var card := _make_card(STAGES[i])
		vbox.add_child(card)
		_cards.append(card)

	# Back button
	var back := Button.new()
	back.text = "BACK"
	back.add_theme_font_size_override("font_size", 28)
	back.custom_minimum_size = Vector2(220, 60)
	back.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	back.offset_left   =  40.0
	back.offset_bottom = -40.0
	back.offset_top    = -100.0
	back.offset_right  =  260.0
	back.pressed.connect(func(): GameManager.change_scene("res://scenes/CharacterSelect.tscn"))
	add_child(back)


func _make_card(data: Dictionary) -> PanelContainer:
	var locked := not GameManager.is_stage_unlocked(data["number"])

	var style := StyleBoxFlat.new()
	style.bg_color = data["color"]
	style.corner_radius_top_left     = 12
	style.corner_radius_top_right    = 12
	style.corner_radius_bottom_left  = 12
	style.corner_radius_bottom_right = 12
	style.border_width_left   = 3
	style.border_width_right  = 3
	style.border_width_top    = 3
	style.border_width_bottom = 3
	style.border_color = data["accent"] if not locked else Color(0.25, 0.25, 0.25)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 310)
	panel.add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 24)
	panel.add_child(hbox)

	# Colour-block biome preview
	var preview := ColorRect.new()
	preview.custom_minimum_size = Vector2(180, 260)
	preview.color = (data["accent"] if not locked else Color(0.15, 0.15, 0.15)) * 0.6
	hbox.add_child(preview)

	# Lock overlay on preview
	if locked:
		var lock_lbl := Label.new()
		lock_lbl.text = "🔒"
		lock_lbl.add_theme_font_size_override("font_size", 48)
		lock_lbl.set_anchors_preset(Control.PRESET_CENTER)
		preview.add_child(lock_lbl)

	# Text column
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_child(vb)

	var sub_lbl := Label.new()
	sub_lbl.text = data["sub"]
	sub_lbl.add_theme_font_size_override("font_size", 20)
	sub_lbl.add_theme_color_override("font_color", data["accent"])
	vb.add_child(sub_lbl)

	var name_lbl := Label.new()
	name_lbl.text = data["name"]
	name_lbl.add_theme_font_size_override("font_size", 32)
	name_lbl.add_theme_color_override("font_color",
			Color(0.9, 0.9, 1.0) if not locked else Color(0.35, 0.35, 0.35))
	vb.add_child(name_lbl)

	if locked:
		var lock_note := Label.new()
		lock_note.text = "Clear previous stage to unlock"
		lock_note.add_theme_font_size_override("font_size", 16)
		lock_note.add_theme_color_override("font_color", Color(0.45, 0.45, 0.45))
		vb.add_child(lock_note)
	else:
		var play_btn := Button.new()
		play_btn.text = "PLAY"
		play_btn.add_theme_font_size_override("font_size", 26)
		play_btn.custom_minimum_size = Vector2(180, 52)
		var stage_scene: String = data["scene"]
		var stage_num: int = data["number"]
		play_btn.pressed.connect(func():
			GameManager.current_stage = stage_num
			GameManager.change_scene(stage_scene)
		)
		vb.add_child(play_btn)

	return panel
