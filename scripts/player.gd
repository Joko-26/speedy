extends CharacterBody3D

enum States {IDLE, SPRINTING, WALKING, JUMPING, FALLING, SWINGING, SLIDE, DASH}

@export var SPEED : float
@export var SPRINT_SPEED : float
@export var JUMP_VELOCITY : float
@export var DASH_VELOCITY : float
@export var DASH_DURATION : float
@export var SWING_FORCE : float
@export var SWING_DAMPING : float
@export var MAX_SWING_DISTANCE : float
@export var MOUSE_SENSITIVITY : float 
@export var TILT_LOWER_LIMIT := deg_to_rad(-90.0)
@export var TILT_UPPER_LIMIT := deg_to_rad(90.0)
@export var CAMERA_CONTROLLER : Camera3D
@export var MAX_JUMPS : int

@onready var WebLine = $WebLine


var state: States = States.IDLE
var _mouse_input : bool = false
var _rotation_input : float
var _tilt_input : float
var _mouse_rotation : Vector3
var _player_rotation : Vector3
var _camera_rotation : Vector3
var speed : int
var jump : int
var jump_count : int
var swing_point = Vector3.ZERO
var immediate_mesh := ImmediateMesh.new()


# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _set_state(new_state:States):
	var previous_state := state
	state = new_state
	
	# sprint
	if previous_state == States.SPRINTING:
		speed = SPEED
		jump = JUMP_VELOCITY
		
	if  state == States.SPRINTING:
		speed = SPRINT_SPEED


func _attack() -> void:
	var space_state = CAMERA_CONTROLLER.get_world_3d().direct_space_state
	var screen_center = get_viewport().size / 2
	var origin = CAMERA_CONTROLLER.project_ray_origin(screen_center)
	var end = origin + CAMERA_CONTROLLER.project_ray_normal(screen_center) * 1000
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_bodies = true
	var result = space_state.intersect_ray(query)
	print(result)

func _shoot_web():
	#get params
	var space = get_world_3d().direct_space_state
	var from = CAMERA_CONTROLLER.global_position
	var to = from + CAMERA_CONTROLLER.global_transform.basis.z * -MAX_SWING_DISTANCE
	
	# create ray
	var params = PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = to
	params.exclude = [self]
	var result = space.intersect_ray(params)

	# check if swinging is possible
	if result and result.position.distance_to(global_position) <= MAX_SWING_DISTANCE:
		_set_state(States.SWINGING)
		swing_point = result.position

# simulate swinging web
func _draw_web_line(start: Vector3, end: Vector3):
	# clear mesh
	immediate_mesh.clear_surfaces()
	immediate_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	
	# create new mesh positions
	immediate_mesh.surface_add_vertex(start)
	immediate_mesh.surface_add_vertex(end)
	
	# create mesh
	immediate_mesh.surface_end()

func _unhandled_input(event: InputEvent) -> void:
	_mouse_input = event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	if _mouse_input:
		_rotation_input = -event.relative.x * MOUSE_SENSITIVITY
		_tilt_input = -event.relative.y * MOUSE_SENSITIVITY
		
func _input(event):
	# exit
	if event.is_action_pressed("exit"):
		get_tree().quit()
		
func _update_camera(delta):
	
	# Rotates camera using euler rotation
	_mouse_rotation.x += _tilt_input * delta
	_mouse_rotation.x = clamp(_mouse_rotation.x, TILT_LOWER_LIMIT, TILT_UPPER_LIMIT)
	_mouse_rotation.y += _rotation_input * delta
	
	_player_rotation = Vector3(0.0,_mouse_rotation.y,0.0)
	_camera_rotation = Vector3(_mouse_rotation.x,0.0,0.0)

	CAMERA_CONTROLLER.transform.basis = Basis.from_euler(_camera_rotation)
	global_transform.basis = Basis.from_euler(_player_rotation)
	
	CAMERA_CONTROLLER.rotation.z = 0.0

	_rotation_input = 0.0
	_tilt_input = 0.0
	
func _ready() -> void:
	speed = SPEED
	jump = JUMP_VELOCITY
	# Get mouse input
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	WebLine.mesh = immediate_mesh

func _physics_process(delta):
	print(state)
	
	# Update camera movement based on mouse movement
	_update_camera(delta)
	
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		_set_state(States.IDLE)
	
	# sprinting
	if Input.is_action_pressed("sprint"):
		_set_state(States.SPRINTING)
	elif Input.is_action_just_released("sprint"):
		_set_state(States.WALKING)
		
		
	# Jumping
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			jump_count = 1
			velocity.y = jump
			_set_state(States.JUMPING)
		if not is_on_floor() and jump_count <= MAX_JUMPS:
			velocity.y = jump
			_set_state(States.JUMPING)
			jump_count += 1
	
	# swinging
	if Input.is_action_just_pressed("swing"):
		print("swing")
		_shoot_web()
		
	if state == States.SWINGING:
		var to_hook = swing_point - global_position
		var distance = to_hook.length()

		if distance > 0:
			_draw_web_line(global_position, swing_point)
			WebLine.visible = true
			
			var direction_to_hook = to_hook.normalized()

			# Simulate spring pull force toward swing point
			var force = direction_to_hook * SWING_FORCE

			# Optional damping (reduces jitter)
			var damping = -velocity.normalized() * SWING_DAMPING

			velocity += (force + damping) * delta
	else:
		WebLine.visible = false
	
	# Dash
	if Input.is_action_just_pressed("dash"):
		$dash.wait_time = DASH_DURATION
		$dash.start()
		_set_state(States.DASH)
		var direction = (transform.basis * Vector3(0.0, 0, -1.0)).normalized()
		velocity.x = direction.x * DASH_VELOCITY
		velocity.z = direction.z * DASH_VELOCITY
	
	if is_on_floor() and not state == States.DASH:
		# Moving
		var input_dir = Input.get_vector("left", "right", "forward", "backward")
		
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
	
		
	move_and_slide()


func _on_dash_timeout() -> void:
	_set_state(States.IDLE) # Replace with function body.
