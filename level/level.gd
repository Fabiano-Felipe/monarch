extends Node2D

const LIMIT_LEFT   = -315
const LIMIT_TOP    = -250
const LIMIT_RIGHT  = 955
const LIMIT_BOTTOM = 690

const _BOSS_TRIGGER_SCENE = preload("res://level/BossTrigger.tscn")


func _ready() -> void:
	# Camera limits for whatever player type is in the tree
	for child in get_children():
		var cam: Camera2D = null
		if child is Player:
			cam = child.get_node(^"Camera")
		elif child is TitanBase:
			cam = child.get_node(^"Camera")
		if cam != null:
			cam.limit_left   = LIMIT_LEFT
			cam.limit_top    = LIMIT_TOP
			cam.limit_right  = LIMIT_RIGHT
			cam.limit_bottom = LIMIT_BOTTOM

	# Count collectibles and tell GameManager
	var total := 0
	for child in get_children():
		if child is Coin:
			total += 1
	GameManager.start_stage(GameManager.current_stage, total)

	# Spawn the boss trigger zone near the right edge of the level
	var trigger := _BOSS_TRIGGER_SCENE.instantiate() as Node2D
	trigger.position = Vector2(LIMIT_RIGHT - 80, 640)
	add_child(trigger)
