extends CharacterBody2D

signal death

@onready
var player = get_node("/root/Main/Player")
var frozen = false;
var health = 100

func _physics_process(delta: float) -> void:
	var direction = global_position.direction_to(player.global_position)
	
	velocity = direction * 200
	
	if frozen:
		velocity = Vector2(0,0)
	
	move_and_slide()
	
func die():
	#death.emit(global_position)
	call_deferred("emit_signal", "death", global_position)
	queue_free()
	
func take_damage(damage: int):
	
	health -= damage
	
	if(health <= 0):
		die()

func freeze():
	frozen = !frozen
