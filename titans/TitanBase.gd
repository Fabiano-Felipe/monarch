class_name TitanBase
extends CharacterBody2D

signal titan_died()
signal health_changed(new_health: int)
@warning_ignore("unused_signal")
signal coin_collected()

# Required child nodes (must exist in every titan scene):
#   $AnimatedSprite2D  — AnimatedSprite2D with SpriteFrames resource
#   $Camera            — Camera2D

const _GRAVITY: int = 2100
const _JUMP_VELOCITY: float = -725.0
const _TERMINAL_VELOCITY: float = 700.0
const _ACCEL_FACTOR: float = 6.0

@export var max_health: int = 5

var walk_speed: float = 150.0
var attack_cooldown: float = 1.5
var current_health: int = 5
var is_attacking: bool = false
var is_dead: bool = false

var _is_hit: bool = false
var _attack_ready: bool = true
var _facing: float = 1.0
var _was_on_floor: bool = false
var _jump_count: int = 0

# Passive flags — set by subclass in _apply_passive()
var double_jump_enabled: bool = false
var air_control_factor: float = 1.0
var wall_cling: bool = false
var wall_jump: bool = false
var fall_gravity_scale: float = 1.0

# Set to false on boss instances so AI drives input instead
var is_player_controlled: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera

var _attack_timer: Timer


func _ready() -> void:
	current_health = max_health
	_attack_timer = Timer.new()
	_attack_timer.one_shot = true
	_attack_timer.timeout.connect(_on_attack_timer_timeout)
	add_child(_attack_timer)
	sprite.animation_finished.connect(_on_animation_finished)
	_apply_passive()
	sprite.play(&"idle")


func _physics_process(delta: float) -> void:
	if is_dead:
		move_and_slide()
		return

	var on_floor_now := is_on_floor()
	if on_floor_now and not _was_on_floor:
		_on_land(-velocity.y)
		_jump_count = 0
	_was_on_floor = on_floor_now

	var grav_scale := fall_gravity_scale if velocity.y > 0.0 else 1.0
	velocity.y = minf(_TERMINAL_VELOCITY, velocity.y + _GRAVITY * grav_scale * delta)

	if wall_cling and is_on_wall_only() and not on_floor_now and velocity.y > 0.0:
		var dir := Input.get_axis("move_left", "move_right")
		if not is_zero_approx(dir):
			velocity.y *= 0.3

	if is_player_controlled:
		_handle_movement(delta)
	else:
		_handle_ai_movement(delta)

	move_and_slide()
	_update_animation()


func _handle_movement(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	var speed := walk_speed * (air_control_factor if not is_on_floor() else 1.0)
	velocity.x = move_toward(velocity.x, dir * speed, walk_speed * _ACCEL_FACTOR * delta)

	if not is_zero_approx(dir):
		_facing = sign(dir)
		sprite.flip_h = _facing < 0.0

	if Input.is_action_just_pressed("jump"):
		_try_jump()
	elif Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.6

	if Input.is_action_just_pressed("shoot"):
		try_attack()


func _handle_ai_movement(_delta: float) -> void:
	pass  # Overridden by BossAI / boss titan subclass


func _try_jump() -> void:
	if is_on_floor():
		velocity.y = _JUMP_VELOCITY
		_jump_count = 1
	elif double_jump_enabled and _jump_count < 2:
		velocity.y = _JUMP_VELOCITY
		velocity.x *= 2.5
		_jump_count = 2
	elif wall_jump and is_on_wall_only():
		velocity.y = _JUMP_VELOCITY
		velocity.x = -_facing * walk_speed * 1.5
		_jump_count = 1


func _on_land(fall_speed: float) -> void:
	if fall_speed > 400.0:
		_shake_camera(8.0, 0.3)


func _shake_camera(amplitude: float, duration: float) -> void:
	if not is_instance_valid(camera):
		return
	var origin := camera.offset
	var steps := 6
	var step_dur := duration / float(steps)
	var tween := create_tween()
	for i in steps:
		var dir := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
		var factor := 1.0 - float(i) / float(steps)
		tween.tween_property(camera, "offset", origin + dir * amplitude * factor, step_dur)
	tween.tween_property(camera, "offset", origin, step_dur * 0.5)


func _update_animation() -> void:
	if is_dead or _is_hit or is_attacking:
		return
	var anim: StringName = &"walk" if not is_zero_approx(velocity.x) else &"idle"
	if sprite.animation != anim:
		sprite.play(anim)


func take_damage(amount: int) -> void:
	if is_dead or _is_hit:
		return
	var actual := _modify_incoming_damage(amount)
	current_health -= actual
	health_changed.emit(current_health)
	if current_health <= 0:
		_die()
	else:
		_is_hit = true
		sprite.play(&"hit")


func _modify_incoming_damage(amount: int) -> int:
	return amount


func _die() -> void:
	is_dead = true
	is_attacking = false
	velocity = Vector2.ZERO
	sprite.play(&"death")


func try_attack() -> void:
	if is_attacking or is_dead or _is_hit or not _attack_ready:
		return
	is_attacking = true
	_attack_ready = false
	_attack_timer.start(attack_cooldown)
	sprite.play(&"attack")
	_attack()


func _attack() -> void:
	pass


func _apply_passive() -> void:
	pass


func _on_animation_finished() -> void:
	match sprite.animation:
		&"hit":
			_is_hit = false
		&"attack":
			is_attacking = false
		&"death":
			titan_died.emit()
			GameManager.lose_life()


func _on_attack_timer_timeout() -> void:
	_attack_ready = true
