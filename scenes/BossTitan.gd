class_name BossTitan
extends TitanPlayer

enum BossState { PATROL, AGGRO }

const PATROL_SPEED  := 60.0
const _PATROL_FLIP_INTERVAL := 3.0

@export var boss_titan_id: String = "king_kong"

var _boss_state: BossState = BossState.PATROL
var _patrol_flip_timer: float = _PATROL_FLIP_INTERVAL
var _player: TitanBase = null


func _ready() -> void:
	is_player_controlled = false
	# Override the player's selected titan with the boss's titan
	# by temporarily patching GameManager — reset after super._ready()
	var saved_titan := GameManager.selected_titan
	GameManager.selected_titan = boss_titan_id
	super._ready()
	GameManager.selected_titan = saved_titan

	remove_from_group("titan_player")  # enemies use "titan_player" to find targets
	add_to_group("boss_titan")
	_find_player()


func _find_player() -> void:
	var nodes := get_tree().get_nodes_in_group("titan_player")
	for n in nodes:
		if n != self and n is TitanBase:
			_player = n as TitanBase
			return


func _attack() -> void:
	# Route through boss_titan_id, not GameManager.selected_titan
	match boss_titan_id:
		"godzilla":  _attack_godzilla()
		"king_kong": _attack_king_kong()
		"skar_king": _attack_skar_king()
		"shimo":     _attack_shimo()


func _apply_passive() -> void:
	# Override: boss uses boss_titan_id passives, not player's
	match boss_titan_id:
		"king_kong":
			double_jump_enabled = true
			air_control_factor  = 1.4
		"skar_king":
			wall_cling = true
			wall_jump  = true
		"shimo":
			fall_gravity_scale = 0.7


func _handle_ai_movement(delta: float) -> void:
	if is_dead or _is_hit:
		velocity.x = 0.0
		return

	if _player == null or not is_instance_valid(_player) or _player.is_dead:
		_find_player()
		_do_patrol(delta)
		return

	var dist := global_position.distance_to(_player.global_position)
	if dist < 400.0:
		_boss_state = BossState.AGGRO

	match _boss_state:
		BossState.PATROL:
			_do_patrol(delta)
		BossState.AGGRO:
			_do_aggro(dist)


func _do_patrol(delta: float) -> void:
	_patrol_flip_timer -= delta
	if is_on_wall() or _patrol_flip_timer <= 0.0:
		_facing = -_facing
		_patrol_flip_timer = _PATROL_FLIP_INTERVAL + randf_range(-0.5, 0.5)

	velocity.x = _facing * PATROL_SPEED
	sprite.flip_h = _facing < 0.0


func _do_aggro(dist: float) -> void:
	var attack_range := _get_attack_range()

	# Face the player
	_facing = sign(_player.global_position.x - global_position.x)
	if is_zero_approx(_facing):
		_facing = 1.0
	sprite.flip_h = _facing < 0.0

	if dist <= attack_range and not is_attacking:
		velocity.x = 0.0
		try_attack()
	else:
		velocity.x = _facing * walk_speed * 0.75


func _get_attack_range() -> float:
	match boss_titan_id:
		"godzilla":  return 350.0
		"king_kong": return 150.0
		"skar_king": return 260.0
		"shimo":     return 190.0
	return 200.0


# On death: base class handles titan_died signal → BossTrigger awards score.
