class_name IcePatch
extends Area2D

const DURATION: float = 4.0

var _elapsed: float = 0.0
var _slowed_bodies: Array[Node] = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= DURATION:
		for body in _slowed_bodies:
			if is_instance_valid(body) and body.has_method("remove_slow"):
				body.remove_slow()
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is TitanBase:
		return
	if body.has_method("apply_slow"):
		body.apply_slow(0.5)
		_slowed_bodies.append(body)


func _on_body_exited(body: Node2D) -> void:
	if body.has_method("remove_slow"):
		body.remove_slow()
	_slowed_bodies.erase(body)
