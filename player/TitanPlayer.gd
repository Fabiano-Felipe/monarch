class_name TitanPlayer
extends TitanBase

# ── per-titan sprite scales (sprite sheet pixels → game-world units) ──────────
const _SCALES := {
	"godzilla":  Vector2(0.14, 0.14),
	"king_kong": Vector2(0.10, 0.10),
	"skar_king": Vector2(0.10, 0.10),
	"shimo":     Vector2(0.10, 0.10),
}

const _FRAMES_PATHS := {
	"godzilla":  "res://titans/godzilla_frames.tres",
	"king_kong": "res://titans/king_kong_frames.tres",
	"skar_king": "res://titans/scar_king_frames.tres",
	"shimo":     "res://titans/shimo_frames.tres",
}

# ── VFX / attack nodes ────────────────────────────────────────────────────────
@onready var _beam_cast:          RayCast2D         = $BeamRayCast
@onready var _beam_particles:     CPUParticles2D    = $BeamParticles
@onready var _ground_particles:   CPUParticles2D    = $GroundCrackParticles
@onready var _axe_area:           Area2D            = $AxeArea
@onready var _shockwave_particles:CPUParticles2D    = $ShockwaveParticles
@onready var _whip_area:          Area2D            = $WhipArea
@onready var _whip_particles:     CPUParticles2D    = $WhipParticles
@onready var _frost_area:         Area2D            = $FrostArea
@onready var _frost_particles:    CPUParticles2D    = $FrostParticles
@onready var _sfx_attack:         AudioStreamPlayer2D = $SFXAttack

var _ice_patch_timer: float = 0.0


func _ready() -> void:
	add_to_group("titan_player")
	var id := GameManager.selected_titan
	_set_stats(id)
	_load_frames(id)        # load SpriteFrames before super calls sprite.play()
	super._ready()           # → _apply_passive() + sprite.play("idle")
	if id == "skar_king":
		_apply_bg_shader()


# ── configuration ─────────────────────────────────────────────────────────────

func _set_stats(id: String) -> void:
	match id:
		"godzilla":
			walk_speed = 120.0
			attack_cooldown = 2.0
		"king_kong":
			walk_speed = 200.0
			attack_cooldown = 1.0
		"skar_king":
			walk_speed = 170.0
			attack_cooldown = 1.2
		"shimo":
			walk_speed = 150.0
			attack_cooldown = 1.5


func _load_frames(id: String) -> void:
	var path: String = _FRAMES_PATHS.get(id, "")
	if path.is_empty():
		return
	var frames := load(path) as SpriteFrames
	if frames != null:
		sprite.sprite_frames = frames
	sprite.scale = _SCALES.get(id, Vector2(0.12, 0.12))


func _apply_bg_shader() -> void:
	var mat := ShaderMaterial.new()
	var shader := load("res://titans/skar_king_bg_remove.gdshader") as Shader
	if shader == null:
		return
	mat.shader = shader
	mat.set_shader_parameter("key_color", Vector4(0.17647, 0.17647, 0.17647, 1.0))
	mat.set_shader_parameter("threshold", 0.15)
	sprite.material = mat


# ── TitanBase virtuals ────────────────────────────────────────────────────────

func _apply_passive() -> void:
	match GameManager.selected_titan:
		"king_kong":
			double_jump_enabled = true
			air_control_factor  = 1.4
		"skar_king":
			wall_cling = true
			wall_jump  = true
		"shimo":
			fall_gravity_scale = 0.7


func _modify_incoming_damage(amount: int) -> int:
	if GameManager.selected_titan == "godzilla":
		return int(amount * 0.75)
	return amount


func _attack() -> void:
	match GameManager.selected_titan:
		"godzilla":  _attack_godzilla()
		"king_kong": _attack_king_kong()
		"skar_king": _attack_skar_king()
		"shimo":     _attack_shimo()


func _on_land(fall_speed: float) -> void:
	super._on_land(fall_speed)
	if GameManager.selected_titan == "godzilla" and fall_speed > 400.0:
		_ground_particles.restart()
		_ground_particles.emitting = true


# ── physics override for Shimo ice-patch passive ──────────────────────────────

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if GameManager.selected_titan == "shimo" and not is_dead:
		if is_on_floor() and not is_zero_approx(velocity.x):
			_ice_patch_timer += delta
			if _ice_patch_timer >= 1.5:
				_ice_patch_timer = 0.0
				_spawn_ice_patch()


func _spawn_ice_patch() -> void:
	var scene := load("res://titans/IcePatch.tscn")
	if scene == null:
		return
	var patch := scene.instantiate() as Node2D
	patch.global_position = global_position
	get_parent().add_child(patch)


# ── titan attacks ─────────────────────────────────────────────────────────────

func _attack_godzilla() -> void:
	_beam_cast.target_position = Vector2(_facing * 400.0, 0.0)
	_beam_cast.force_raycast_update()
	if _beam_cast.is_colliding():
		var hit := _beam_cast.get_collider()
		if hit.has_method("take_damage"):
			hit.take_damage(2)
		if hit.has_method("stagger"):
			hit.stagger(0.5)
	_beam_particles.scale.x = _facing
	_beam_particles.restart()
	_beam_particles.emitting = true
	if _sfx_attack.stream != null:
		_sfx_attack.play()


func _attack_king_kong() -> void:
	_axe_area.scale.x = _facing
	for body in _axe_area.get_overlapping_bodies():
		if body == self:
			continue
		if body.has_method("take_damage"):
			body.take_damage(3)
	if is_on_floor():
		_shockwave_particles.restart()
		_shockwave_particles.emitting = true
	if _sfx_attack.stream != null:
		_sfx_attack.play()


func _attack_skar_king() -> void:
	_whip_area.scale.x = _facing
	for body in _whip_area.get_overlapping_bodies():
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


func _attack_shimo() -> void:
	_frost_area.scale.x = _facing
	for body in _frost_area.get_overlapping_bodies():
		if body == self:
			continue
		if body.has_method("freeze"):
			body.freeze(2.0)
	_frost_particles.scale.x = _facing
	_frost_particles.restart()
	_frost_particles.emitting = true
	if _sfx_attack.stream != null:
		_sfx_attack.play()
