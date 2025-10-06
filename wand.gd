extends Area2D

func shoot():
	const projectile = preload("res://wand_projectile.tscn")
	
	var new_proj = projectile.instantiate()
	
	var enemies = get_overlapping_bodies()
	
	if enemies.size() > 0:
		new_proj.global_position = $"..".global_position
		new_proj.look_at(enemies[0].global_position)
		add_child(new_proj)
	


func _on_cooldown_timeout() -> void:
	shoot()
