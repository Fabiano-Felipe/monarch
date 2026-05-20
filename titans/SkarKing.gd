class_name SkarKing
extends TitanBase

# Required extra child nodes in SkarKing's scene:
#   $WhipArea           — Area2D, 300px horizontal reach
#   $WhipParticles      — CPUParticles2D, crimson crackling arc
#   $SFXAttack          — AudioStreamPlayer2D (attack_whip.ogg)
#
# The dark-gray background (#2d2d2d) of scar-king.png is removed at
# runtime by applying skar_king_bg_remove.gdshader to AnimatedSprite2D.

@onready var _whip_area: Area2D = $WhipArea
@onready var _whip_particles: CPUParticles2D = $WhipParticles
@onready var _sfx_attack: AudioStreamPlayer2D = $SFXAttack


func _ready() -> void:
	walk_speed = 170.0
	attack_cooldown = 1.2
	super._ready()
	_apply_skar_king_shader()


func _apply_passive() -> void:
	wall_cling = true
	wall_jump = true


func _apply_skar_king_shader() -> void:
	var mat := ShaderMaterial.new()
	var shader := load("res://titans/skar_king_bg_remove.gdshader") as Shader
	if shader == null:
		return
	mat.shader = shader
	mat.set_shader_parameter("key_color", Vector4(0.17647, 0.17647, 0.17647, 1.0))
	mat.set_shader_parameter("threshold", 0.15)
	sprite.material = mat


func _attack() -> void:
	_whip_area.scale.x = _facing
	var bodies := _whip_area.get_overlapping_bodies()
	for body in bodies:
		if body == self:
			continue
		if body.has_method("take_damage"):
			body.take_damage(1)
		if body.has_method("apply_pull"):
			body.apply_pull(global_position, 150.0, 0.3)
		if body.has_method("stagger"):
			body.stagger(0.8)
	_whip_particles.scale.x = _facing
	_whip_particles.restart()
	_whip_particles.emitting = true
	if _sfx_attack.stream != null:
		_sfx_attack.play()
