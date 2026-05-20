class_name Shimo
extends TitanBase

# Required extra child nodes in Shimo's scene:
#   $FrostArea          — Area2D, cone 200px forward / 90-degree arc
#   $FrostParticles     — CPUParticles2D, ice-blue crystal burst cone
#   $SFXAttack          — AudioStreamPlayer2D (attack_frost.ogg)

const _ICE_PATCH_INTERVAL: float = 1.5
const _ICE_PATCH_SCENE_PATH := "res://titans/IcePatch.tscn"

@onready var _frost_area: Area2D = $FrostArea
@onready var _frost_particles: CPUParticles2D = $FrostParticles
@onready var _sfx_attack: AudioStreamPlayer2D = $SFXAttack

var _ice_patch_timer: float = 0.0


func _ready() -> void:
	walk_speed = 150.0
	attack_cooldown = 1.5
	super._ready()


func _apply_passive() -> void:
	fall_gravity_scale = 0.7


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not is_dead and is_on_floor() and not is_zero_approx(velocity.x):
		_ice_patch_timer += delta
		if _ice_patch_timer >= _ICE_PATCH_INTERVAL:
			_ice_patch_timer = 0.0
			_spawn_ice_patch()


func _spawn_ice_patch() -> void:
	var scene = load(_ICE_PATCH_SCENE_PATH)
	if scene == null:
		return
	var patch := scene.instantiate() as Node2D
	patch.global_position = global_position
	get_parent().add_child(patch)


func _attack() -> void:
	_frost_area.scale.x = _facing
	var bodies := _frost_area.get_overlapping_bodies()
	for body in bodies:
		if body == self:
			continue
		if body.has_method("freeze"):
			body.freeze(2.0)
	_frost_particles.scale.x = _facing
	_frost_particles.restart()
	_frost_particles.emitting = true
	if _sfx_attack.stream != null:
		_sfx_attack.play()
