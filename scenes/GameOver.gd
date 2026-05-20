extends Control

const FRAMES_PATHS := {
	"godzilla":  "res://titans/godzilla_frames.tres",
	"king_kong": "res://titans/king_kong_frames.tres",
	"skar_king": "res://titans/scar_king_frames.tres",
	"shimo":     "res://titans/shimo_frames.tres",
}
const DEATH_SCALES := {
	"godzilla":  Vector2(0.65, 0.65),
	"king_kong": Vector2(0.45, 0.45),
	"skar_king": Vector2(0.45, 0.45),
	"shimo":     Vector2(0.46, 0.46),
}

@onready var _overlay: ColorRect      = $DarkOverlay
@onready var _sprite:  AnimatedSprite2D = $TitanSprite
@onready var _title:   Label           = $UI/VBox/Title
@onready var _retry:   Button          = $UI/VBox/RetryButton
@onready var _menu:    Button          = $UI/VBox/MenuButton


func _ready() -> void:
	_overlay.modulate.a = 0.0
	_title.modulate.a   = 0.0

	_setup_sprite()
	_animate_in()

	_retry.pressed.connect(func(): GameManager.retry())
	_menu.pressed.connect(func():
		GameManager.reset_run()
		GameManager.change_scene("res://scenes/MainMenu.tscn")
	)


func _setup_sprite() -> void:
	var id := GameManager.selected_titan
	var path: String = FRAMES_PATHS.get(id, "")
	if path.is_empty():
		return
	var frames := load(path) as SpriteFrames
	if frames == null:
		return
	_sprite.sprite_frames = frames
	_sprite.scale = DEATH_SCALES.get(id, Vector2(0.5, 0.5))

	# Apply Skar King background removal shader
	if id == "skar_king":
		var mat := ShaderMaterial.new()
		var shader := load("res://titans/skar_king_bg_remove.gdshader") as Shader
		if shader:
			mat.shader = shader
			mat.set_shader_parameter("key_color", Vector4(0.17647, 0.17647, 0.17647, 1.0))
			mat.set_shader_parameter("threshold", 0.15)
			_sprite.material = mat

	_sprite.play(&"death")


func _animate_in() -> void:
	# 1. Fade in dark overlay
	var ov := create_tween()
	ov.tween_property(_overlay, "modulate:a", 0.82, 0.7).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.5).timeout

	# 2. Fade in title after overlay
	var tl := create_tween()
	tl.tween_property(_title, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE)
