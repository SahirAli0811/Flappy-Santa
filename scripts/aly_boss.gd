extends Node2D

signal bullet_fired(bullet_instance: Area2D)

@export var bullet_scene: PackedScene
var target_santa: Node2D
var move_time := 0.0
var base_y := 280.0
var is_frozen := false

func _ready() -> void:
	$ShootTimer.wait_time = 1.0
	$ShootTimer.timeout.connect(_on_shoot_timer_timeout)
	$ShootTimer.start()

func _process(delta: float) -> void:
	if is_frozen:
		return
	# Slide Aly into position on the right side before the 100th pillar
	if position.x > 395.0:
		position.x -= 140.0 * delta
	# Bob up and down smoothly
	move_time += delta * 2.4
	position.y = base_y + sin(move_time) * 115.0

func _on_shoot_timer_timeout() -> void:
	if is_frozen or bullet_scene == null:
		return
	var bullet := bullet_scene.instantiate() as Area2D
	bullet.global_position = $GunSprite/Muzzle.global_position
	if target_santa != null and is_instance_valid(target_santa):
		var dir := (target_santa.global_position - bullet.global_position).normalized()
		# Aim toward Santa while always moving left
		dir.x = min(dir.x, -0.5)
		dir = dir.normalized()
		bullet.velocity = dir * 290.0
		bullet.rotation = dir.angle() + PI
	bullet_fired.emit(bullet)
