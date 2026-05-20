extends Node

signal lives_changed(new_lives: int)
signal score_changed(new_score: int)
signal canister_changed(collected: int, total: int)
signal game_over()
signal stage_cleared()

var selected_titan: String = "godzilla"
var score: int = 0
var lives: int = 3
var current_stage: int = 1
var canisters_collected: int = 0
var canisters_total: int = 0

# Tracks which stages have been cleared for StageSelect lock/unlock.
var stages_cleared: Array[int] = []

# Elapsed time in seconds for the current stage run.
var stage_time: float = 0.0
var _timing_active: bool = false


func _process(delta: float) -> void:
	if _timing_active:
		stage_time += delta


func start_stage(stage_index: int, total_canisters: int) -> void:
	current_stage = stage_index
	canisters_collected = 0
	canisters_total = total_canisters
	stage_time = 0.0
	_timing_active = true


func stop_timer() -> void:
	_timing_active = false


func change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)


func add_score(n: int) -> void:
	score += n
	score_changed.emit(score)


func lose_life() -> void:
	lives -= 1
	lives_changed.emit(lives)
	if lives <= 0:
		game_over.emit()
		change_scene("res://scenes/GameOver.tscn")


func collect_canister() -> void:
	canisters_collected += 1
	add_score(50)
	canister_changed.emit(canisters_collected, canisters_total)


func clear_stage(stage_index: int) -> void:
	if stage_index not in stages_cleared:
		stages_cleared.append(stage_index)
	stop_timer()
	stage_cleared.emit()


func is_stage_unlocked(stage_index: int) -> bool:
	if stage_index == 1:
		return true
	return (stage_index - 1) in stages_cleared


func retry() -> void:
	# Reload the current stage with full lives; keep cleared-stage history.
	lives = 3
	score = 0
	canisters_collected = 0
	canisters_total = 0
	stage_time = 0.0
	_timing_active = false
	match current_stage:
		1: change_scene("res://game_singleplayer.tscn")
		2: change_scene("res://scenes/Stage2.tscn")
		3: change_scene("res://scenes/Stage3.tscn")
		_: change_scene("res://game_singleplayer.tscn")


func reset_run() -> void:
	lives = 3
	score = 0
	canisters_collected = 0
	canisters_total = 0
	stage_time = 0.0
	_timing_active = false
	stages_cleared.clear()
	current_stage = 1
