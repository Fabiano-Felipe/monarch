class_name Enemy
extends CharacterBody2D

signal enemy_died()

enum State { WALKING, AGGRO, STAGGER, FROZEN, DEAD }

const WALK_SPEED   = 22.0
const CHASE_SPEED  = 55.0
const AGGRO_RADIUS = 400.0

@export var max_health: int = 3

var current_health: int
var frozen: bool = false
var _state := State.WALKING
var _slow_mult: float = 1.0
var _stagger_timer: float = 0.0
var _freeze_timer: float = 0.0
var _patrol_flip_timer: float = 0.0

@onready var gravity: int = ProjectSettings.get(&"physics/2d/default_gravity")
@onready var platform_detector    := $PlatformDetector     as RayCast2D
@onready var floor_detector_left  := $FloorDetectorLeft    as RayCast2D
@onready var floor_detector_right := $FloorDetectorRight   as RayCast2D
@onready var sprite                := $Sprite2D             as Sprite2D
@onready var animation_player      := $AnimationPlayer      as AnimationPlayer


func _ready() -> void:
	current_health = max_health


func _physics_process(delta: float) -> void:
	_tick_timers(delta)

	match _state:
		State.WALKING, State.AGGRO:
			_do_movement(delta)
		State.STAGGER, State.FROZEN:
			velocity.x = 0.0
		State.DEAD:
			velocity.x = 0.0

	velocity.y += gravity * delta
	move_and_slide()

	if velocity.x > 0.0:
		sprite.scale.x = 0.8
	elif velocity.x < 0.0:
		sprite.scale.x = -0.8

	var anim: String = _choose_animation()
	if anim != animation_player.current_animation:
		animation_player.play(anim)


func _tick_timers(delta: float) -> void:
	if _stagger_timer > 0.0:
		_stagger_timer -= delta
		if _stagger_timer <= 0.0 and _state == State.STAGGER:
			_state = State.WALKING

	if _freeze_timer > 0.0:
		_freeze_timer -= delta
		if _freeze_timer <= 0.0 and _state == State.FROZEN:
			frozen = false
			sprite.modulate = Color.WHITE
			_state = State.WALKING

	_patrol_flip_timer -= delta


func _do_movement(delta: float) -> void:
	# Check aggro
	var titan: Node2D = _nearest_titan()
	if titan != null and global_position.distance_to(titan.global_position) < AGGRO_RADIUS:
		_state = State.AGGRO
		var dir: float = sign(titan.global_position.x - global_position.x)
		velocity.x = dir * CHASE_SPEED * _slow_mult
		return

	if _state == State.AGGRO:
		_state = State.WALKING

	# Patrol
	if velocity.is_zero_approx():
		velocity.x = WALK_SPEED

	if not floor_detector_left.is_colliding():
		velocity.x = WALK_SPEED
	elif not floor_detector_right.is_colliding():
		velocity.x = -WALK_SPEED

	if is_on_wall():
		velocity.x = -velocity.x

	velocity.x *= _slow_mult


func _nearest_titan() -> TitanBase:
	var titans: Array = get_tree().get_nodes_in_group("titan_player")
	for t in titans:
		if t is TitanBase:
			return t as TitanBase
	return null


func _choose_animation() -> StringName:
	match _state:
		State.DEAD:    return &"destroy"
		State.STAGGER: return &"idle"
		State.FROZEN:  return &"idle"
		_:
			return &"walk" if not is_zero_approx(velocity.x) else &"idle"


# ── public API (called by titan attacks) ────────────────────────────────────

func take_damage(amount: int) -> void:
	if _state == State.DEAD:
		return
	var actual: int = amount * (2 if frozen else 1)
	current_health -= actual
	if current_health <= 0:
		destroy()
		GameManager.add_score(100)
	else:
		stagger(0.35)


func stagger(duration: float) -> void:
	if _state == State.DEAD:
		return
	_state = State.STAGGER
	_stagger_timer = duration
	velocity = Vector2.ZERO


func freeze(duration: float) -> void:
	if _state == State.DEAD:
		return
	frozen = true
	_state = State.FROZEN
	_freeze_timer = duration
	velocity = Vector2.ZERO
	sprite.modulate = Color(0.5, 0.8, 1.0)


func apply_pull(from_pos: Vector2, distance: float, duration: float) -> void:
	if _state == State.DEAD:
		return
	var dir: Vector2 = (from_pos - global_position).normalized()
	var tween: Tween = create_tween()
	tween.tween_property(self, "global_position",
		global_position + dir * distance, duration)


func apply_slow(multiplier: float) -> void:
	_slow_mult = multiplier


func remove_slow() -> void:
	_slow_mult = 1.0


func destroy() -> void:
	_state = State.DEAD
	velocity = Vector2.ZERO
	enemy_died.emit()
