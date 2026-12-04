extends Node
class_name Sliding

@onready var player: Player = $".."

func _physics_process(_delta: float) -> void:
	# slide 
	if player.previous_state == player.States.SLIDE:
		$CollisionShape3D.shape.height = player.player_stats.STAND_HEIGHT
		$hitbox/CollisionShape3D.shape.height = player.player_stats.STAND_HEIGHT
		player.move_camera_vertical(player.player_stats.CAMERA_STAND_HEIGHT, player.player_stats.CAMERA_MOVE_TIME)
	
	if player.state == player.States.SLIDE:
		$CollisionShape3D.shape.height = player.player_stats.CROUCH_HEIGHT
		$hitbox/CollisionShape3D.shape.height = player.player_stats.CROUCH_HEIGHT
		player.move_camera_vertical(player.player_stats.CAMERA_CROUCH_HEIGHT, player.player_stats.CAMERA_MOVE_TIME)

	if Input.is_action_just_pressed("slide") and player.is_on_floor() and player.velocity.length() > 2.0:
		player.start_slide()
		
	if player.state == player.States.SLIDE:
		var floor_normal = player.get_floor_normal()
		var slope_angle = rad_to_deg(acos(floor_normal.dot(Vector3.UP)))
		if slope_angle > -80.0:
			if slope_angle > 1.0:
				var slide_friction_force = player.velocity * player.player_stats.SLIDE_FRICTION * delta
				player.velocity -= player.slide_friction_force * (slope_angle / 100)
			else:
				var slide_friction_force = player.velocity * player.player_stats.SLIDE_FRICTION * delta
				player.velocity -= player.slide_friction_force
		
			if player.velocity.length() < player.player_stats.SLIDE_DURATION:
				player.stop_slide()
		else:
			player.stop_slide()