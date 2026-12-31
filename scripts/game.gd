extends Node2D

const MAX_SCORE := 100
const PILLAR_GAP := 155.0

@export var pillar_scene: PackedScene
@export var aly_scene: PackedScene
@export var bullet_scene: PackedScene

var score := 0
var spawned_pillars := 0
var aly_spawned := false
var game_ended := false
var aly_instance: Node2D = null

func _ready() -> void:
	randomize()
	$Santa.died.connect(_on_game_over)
	$SpawnTimer.timeout.connect(_on_spawn_timer_timeout)
	$UI/EndPanel/VBox/RestartButton.pressed.connect(_on_restart_pressed)
	$UI/EndPanel/VBox/MenuButton.pressed.connect(_on_menu_pressed)
	_update_hud()

func _process(delta: float) -> void:
	if game_ended:
		return
	# Scroll ground texture horizontally
	$Ground.region_rect.position.x += 175.0 * delta

func _on_spawn_timer_timeout() -> void:
	if game_ended:
		return

	# Spawn Aly right before the 100th pillar (after 98th pillar spawns / approaching 99-100)
	if spawned_pillars >= MAX_SCORE - 2 and not aly_spawned:
		_spawn_aly()

	# Stop spawning beyond the 100th pillar
	if spawned_pillars >= MAX_SCORE:
		$SpawnTimer.stop()
		return

	spawned_pillars += 1
	var pillar := pillar_scene.instantiate()
	var center_y := randf_range(165.0, 415.0)
	pillar.position = Vector2(530.0, center_y)
	pillar.scored.connect(_on_pillar_scored)
	pillar.player_hit.connect(_on_game_over)

	if spawned_pillars == MAX_SCORE:
		pillar.is_goal_pillar = true
		pillar.modulate = Color(1.0, 0.92, 0.55) # Golden highlight for 100th pillar

	$WorldContainer.add_child(pillar)

func _spawn_aly() -> void:
	aly_spawned = true
	aly_instance = aly_scene.instantiate()
	aly_instance.position = Vector2(540.0, 280.0)
	aly_instance.target_santa = $Santa
	aly_instance.bullet_scene = bullet_scene
	aly_instance.bullet_fired.connect(_on_aly_bullet_fired)
	$WorldContainer.add_child(aly_instance)
	$UI/BossWarning.visible = true
	get_tree().create_timer(2.5).timeout.connect(func():
		if is_instance_valid($UI/BossWarning):
			$UI/BossWarning.visible = false
	)

func _on_aly_bullet_fired(bullet: Area2D) -> void:
	if game_ended:
		bullet.queue_free()
		return
	bullet.hit_santa.connect(_on_game_over)
	$WorldContainer.add_child(bullet)

func _on_pillar_scored() -> void:
	if game_ended:
		return
	score += 1
	_update_hud()
	if score >= MAX_SCORE:
		_on_victory()

func _update_hud() -> void:
	$UI/ScoreLabel.text = "Score: %d / %d" % [score, MAX_SCORE]

func _freeze_world() -> void:
	$SpawnTimer.stop()
	$Santa.is_dead = true
	$SnowParticles.speed_scale = 0.0

	if is_instance_valid(aly_instance):
		aly_instance.is_frozen = true
		aly_instance.get_node("ShootTimer").stop()

	# Freeze every pillar and bullet currently in the world
	for child in $WorldContainer.get_children():
		if "is_frozen" in child:
			child.is_frozen = true

func _on_game_over() -> void:
	if game_ended:
		return
	game_ended = true
	_freeze_world()
	$UI/EndPanel/VBox/TitleLabel.text = "GAME OVER!"
	$UI/EndPanel/VBox/SubLabel.text = "Final Score: %d / 100" % score
	$UI/EndPanel.visible = true

func _on_victory() -> void:
	if game_ended:
		return
	game_ended = true
	_freeze_world()
	$UI/EndPanel/VBox/TitleLabel.text = "MERRY CHRISTMAS! YOU WIN!"
	$UI/EndPanel/VBox/SubLabel.text = "You survived Aly & scored 100/100!"
	$UI/EndPanel.visible = true

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
