extends Control

const TITAN_BLUE := Color(0.0, 0.667, 1.0)

# Parallax layer offsets (reset when they exceed one screen width)
var _parallax_offsets := [0.0, 0.0, 0.0]
var _parallax_speeds  := [18.0, 32.0, 52.0]
var _parallax_rects: Array[ColorRect] = []

@onready var _title_lbl:    Label          = $UI/VBox/Title
@onready var _start_btn:    Button         = $UI/VBox/StartButton
@onready var _lightning:    CPUParticles2D = $Lightning
@onready var _atmosphere:   CPUParticles2D = $Atmosphere


func _ready() -> void:
	_start_btn.pressed.connect(_on_start_pressed)
	_start_btn.modulate.a = 0.0
	_title_lbl.modulate.a = 0.0
	_title_lbl.scale      = Vector2(0.05, 0.05)
	# Register parallax rects from scene tree
	_parallax_rects.append($Parallax0 as ColorRect)
	_parallax_rects.append($Parallax1 as ColorRect)
	_parallax_rects.append($Parallax2 as ColorRect)
	_play_intro()


func _process(delta: float) -> void:
	# Scroll the three parallax colour rects leftward and wrap
	for i in _parallax_rects.size():
		_parallax_offsets[i] -= _parallax_speeds[i] * delta
		if _parallax_offsets[i] <= -1080.0:
			_parallax_offsets[i] = 0.0
		_parallax_rects[i].position.x = _parallax_offsets[i]


func _play_intro() -> void:
	# 1. brief pause, then lightning strike
	await get_tree().create_timer(0.6).timeout
	_lightning.restart()
	_lightning.emitting = true

	await get_tree().create_timer(0.22).timeout

	# 2. title slams down from above
	_title_lbl.position.y -= 120.0
	var slam := create_tween().set_parallel(true)
	slam.tween_property(_title_lbl, "modulate:a", 1.0, 0.10)
	slam.tween_property(_title_lbl, "scale",
			Vector2(1.25, 1.25), 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	slam.tween_property(_title_lbl, "position:y",
			_title_lbl.position.y + 120.0, 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.12).timeout

	# 3. settle with a slight over-bounce
	var settle := create_tween()
	settle.tween_property(_title_lbl, "scale",
			Vector2(1.0, 1.0), 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await settle.finished

	# 4. fade in START button
	_start_btn.modulate.a = 0.0
	var btn_tw := create_tween()
	btn_tw.tween_property(_start_btn, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)


func _on_start_pressed() -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func(): GameManager.change_scene("res://scenes/CharacterSelect.tscn"))


