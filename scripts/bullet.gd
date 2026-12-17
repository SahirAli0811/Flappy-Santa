extends Area2D

signal hit_santa

var velocity := Vector2(-280.0, 0.0)

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position += velocity * delta
	if position.x < -50.0 or position.y < -50.0 or position.y > 700.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Santa":
		hit_santa.emit()
		queue_free()
