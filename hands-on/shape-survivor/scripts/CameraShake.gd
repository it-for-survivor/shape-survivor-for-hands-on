extends Camera2D

@export var shake_decay: float = 5.0

var _shake_strength: float = 0.0

func shake(amount: float) -> void:
	_shake_strength = amount

func _process(delta: float) -> void:
	if _shake_strength > 0.0:
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength
		_shake_strength = max(0.0, _shake_strength - shake_decay * delta)
	else:
		offset = Vector2.ZERO
