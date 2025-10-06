extends Node2D

signal mob_freeze

@export var mob_scene: PackedScene
@export var xp_orb: PackedScene
@export var xp_magnet: PackedScene
@export var kill_all: PackedScene
@export var freeze: PackedScene
@export var boid_scene: PackedScene

var score
var mobList = []
var boidList = []
var active_weapons = []
var passive_weapons = []

func start_game():
	#score = 0
	$Start_UI.visible = false
	$Game_HUD.visible = true
	$BottomWall.visible = true
	$TopWall.visible = true
	$TileMapLayer.visible = true
	$Player.start($StartPosition.position)
	$MobTimer.start()
	$WinTimer.start()
	$BoidTimer.start()

func _ready():
	pass
	
func is_spawn_location_valid(spawn_pos: Vector2):
	if spawn_pos.x > 5000:
		return false
	elif spawn_pos.x < -5000:
		return false
	elif spawn_pos.y < 0:
		return false
	elif spawn_pos.y > 1920:
		return false
	else:
		return true
	
func convertTimeToText(time: int):
	var seconds = time%60
	var minutes = (time/60)%60
	
	return "%02d:%02d" % [minutes, seconds]
	
func convertXPToFrac(currentEXP: int, neededEXP: int):
	var frac = float(currentEXP)/float(neededEXP)
	
	if frac < 0:
		frac = 0
	
	return frac
	
func _process(delta: float) -> void:
	$Game_HUD/EXPBar.size.x = convertXPToFrac($Player.current_exp, $Player.xp_required)*1920
	$Game_HUD/GameTimerCountdown.text = convertTimeToText($WinTimer.time_left)
	
func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()

	var mob_spawn_location = $Player/MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	while !is_spawn_location_valid(mob_spawn_location.global_position):
		mob_spawn_location.progress_ratio = randf()

	mob.global_position = mob_spawn_location.global_position
	mob.death.connect(_on_mob_death)
	connect("mob_freeze", mob.freeze)
	$Player.connect("kill_all", mob.die)
	
	add_child(mob)
	mobList.append(mob)

func getPointAroundPoint(center: Vector2):
	
	var randomPoint = Vector2(randf_range(-100, 100), randf_range(-100, 100))
	
	var finalPosition = center + randomPoint
	
	while(!is_spawn_location_valid(finalPosition)):
		randomPoint = Vector2(randf_range(-100, 100), randf_range(-100, 100))
		finalPosition = center + randomPoint
	return finalPosition

func _on_boid_timer_timeout() -> void:
	for i in boidList.size():
		var mob = boidList.pop_back()
		
		if mob != null:
			mob.queue_free()
		
	
	var numEnemies = randi_range(8,12)
	
	var mob_spawn_location = $Player/BoidPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	while !is_spawn_location_valid(mob_spawn_location.global_position):
		mob_spawn_location.progress_ratio = randf()
	
	var playerPos = $Player.global_position
	
	var spawnLocDistance = mob_spawn_location.global_position - playerPos
	
	spawnLocDistance *= 5
	
	var targetPos = playerPos - spawnLocDistance
	
	$Target.global_position = targetPos
	
	var randomAngle = randf() * PI * 2
	var randomVelocity = Vector2(cos(randomAngle), sin(randomAngle)) * 50
	var mob_velocity = randomVelocity
	
	for i in numEnemies:
		var mob = boid_scene.instantiate()

		mob.global_position = getPointAroundPoint(mob_spawn_location.global_position)
		#mob.global_position = mob_spawn_location.global_position
		mob.velocity = mob_velocity
		mob.SetTarget($Target)
		
		mob.death.connect(_on_mob_death)
		connect("mob_freeze", mob.freeze)
		$Player.connect("kill_all", mob.die)
		
		add_child(mob)
		mobList.append(mob)
		boidList.append(mob)

func _on_player_hp_change(health: int) -> void:
	$Game_HUD/HealthUI.text = str(health)
	
	if health <= 0:
		$EndScreen.visible = true
		get_tree().paused = true


func _on_start_button_pressed() -> void:
	start_game()

func _on_win_timer_timeout() -> void:
	$WinScreen.visible = true
	get_tree().paused = true

func _on_freeze_pickup(duration: float):
	%FreezeTimer.start(duration)
	%FreezeTimer.paused = false
	$MobTimer.paused = true
	$BoidTimer.paused = true
	mob_freeze.emit()
	pass

func _on_mob_death(mob_position: Vector2):
	var drop_val = randf()
	if drop_val < 0.01:
		var xp_magnet_clone = xp_magnet.instantiate()
		xp_magnet_clone.global_position = mob_position
		add_child(xp_magnet_clone)
	elif drop_val < 0.02 && drop_val > 0.01:
		var kill_all_clone = kill_all.instantiate()
		kill_all_clone.global_position = mob_position
		add_child(kill_all_clone)
	elif drop_val < 0.03 && drop_val > 0.02:
		var freeze_clone = freeze.instantiate()
		freeze_clone.global_position = mob_position
		freeze_clone.freeze_enemies.connect(_on_freeze_pickup)
		add_child(freeze_clone)
	else:
		var exp_orb_clone = xp_orb.instantiate()
		exp_orb_clone.global_position = mob_position
		add_child(exp_orb_clone)


func _on_freeze_timer_timeout() -> void:
	$MobTimer.paused = false
	$BoidTimer.paused = false
	mob_freeze.emit()
