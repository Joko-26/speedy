extends CharacterBody3D

enum States {IDLE, SPRINTING, WALKING, JUMPING, FALLING, SWINGING, SLIDE, DASH, WALLJUMPING, WALLRUNNING}

@export_category("walk")
@export var SPEED : float
@export var SPRINT_SPEED : float
@export var FRICTION : float
@export var AIR_SPEED_FACTOR : float
@export var ACCELERATION : float

@export_category("dash")
@export var DASH_VELOCITY : float
@export var DASH_DURATION : float

@export_category("slide")
@export var SLIDE_DURATION = 20.0
@export var SLIDE_SPEED = 14.0
@export var SLIDE_FRICTION = 6.0
@export var CROUCH_HEIGHT = 1.0
@export var STAND_HEIGHT = 1.8

@export_category("swing")
@export var SWING_FORCE : float
@export var SWING_DAMPING : float
@export var MAX_SWING_DISTANCE : float

@export_category("jump")
@export var JUMP_VELOCITY : float
@export var MAX_JUMPS : int

@export_category("walljump")
@export var WALLJUMP_VELOCITY : float
@export var WALLFUMP_LOCK_TIMER : float

@export_category("wallrun")
@export var WALLRUN_GRAVITY : float
@export var TEND_VALUE : float
@export var TEND_SPEED : float

@export_category("camera-controller")
@export var MOUSE_SENSITIVITY : float 
@export var TILT_LOWER_LIMIT := deg_to_rad(-90.0)
@export var TILT_UPPER_LIMIT := deg_to_rad(90.0)
@export var CAMERA_CONTROLLER : Camera3D


@onready var rope = $Rope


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
var wall_jump_lock_timer := 0.0
var tended = false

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
		
	# wallrun
	if previous_state == States.WALLRUNNING:
		gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
		_tend_camera("normal")
		
	if  state == States.WALLRUNNING:
		gravity = WALLRUN_GRAVITY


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
func _draw_rope(start: Vector3, end: Vector3):
	var dist = self.global_position.distance_to(swing_point)
	rope.look_at(swing_point)
	rope.scale = Vector3(1, 1, -dist)

func _tend_camera(direction:String):
	print(state)
	if state == States.WALLRUNNING:
		print("l/r")
		var tween = create_tween()
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(func(): tended = true)
		if direction == "right":
			tween.tween_property(CAMERA_CONTROLLER, "rotation:z", TEND_VALUE, TEND_SPEED)
		elif direction == "left":
			tween.tween_property(CAMERA_CONTROLLER, "rotation:z", -TEND_VALUE, TEND_SPEED)
	if not state == States.WALLRUNNING and direction == "normal":
		print("normal")
		var tween = create_tween()
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(func(): tended = false)
		tween.tween_property(CAMERA_CONTROLLER, "rotation:z", 0, TEND_SPEED)
	

func _start_slide():
	_set_state(States.SLIDE)
	
	$CollisionShape3D.shape.height = CROUCH_HEIGHT
	$hitbox/CollisionShape3D.shape.height = CROUCH_HEIGHT
	
func _stop_slide():
	_set_state(States.IDLE)
	$CollisionShape3D.shape.height = STAND_HEIGHT
	$hitbox/CollisionShape3D.shape.height = STAND_HEIGHT
	
	var move_dir = Vector3(velocity.x, 0, velocity.z).normalized()
	velocity = move_dir * SLIDE_SPEED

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
	rope.visible = false
	

func _physics_process(delta):
	if wall_jump_lock_timer > 0.0:
		wall_jump_lock_timer -= delta
	
	var friction_force = velocity * FRICTION * delta
	velocity -= friction_force
	
	# Update camera movement based on mouse movement
	_update_camera(delta)
	
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if not state in [ States.DASH, States.SLIDE, States.WALLRUNNING ]:
			_set_state(States.IDLE)
	
	# sprinting
	if Input.is_action_pressed("sprint") and not state in [ States.SWINGING, States.SLIDE ]:
		_set_state(States.SPRINTING)
	elif Input.is_action_just_released("sprint") and not state in [ States.SWINGING, States.SLIDE ]:
		_set_state(States.WALKING)
		
		
	# Jumping
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			jump_count = 1
			velocity.y = jump
			_set_state(States.JUMPING)

		if not is_on_floor():
			if jump_count <= MAX_JUMPS:
				jump_count += 1
				velocity.y = jump
				_set_state(States.JUMPING)

	
	# sliding
	if Input.is_action_just_pressed("slide") and is_on_floor() and velocity.length() > 2.0:
		_start_slide()
		
	if state == States.SLIDE:
		var floor_normal = get_floor_normal()
		var slope_angle = rad_to_deg(acos(floor_normal.dot(Vector3.UP)))
		if slope_angle > -80.0:
			if slope_angle > 1.0:
				var slide_friction_force = velocity * SLIDE_FRICTION * delta
				velocity -= slide_friction_force * (slope_angle / 100)
			else:
				var slide_friction_force = velocity * SLIDE_FRICTION * delta
				velocity -= slide_friction_force
		
			if velocity.length() < SLIDE_DURATION:
				_stop_slide()
		else:
			_stop_slide()


	# swinging
	if Input.is_action_just_pressed("swing") :
		_shoot_web()
		
	if state == States.SWINGING:
		var to_hook = swing_point - global_position
		var distance = to_hook.length()

		if distance > 0:
			_draw_rope(self.global_position, swing_point)
			rope.visible = true
			
			var direction_to_hook = to_hook.normalized()

			# Simulate spring pull force toward swing point
			var force = direction_to_hook * SWING_FORCE

			# Optional damping (reduces jitter)
			var damping = -velocity.normalized() * SWING_DAMPING

			velocity += (force + damping) * delta
			
			if Input.is_action_just_pressed("jump"):
				jump_count = 0
				velocity.y = jump
				_set_state(States.JUMPING)
				
	else:
		rope.visible = false
	
	# Dash
	if Input.is_action_just_pressed("dash"):
		$dash.wait_time = DASH_DURATION
		$dash.start()
		_set_state(States.DASH)
		var direction = (transform.basis * Vector3(0.0, 0, -1.0)).normalized()
		velocity.x = direction.x * DASH_VELOCITY
		velocity.z = direction.z * DASH_VELOCITY
		
	# Wall
	if is_on_wall():
		# walljump
		if Input.is_action_just_pressed("jump"):
			_set_state(States.WALLJUMPING)
			velocity = get_wall_normal() * WALLJUMP_VELOCITY
			velocity.y += JUMP_VELOCITY * 1
		# wall run
		if Input.is_action_pressed("forward") and not is_on_floor():
			_set_state(States.WALLRUNNING)
		else:
			_set_state(States.IDLE)
			
	if state == States.WALLRUNNING:
		var normal = get_wall_normal()
		if normal.x > 0:
			_tend_camera("left")
		elif normal.x < 0:
			_tend_camera("right")
			
	if not state in [ States.DASH, States.SLIDE, States.SWINGING ]:
	# movement
		if is_on_floor():
			var input_dir = Input.get_vector("left", "right", "forward", "backward")
			var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
			
			if direction:
				var horizontal_velocity = Vector2(velocity.x, velocity.z)
				var target_velocity = Vector2(direction.x, direction.z) * speed

				horizontal_velocity = horizontal_velocity.move_toward(target_velocity, ACCELERATION * speed)

				velocity.x = horizontal_velocity.x
				velocity.z = horizontal_velocity.y
		else:
			var input_dir = Input.get_vector("left", "right", "forward", "backward")
			var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

			if direction:
				var horizontal_velocity = Vector2(velocity.x, velocity.z)
				var target_velocity = Vector2(direction.x, direction.z) * speed

				horizontal_velocity = horizontal_velocity.move_toward(target_velocity, ACCELERATION * speed)

				velocity.x = horizontal_velocity.x
				velocity.z = horizontal_velocity.y
		
	move_and_slide()


func _on_dash_timeout() -> void:
	if not state == States.SWINGING:
		_set_state(States.IDLE) # Replace with function body.
