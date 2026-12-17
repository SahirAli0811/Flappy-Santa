extends CharacterBody2D

signal died

const GRAVITY := 1050.0
const FLAP_VELOCITY := -360.0

var is_dead := false

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _just_clicked():
		flap()

	move_and_slide()

	# Tilt Santa smoothly based on vertical velocity
	rotation = clamp(velocity.y * 0.0012, -0.45, 0.75)

	# Check top/bottom screen bounds
	if position.y < 16.0:
		position.y = 16.0
		velocity.y = 0.0
	elif position.y > 560.0:
		die()

var _was_pressed := false
func _just_clicked() -> bool:
	var pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var just := pressed and not _was_pressed
	_was_pressed = pressed
	return just

func _input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		flap()
	elif event is InputEventScreenTouch and event.pressed:
		flap()

func flap() -> void:
	velocity.y = FLAP_VELOCITY

func die() -> void:
	if is_dead:
		return
	is_dead = true
	died.emit()
