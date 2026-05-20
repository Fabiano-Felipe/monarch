extends Control

const TITANS: Array[Dictionary] = [
	{
		"id": "godzilla",
		"name": "GODZILLA",
		"accent": Color(0.0, 0.667, 1.0),
		"frames": "res://titans/godzilla_frames.tres",
		"sprite_scale": Vector2(0.30, 0.30),
		"stats": {"Speed": 2, "Power": 5, "Range": 5, "Defense": 4, "Health": 5}
	},
	{
		"id": "king_kong",
		"name": "KING KONG",
		"accent": Color(1.0, 0.702, 0.0),
		"frames": "res://titans/king_kong_frames.tres",
		"sprite_scale": Vector2(0.18, 0.18),
		"stats": {"Speed": 5, "Power": 4, "Range": 2, "Defense": 3, "Health": 5}
	},
	{
		"id": "skar_king",
		"name": "SKAR KING",
		"accent": Color(0.8, 0.0, 0.0),
		"frames": "res://titans/scar_king_frames.tres",
		"sprite_scale": Vector2(0.18, 0.18),
		"stats": {"Speed": 4, "Power": 3, "Range": 4, "Defense": 2, "Health": 5}
	},
	{
		"id": "shimo",
		"name": "SHIMO",
		"accent": Color(0.667, 0.867, 1.0),
		"frames": "res://titans/shimo_frames.tres",
		"sprite_scale": Vector2(0.19, 0.19),
		"stats": {"Speed": 3, "Power": 4, "Range": 4, "Defense": 3, "Health": 5}
	}
]

var _selected_index: int = 0
var _cards: Array = []

@onready var _cards_row: HBoxContainer = $VBox/CardsRow
@onready var _select_btn: Button = $VBox/SelectButton


func _ready() -> void:
	_build_cards()
	_highlight(_selected_index)
	_select_btn.pressed.connect(_on_select_pressed)


func _build_cards() -> void:
	for i in TITANS.size():
		var card := _make_card(TITANS[i], i)
		_cards_row.add_child(card)
		_cards.append(card)


func _make_card(data: Dictionary, index: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(220, 520)
	panel.gui_input.connect(_on_card_input.bind(index))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	# Sprite preview
	var sprite_holder := SubViewportContainer.new()
	sprite_holder.custom_minimum_size = Vector2(220, 240)
	sprite_holder.stretch = true

	var viewport := SubViewport.new()
	viewport.size = Vector2i(220, 240)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sprite_holder.add_child(viewport)

	var sprite := AnimatedSprite2D.new()
	sprite.position = Vector2(110, 120)
	var frames = load(data["frames"]) as SpriteFrames
	if frames != null:
		sprite.sprite_frames = frames
		sprite.play(&"idle")
	sprite.scale = data["sprite_scale"]
	viewport.add_child(sprite)
	vbox.add_child(sprite_holder)

	# Titan name
	var name_lbl := Label.new()
	name_lbl.text = data["name"]
	name_lbl.add_theme_color_override("font_color", data["accent"])
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 18)
	vbox.add_child(name_lbl)

	# Stat bars (Speed / Power / Range / Defense / Health)
	for stat in ["Speed", "Power", "Range", "Defense", "Health"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)

		var lbl := Label.new()
		lbl.text = stat
		lbl.custom_minimum_size = Vector2(72, 0)
		lbl.add_theme_font_size_override("font_size", 12)
		row.add_child(lbl)

		var value: int = data["stats"][stat]
		for dot in 5:
			var pip := ColorRect.new()
			pip.custom_minimum_size = Vector2(22, 14)
			pip.color = data["accent"] if dot < value else Color(0.18, 0.18, 0.18)
			row.add_child(pip)

		vbox.add_child(row)

	return panel


func _on_card_input(event: InputEvent, index: int) -> void:
	var pressed := false
	if event is InputEventMouseButton:
		pressed = (event as InputEventMouseButton).pressed
	elif event is InputEventScreenTouch:
		pressed = (event as InputEventScreenTouch).pressed
	if pressed:
		_selected_index = index
		_highlight(index)


func _highlight(index: int) -> void:
	for i in _cards.size():
		var card: PanelContainer = _cards[i]
		var accent: Color = TITANS[i]["accent"]
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.06, 0.06, 0.09)
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		if i == index:
			style.border_width_left = 3
			style.border_width_right = 3
			style.border_width_top = 3
			style.border_width_bottom = 3
			style.border_color = accent
			style.shadow_color = Color(accent.r, accent.g, accent.b, 0.6)
			style.shadow_size = 12
			card.scale = Vector2(1.08, 1.08)
		else:
			style.border_width_left = 1
			style.border_width_right = 1
			style.border_width_top = 1
			style.border_width_bottom = 1
			style.border_color = Color(0.25, 0.25, 0.25)
			card.scale = Vector2(1.0, 1.0)
		card.add_theme_stylebox_override("panel", style)


func _on_select_pressed() -> void:
	GameManager.selected_titan = TITANS[_selected_index]["id"]
	GameManager.change_scene("res://scenes/StageSelect.tscn")
