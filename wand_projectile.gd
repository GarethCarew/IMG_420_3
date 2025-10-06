extends Area2D

var travelDistance = 0
var proj_damage = 50

func _physics_process(delta: float) -> void:
	
	var speed = 500 * delta
	var proj_range = 2500
	var direction = Vector2.RIGHT.rotated(rotation)
	
	position += direction * speed
	
	travelDistance += speed
	
	if travelDistance > proj_range:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(proj_damage)

		queue_free()
