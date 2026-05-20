extends CanvasLayer

const ACCENT_COLORS := {
	"godzilla":  Color(0.0,   0.667, 1.0),
	"king_kong": Color(1.0,   0.702, 0.0),
	"skar_king": Color(0.8,   0.0,   0.0),
	"shimo":     Color(0.667, 0.867, 1.0),
}
const PIP_FULL  := Color(1.0, 1.0, 1.0)   # tinted by accent at build time
const PIP_EMPTY := Color(0.15, 0.15, 0.15)

var _health_pips: Array[ColorRect] = []
var _score_lbl: Label
var _canister_lbl: Label
var _lives_lbl: Label
var _accent: Color


func _ready() -> void:
	_accent = ACCENT_COLORS.get(GameManager.selected_titan, Color.WHITE)
	_build_ui()
	_connect_signals()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# ── top bar ────────────────────────────────────────────────────────────────
	var top := HBoxContainer.new()
	top.position = Vector2(24, 24)
	top.custom_minimum_size = Vector2(1032, 56)
	top.add_theme_constant_override("separation", 0)
	root.add_child(top)

	# Health pips — left
	var health_box := HBoxContainer.new()
	health_box.add_theme_constant_override("separation", 6)
	health_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(health_box)

	for i in 5:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(40, 32)
		pip.color = _accent
		_health_pips.append(pip)
		health_box.add_child(pip)

	# Score + canister — center
	var score_box := VBoxContainer.new()
	score_box.alignment = BoxContainer.ALIGNMENT_CENTER
	score_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(score_box)

	_score_lbl = Label.new()
	_score_lbl.text = "0"
	_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_lbl.add_theme_font_size_override("font_size", 28)
	_score_lbl.add_theme_color_override("font_color", Color.WHITE)
	score_box.add_child(_score_lbl)

	_canister_lbl = Label.new()
	_canister_lbl.text = "0 / 0"
	_canister_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_canister_lbl.add_theme_font_size_override("font_size", 18)
	_canister_lbl.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9))
	score_box.add_child(_canister_lbl)

	# Lives — right
	var lives_box := HBoxContainer.new()
	lives_box.alignment = BoxContainer.ALIGNMENT_END
	lives_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(lives_box)

	_lives_lbl = Label.new()
	_lives_lbl.text = "★ ★ ★"
	_lives_lbl.add_theme_font_size_override("font_size", 26)
	_lives_lbl.add_theme_color_override("font_color", _accent)
	lives_box.add_child(_lives_lbl)


func _connect_signals() -> void:
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.canister_changed.connect(_on_canister_changed)

	# Connect to player health — wait one frame for player _ready() to finish
	await get_tree().process_frame
	var titans := get_tree().get_nodes_in_group("titan_player")
	for t in titans:
		if t is TitanBase and not (t is BossTitan):
			(t as TitanBase).health_changed.connect(_on_health_changed)
			break


# ── signal handlers ──────────────────────────────────────────────────────────

func _on_health_changed(new_health: int) -> void:
	for i in _health_pips.size():
		_health_pips[i].color = _accent if i < new_health else PIP_EMPTY


func _on_score_changed(new_score: int) -> void:
	_score_lbl.text = str(new_score)


func _on_lives_changed(new_lives: int) -> void:
	var stars := ""
	for i in new_lives:
		stars += "★ "
	_lives_lbl.text = stars.strip_edges()


func _on_canister_changed(collected: int, total: int) -> void:
	_canister_lbl.text = "%d / %d" % [collected, total]
