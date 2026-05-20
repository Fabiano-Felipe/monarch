## Shared scaffolding for procedurally-built stages (Stage 2, Stage 3).
## Subclass must override _build_level() and may override world bounds.
class_name StageBase
extends Node2D

const _PLAYER_SCENE       := preload("res://player/TitanPlayer.tscn")
const _HUD_SCENE          := preload("res://scenes/HUD.tscn")
const _BOSS_TRIGGER_SCENE := preload("res://level/BossTrigger.tscn")
const _ENEMY_SCENE        := preload("res://enemy/enemy.tscn")
const _COIN_SCENE         := preload("res://level/coin.tscn")

var _level: Node2D          # parent for all world geometry
var _player: TitanPlayer    # set in _spawn_player

# Subclass must set these before calling super._ready()
var stage_number: int   = 2
var canister_count: int = 0


func _ready() -> void:
	_level = Node2D.new()
	_level.name = "Level"
	add_child(_level)

	_build_level()
	_spawn_player()
	_add_hud()
	GameManager.start_stage(stage_number, canister_count)


# ── override in subclass ─────────────────────────────────────────────────────

func _build_level() -> void:
	pass


func _player_spawn() -> Vector2:
	return Vector2(120.0, 820.0)

func world_left()   -> float: return -200.0
func world_right()  -> float: return 3900.0
func world_top()    -> float: return -500.0
func world_bottom() -> float: return 960.0


# ── helpers ──────────────────────────────────────────────────────────────────

func _spawn_player() -> void:
	_player = _PLAYER_SCENE.instantiate() as TitanPlayer
	_player.position = _player_spawn()
	_level.add_child(_player)
	var cam := _player.get_node(^"Camera") as Camera2D
	if cam:
		cam.limit_left   = int(world_left())
		cam.limit_right  = int(world_right())
		cam.limit_top    = int(world_top())
		cam.limit_bottom = int(world_bottom())


func _add_hud() -> void:
	var hud := _HUD_SCENE.instantiate()
	add_child(hud)


func _add_boss_trigger(pos: Vector2, hp: int = 15) -> void:
	var trigger := _BOSS_TRIGGER_SCENE.instantiate() as Node2D
	trigger.position = pos
	trigger.set("boss_health", hp)
	_level.add_child(trigger)


func _make_platform(x: float, y: float, w: float, h: float,
		color: Color, friction: float = 0.8) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2(x, y)
	body.collision_layer = 16   # ground layer 5
	body.collision_mask  = 0

	if not is_equal_approx(friction, 0.8):
		var mat := PhysicsMaterial.new()
		mat.friction = friction
		body.physics_material_override = mat

	var shape := RectangleShape2D.new()
	shape.size = Vector2(w, h)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(w * 0.5, h * 0.5)
	body.add_child(col)

	var vis := ColorRect.new()
	vis.size = Vector2(w, h)
	vis.color = color
	body.add_child(vis)

	_level.add_child(body)
	return body


func _make_moving_platform(start: Vector2, end: Vector2,
		w: float, color: Color, period: float = 3.5) -> AnimatableBody2D:
	const H := 28.0
	var body := AnimatableBody2D.new()
	body.position = start
	body.collision_layer = 8    # platform layer 4
	body.collision_mask  = 0

	var shape := RectangleShape2D.new()
	shape.size = Vector2(w, H)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(w * 0.5, H * 0.5)
	body.add_child(col)

	var vis := ColorRect.new()
	vis.size = Vector2(w, H)
	vis.color = color
	body.add_child(vis)

	_level.add_child(body)

	var tw := create_tween().set_loops()
	tw.tween_property(body, "position", end, period).set_trans(Tween.TRANS_SINE)
	tw.tween_property(body, "position", start, period).set_trans(Tween.TRANS_SINE)
	return body


func _place_enemy(x: float, y: float) -> void:
	var e := _ENEMY_SCENE.instantiate() as Enemy
	e.position = Vector2(x, y)
	_level.add_child(e)


func _place_canister(x: float, y: float) -> void:
	var c := _COIN_SCENE.instantiate()
	c.position = Vector2(x, y)
	c.modulate = Color(0.0, 1.0, 0.93)   # cyan = Monarch energy canister
	_level.add_child(c)
