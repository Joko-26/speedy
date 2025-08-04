extends ColorRect

@onready var player = $"../.."

func _process(delta: float) -> void:
	material.set_shader_parameter("effect_power", clamp(player.current_velocity / 100.0, 0.0, 1.0))
	material.set_shader_parameter("distortion_power", clamp(player.current_velocity / 500.0, 0.0, 0.08))
	material.set_shader_parameter("blur_strength", clamp(player.current_velocity / 80000.0, 0.001, 0.01))
	$"../../cameraController/Camera3D".fov = clamp(player.current_velocity * 1.5, 75.0, 130.0)
	
