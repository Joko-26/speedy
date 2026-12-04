extends Node
class_name Sprinting

@onready var player: Player = $".."

func _physics_process(_delta: float) -> void:
	# sprinting
	if Input.is_action_pressed("sprint") and not player.state in [ player.States.SWINGING, player.States.SLIDE ]:
		player.set_state(player.States.SPRINTING)
	elif Input.is_action_just_released("sprint") and not player.state in [ player.States.SWINGING, player.States.SLIDE ]:
		player.set_state(player.States.WALKING)
