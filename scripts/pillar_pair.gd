extends Node2D

signal scored
signal player_hit

const SPEED := 175.0
var has_scored := false
var is_goal_pillar := false
var is_frozen := false

func _ready() -> void:
	$TopPillar.body_entered.connect(_on_body_entered)
	$BottomPillar.body_entered.connect(_on_body_entered)
	$ScoreZone.body_entered.connect(_on_score_zone_entered)

func _process(delta: float) -> void:
	if is_frozen:
		return
	position.x -= SPEED * delta
	if position.x < -100.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if is_frozen:
		return
	if body.name == "Santa":
		player_hit.emit()

func _on_score_zone_entered(body: Node2D) -> void:
	if is_frozen:
		return
	if body.name == "Santa" and not has_scored:
		has_scored = true
		scored.emit()
