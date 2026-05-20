class_name Coin
extends Area2D
## Collectible canister — supports both the original Player and TitanBase subclasses.


@onready var animation_player := $AnimationPlayer as AnimationPlayer


func _on_body_entered(body: Node2D) -> void:
	animation_player.play(&"picked")
	if body.has_signal("coin_collected"):
		body.coin_collected.emit()
	GameManager.collect_canister()
