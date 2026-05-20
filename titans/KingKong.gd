class_name KingKong
extends TitanBase

# Required extra child nodes in KingKong's scene:
#   $AxeArea            — Area2D, arc 120px radius in front + below
#   $ShockwaveParticles — CPUParticles2D, golden fire arc at feet
#   $SFXAttack          — AudioStreamPlayer2D (attack_axe.ogg)

@onready var _axe_area: Area2D = $AxeArea
@onready var _shockwave_particles: CPUParticles2D = $ShockwaveParticles
@onready var _sfx_attack: AudioStreamPlayer2D = $SFXAttack


func _ready() -> void:
	walk_speed = 200.0
	attack_cooldown = 1.0
	super._ready()


func _apply_passive() -> void:
	double_jump_enabled = true
	air_control_factor = 1.4


func _attack() -> void:
	# Flip the axe area to match facing direction.
	_axe_area.scale.x = _facing
	var bodies := _axe_area.get_overlapping_bodies()
	for body in bodies:
		if body == self:
			continue
		if body.has_method("take_damage"):
			body.take_damage(3)
	if is_on_floor():
		_shockwave_particles.restart()
		_shockwave_particles.emitting = true
	if _sfx_attack.stream != null:
		_sfx_attack.play()
