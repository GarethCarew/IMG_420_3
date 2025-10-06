extends CharacterBody2D

signal hp_change
signal kill_all
signal freeze_pickup

var speed = 400
var health = 100
var level = 0
var current_exp = 0.0
var xp_required = 4
var hit_cooldown = 0
var xp_magnet = 0

func _ready():
	hide()
	

func _physics_process(delta: float) -> void:

	var direction = Input.get_vector("Left", "Right", "Up", "Down")
	
	velocity = direction * 500
	
	move_and_slide()
	
	if hit_cooldown > 0:
		hit_cooldown -= delta
		
	var overlapping_enemies = %Hitbox.get_overlapping_bodies()
	
	if overlapping_enemies.size() > 0 && hit_cooldown <= 0:
		health -= 10
		hit_cooldown = 0.33
		hp_change.emit(health)
	
	var overlapping_pickups = %PickupRange.get_overlapping_areas()
	
	# Collision Mask/Layer
	# 1 = 1
	# 2 = 2
	# 3 = 4
	# 4 = 8
	# 5 = 16
	# 6 = 32
	# 7 = 64
	# 8 = 128
	# If multiple layers, sum to get value
	
	if overlapping_pickups.size() > 0:
		for pickup in overlapping_pickups:
			if pickup.collision_layer == 8:
				current_exp += pickup.get_xp_value()
				pickup.queue_free()
			elif pickup.collision_layer == 16:
				xp_magnet = 1
				pickup.queue_free()
			elif pickup.collision_layer == 32: 
				kill_all.emit()
				pickup.queue_free()
			elif pickup.collision_layer == 64:
				freeze_pickup.emit(overlapping_enemies.size())
			if current_exp > xp_required:
				level_up()
	
	if xp_magnet == 1:
		$PickupRange/CollisionShape2D.scale.x += 99 * delta
		$PickupRange/CollisionShape2D.scale.y += 99 * delta
		if $PickupRange/CollisionShape2D.scale.x >= 100:
			xp_magnet = 2
	if xp_magnet == 2:
		$PickupRange/CollisionShape2D.scale.x = 1
		$PickupRange/CollisionShape2D.scale.y = 1
		xp_magnet = 0

func level_up():
	current_exp -= xp_required
	
	xp_required *= 1.1
	
	level +=1
	
	#Level up screen?

func start(pos):
	position = pos
	show()
	$CollisionShape2D.disabled = false
