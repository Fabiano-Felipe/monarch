class_name BossTrigger
extends Area2D

const _BOSS_SCENE_PATH := "res://scenes/BossTitan.tscn"
const _BOSS_SPAWN_OFFSET := Vector2(300, 0)

# If empty, a random non-player titan is chosen at runtime.
@export var boss_titan_id: String = ""
@export var boss_health: int = 15

var _triggered: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1   # player layer
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _triggered or not (body is TitanBase):
		return
	_triggered = true
	_spawn_boss()


func _spawn_boss() -> void:
	var scene: Resource = load(_BOSS_SCENE_PATH)
	if scene == null:
		push_error("BossTrigger: BossTitan.tscn not found at " + _BOSS_SCENE_PATH)
		return

	var all_titans: Array = ["godzilla", "king_kong", "skar_king", "shimo"]
	all_titans.erase(GameManager.selected_titan)
	var pick: String = boss_titan_id if not boss_titan_id.is_empty() \
		else all_titans[randi() % all_titans.size()]

	var boss: Node = scene.instantiate()
	boss.set("boss_titan_id", pick)
	boss.set("max_health", boss_health)
	boss.global_position = global_position + _BOSS_SPAWN_OFFSET
	get_parent().add_child(boss)

	if boss.has_signal("titan_died"):
		boss.titan_died.connect(_on_boss_died.bind(boss))


func _on_boss_died(_boss: Node) -> void:
	GameManager.add_score(500)
	# Brief delay then show results
	get_tree().create_timer(2.5).timeout.connect(_go_to_results)


func _go_to_results() -> void:
	GameManager.clear_stage(GameManager.current_stage)
	GameManager.change_scene("res://scenes/Results.tscn")
