extends Node
class_name Jumping

@onready var player: Player = $".."

func _physics_process(_delta: float) -> void:
	# Jumping
	if Input.is_action_just_pressed("jump"):
		if player.is_on_floor():
			player.jump_count = 1
			player.velocity.y = player.jump
			player.set_state(player.States.JUMPING)

		if not player.is_on_floor():
			if player.jump_count <= player.player_stats.MAX_JUMPS:
				player.jump_count += 1
				player.velocity.y = player.jump
				player.set_state(player.States.JUMPING)
