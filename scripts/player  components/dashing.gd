extends Node
class_name Dashing

@onready var player: Player = $".."

func _physics_process(delta: float) -> void:
	# Dash
	if Input.is_action_just_pressed("dash") and player.stamina >= player.player_stats.DASH_STAMINA:
		$"../dash".wait_time = player.player_stats.DASH_DURATION
		$"../dash".start()
		player.set_state(player.States.DASH)
		var direction = (player.transform.basis * Vector3(0.0, 0, -1.0)).normalized()
		player.velocity.x = direction.x * player.player_stats.DASH_VELOCITY
		player.velocity.z = direction.z * player.player_stats.DASH_VELOCITY
		player.stamina -= player.player_stats.DASH_STAMINA
