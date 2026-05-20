extends Control

@onready var _score_val:     Label = $UI/VBox/ScoreRow/Value
@onready var _canister_val:  Label = $UI/VBox/CanisterRow/Value
@onready var _time_val:      Label = $UI/VBox/TimeRow/Value
@onready var _next_btn:      Button = $UI/VBox/Buttons/NextButton
@onready var _menu_btn:      Button = $UI/VBox/Buttons/MenuButton


func _ready() -> void:
	_score_val.text    = str(GameManager.score)
	_canister_val.text = "%d / %d" % [GameManager.canisters_collected,
	                                   GameManager.canisters_total]
	_time_val.text     = _fmt_time(GameManager.stage_time)

	# Show NEXT STAGE only when there are more stages to play
	_next_btn.visible = GameManager.current_stage < 3
	_next_btn.pressed.connect(func():
		GameManager.change_scene("res://scenes/StageSelect.tscn")
	)
	_menu_btn.pressed.connect(func():
		GameManager.reset_run()
		GameManager.change_scene("res://scenes/MainMenu.tscn")
	)

	_animate_in()


func _animate_in() -> void:
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)


func _fmt_time(seconds: float) -> String:
	var m := int(seconds) / 60
	var s := int(seconds) % 60
	return "%02d:%02d" % [m, s]
