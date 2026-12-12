extends Node
class_name Wallrun

@onready var player: Player = $".."

func _physics_process(delta: float) -> void:
	# Wall
	if player.is_on_wall() and player.state == player.States.WALLRUNNING:
		# walljump
		if Input.is_action_just_pressed("jump"):
			player.set_state(player.States.WALLJUMPING)
			player.velocity = player.get_wall_normal() * player.player_stats.WALLJUMP_VELOCITY
			player.velocity.y += player.player_stats.JUMP_VELOCITY * 1.2



		# wall run
	if player.is_on_wall() and not player.is_on_floor():
		if Input.is_action_pressed("forward"):
			if player.state != player.States.WALLRUNNING:
				player.set_state(player.States.WALLRUNNING)
	else:
		if player.state == player.States.WALLRUNNING:
			player.set_state(player.States.IDLE)
