extends CharacterBody3D

class_name Player

enum States {IDLE, SPRINTING, WALKING, JUMPING, FALLING, SWINGING, SLIDE, DASH, WALLJUMPING, WALLRUNNING}

@export var player_stats: PlayerStats
@export var CAMERA_CONTROLLER: Camera3D

@onready var rope = $Rope
@onready var l_ray = $"wallrun raycasts/left"
@onready var r_ray = $"wallrun raycasts/right"

var state: States = States.IDLE
var _mouse_input: bool = false
var _rotation_input: float
var _tilt_input: float
var _mouse_rotation: Vector3
var _player_rotation: Vector3
var _camera_rotation: Vector3
var speed: int
var jump: int
var jump_count: int
var swing_point = Vector3.ZERO
var immediate_mesh := ImmediateMesh.new()
var wall_jump_lock_timer := 0.0
var last_tend_direction: String = "normal"
var gravity
var current_velocity: float
var stamina:float
var current_stamina_recovery: float = 0.0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var normal_gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func set_state(new_state: States):
	var previous_state := state
	if previous_state == new_state:
		return

	state = new_state

	# sprint
	if previous_state == States.SPRINTING:
		speed = player_stats.SPEED
		jump = player_stats.JUMP_VELOCITY
		
		
	if state == States.SPRINTING:
		speed = player_stats.SPRINT_SPEED
		
	# wallrun
	if previous_state == States.WALLRUNNING:
		gravity = normal_gravity
		if not last_tend_direction == "normal":
			_tend_camera("normal")
			last_tend_direction = "normal"
		
	if state == States.WALLRUNNING:
		gravity = player_stats.WALLRUN_GRAVITY
		
		var direction = "normal"
		if r_ray.is_colliding():
			direction = "right"
		elif l_ray.is_colliding():
			direction = "left"
			
		if not direction == last_tend_direction:
			_tend_camera(direction)
			last_tend_direction = direction


func attack() -> void:
	var space_state = CAMERA_CONTROLLER.get_world_3d().direct_space_state
	var screen_center = get_viewport().size / 2
	var origin = CAMERA_CONTROLLER.project_ray_origin(screen_center)
	var end = origin + CAMERA_CONTROLLER.project_ray_normal(screen_center) * 1000
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_bodies = true
	var result = space_state.intersect_ray(query)
	print(result)

func shoot_web():
	#get params
	var space = get_world_3d().direct_space_state
	var from = CAMERA_CONTROLLER.global_position
	var to = from + CAMERA_CONTROLLER.global_transform.basis.z * -player_stats.MAX_SWING_DISTANCE
	
	# create ray
	var params = PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = to
	params.exclude = [self]
	var result = space.intersect_ray(params)

	# check if swinging is possible
	if result and result.position.distance_to(global_position) <= player_stats.MAX_SWING_DISTANCE:
		set_state(States.SWINGING)
		swing_point = result.position

# simulate swinging web
func draw_rope(start: Vector3, end: Vector3):
	var dist = self.global_position.distance_to(swing_point)
	rope.look_at(swing_point)
	rope.scale = Vector3(1, 1, -dist)

func _tend_camera(direction: String):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	if direction == "right":
		tween.tween_property(CAMERA_CONTROLLER, "rotation:z", deg_to_rad(player_stats.TEND_VALUE), player_stats.TEND_SPEED)
	elif direction == "left":
		tween.tween_property(CAMERA_CONTROLLER, "rotation:z", deg_to_rad(-player_stats.TEND_VALUE), player_stats.TEND_SPEED)
	elif direction == "normal":
		tween.tween_property(CAMERA_CONTROLLER, "rotation:z", 0, player_stats.TEND_SPEED)

func move_camera_vertical(value: float, time: float):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(CAMERA_CONTROLLER, "transform:y", value, time)
	

func start_slide():
	set_state(States.SLIDE)

	
func stop_slide():
	set_state(States.IDLE)

	
	var move_dir = Vector3(velocity.x, 0, velocity.z).normalized()
	velocity = move_dir * player_stats.SLIDE_SPEED

func _unhandled_input(event: InputEvent) -> void:
	_mouse_input = event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	if _mouse_input:
		_rotation_input = - event.relative.x * player_stats.MOUSE_SENSITIVITY
		_tilt_input = - event.relative.y * player_stats.MOUSE_SENSITIVITY

func _input(event):
	# exit
	if event.is_action_pressed("exit"):
		get_tree().quit()

func update_camera(delta):
	# Rotates camera using euler rotation
	_mouse_rotation.x += _tilt_input * delta
	_mouse_rotation.x = clamp(_mouse_rotation.x, player_stats.TILT_LOWER_LIMIT, player_stats.TILT_UPPER_LIMIT)
	_mouse_rotation.y += _rotation_input * delta
	
	_player_rotation = Vector3(0.0, _mouse_rotation.y, 0.0)
	_camera_rotation = Vector3(_mouse_rotation.x, 0.0, CAMERA_CONTROLLER.rotation.z)

	CAMERA_CONTROLLER.transform.basis = Basis.from_euler(_camera_rotation)
	global_transform.basis = Basis.from_euler(_player_rotation)
	
	# CAMERA_CONTROLLER.rotation.z = 0.0

	_rotation_input = 0.0
	_tilt_input = 0.0
	
func _ready() -> void:
	gravity = normal_gravity
	speed = player_stats.SPEED
	jump = player_stats.JUMP_VELOCITY
	# Get mouse input
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	rope.visible = false
	

func _physics_process(delta):

	# stamina timer
	if current_stamina_recovery + 1 <= player_stats.STAMINA_RECOVERY_SPEED:
		current_stamina_recovery += 1
	else:
		current_stamina_recovery = 0.0
		if stamina + player_stats.STAMINA_RECOVERY <= player_stats.MAX_STAMINA:
			stamina += player_stats.STAMINA_RECOVERY
		else:
			stamina = player_stats.MAX_STAMINA
	

	if wall_jump_lock_timer > 0.0:
		wall_jump_lock_timer -= delta
		
	$HUD/normal.text = str(velocity.length())
	current_velocity = velocity.length()
	
	var friction_force = velocity * player_stats.FRICTION * delta
	velocity -= friction_force
	 
	# Update camera movement based on mouse movement
	update_camera(delta)
	
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if not state in [States.SLIDE, States.WALLRUNNING, States.WALLJUMPING]:
			set_state(States.IDLE)
			
	if not state in [States.DASH, States.SLIDE, States.WALLJUMPING]:
	# movement
		if is_on_floor():
			if Input.is_action_pressed("keep-momentum"): 
				var input_dir = Input.get_vector("left", "right", "forward", "backward")
				var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
				
				if direction:
					var horizontal_velocity = Vector2(velocity.x, velocity.z)
					var target_velocity = Vector2(direction.x, direction.z) * speed

					horizontal_velocity = horizontal_velocity.move_toward(target_velocity, player_stats.ACCELERATION * speed)

					velocity.x = horizontal_velocity.x
					velocity.z = horizontal_velocity.y
			else:
				var input_dir = Input.get_vector("left", "right", "forward", "backward")
				var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

				if input_dir:
					velocity.x = direction.x * speed / 2
					velocity.z = direction.z * speed / 2
				else:
					velocity.x = move_toward(velocity.x, 0.0, 1)
					velocity.z = move_toward(velocity.z, 0.0, 1)

		else:
			var input_dir = Input.get_vector("left", "right", "forward", "backward")
			var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

			if direction:
				var horizontal_velocity = Vector2(velocity.x, velocity.z)
				var target_velocity = Vector2(direction.x, direction.z) * speed

				if state == States.SWINGING:
					horizontal_velocity = horizontal_velocity.move_toward(target_velocity, player_stats.ACCELERATION * speed / 2.5)
				else:
					horizontal_velocity = horizontal_velocity.move_toward(target_velocity, player_stats.ACCELERATION * speed / 3)

				velocity.x = horizontal_velocity.x
				velocity.z = horizontal_velocity.y
		
	move_and_slide()


func _on_dash_timeout() -> void:
	if not state == States.SWINGING:
		set_state(States.IDLE) # Replace with function body.
