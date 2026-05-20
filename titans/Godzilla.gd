class_name Godzilla
extends TitanBase

# Required extra child nodes in Godzilla's scene:
#   $BeamRayCast        — RayCast2D, target_position set at runtime
#   $BeamParticles      — CPUParticles2D, blue-white horizontal spray
#   $GroundCrackParticles — CPUParticles2D, at feet
#   $SFXAttack          — AudioStreamPlayer2D (attack_beam.ogg)

@onready var _beam_cast: RayCast2D = $BeamRayCast
@onready var _beam_particles: CPUParticles2D = $BeamParticles
@onready var _ground_particles: CPUParticles2D = $GroundCrackParticles
@onready var _sfx_attack: AudioStreamPlayer2D = $SFXAttack


func _ready() -> void:
	walk_speed = 120.0
	attack_cooldown = 2.0
	super._ready()


func _apply_passive() -> void:
	pass  # 25% damage reduction is applied in _modify_incoming_damage


func _modify_incoming_damage(amount: int) -> int:
	return int(amount * 0.75)


func _attack() -> void:
	_beam_cast.target_position = Vector2(_facing * 400.0, 0.0)
	_beam_cast.force_raycast_update()
	if _beam_cast.is_colliding():
		var hit := _beam_cast.get_collider()
		if hit.has_method("take_damage"):
			hit.take_damage(2)
		if hit.has_method("stagger"):
			hit.stagger(0.5)
		if hit.has_method("break_tile"):
			hit.break_tile()
	_beam_particles.scale.x = _facing
	_beam_particles.restart()
	_beam_particles.emitting = true
	if _sfx_attack.stream != null:
		_sfx_attack.play()


func _on_land(fall_speed: float) -> void:
	super._on_land(fall_speed)
	if fall_speed > 400.0:
		_ground_particles.restart()
		_ground_particles.emitting = true
