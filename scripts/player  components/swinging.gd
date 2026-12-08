extends Node
class_name Swinging

@onready var player: Player = $".."

func _physics_process(delta: float) -> void:
	# swinging
	if Input.is_action_just_pressed("swing") :
		player.shoot_web()
		
	if player.state == player.States.SWINGING:
		var to_hook = player.swing_point - player.global_position
		var distance = to_hook.length()

		if distance > 0:
			player.draw_rope(player.global_position, player.swing_point)
			player.rope.visible = true
			
			var direction_to_hook = to_hook.normalized()

			# Simulate spring pull force toward swing point
			var force = direction_to_hook * player.player_stats.SWING_FORCE * remap(clampf((absf(player.velocity.x) + absf(player.velocity.z) / 2), 1, 100), 1, 100, 1, 4)

			# Optional damping (reduces jitter)
			var damping = -player.velocity.normalized() * player.player_stats.SWING_DAMPING

			player.velocity += (force + damping) * delta
			
			if Input.is_action_just_pressed("jump"):
				player.jump_count = 0
				player.velocity.y = player.jump
				player.set_state(player.States.JUMPING)
				
	else:
		player.rope.visible = false
