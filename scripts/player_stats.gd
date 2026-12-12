extends Resource

class_name PlayerStats

@export_category("stats")
@export var MAX_STAMINA = 200.0
@export var STAMINA_RECOVERY = 1
@export var STAMINA_RECOVERY_SPEED = 10.0

@export_category("walk")
@export var SPEED = 100.0
@export var SPRINT_SPEED = 120.0
@export var FRICTION = 0.6
@export var AIR_SPEED_FACTOR = 0.1
@export var ACCELERATION = 0.01

@export_category("dash")
@export var DASH_VELOCITY = 70.0
@export var DASH_DURATION = 15.0
@export var DASH_STAMINA = 25.0

@export_category("slide")
@export var SLIDE_DURATION = 15.0
@export var SLIDE_SPEED = 14.0
@export var SLIDE_FRICTION = 1.0
@export var CROUCH_HEIGHT = 1.0
@export var STAND_HEIGHT = 1.8
@export var CAMERA_CROUCH_HEIGHT = -0.5
@export var CAMERA_STAND_HEIGHT = 0.0
@export var CAMERA_MOVE_TIME = 1.0

@export_category("swing")
@export var SWING_FORCE = 40.0
@export var SWING_DAMPING = 0.0
@export var MAX_SWING_DISTANCE = 500.0

@export_category("jump")
@export var JUMP_VELOCITY = 20.0
@export var MAX_JUMPS = 3

@export_category("walljump")
@export var WALLJUMP_VELOCITY = 10.0
@export var WALLFUMP_LOCK_TIMER = 5.0

@export_category("wallrun")
@export var WALLRUN_GRAVITY = 10.0
@export var TEND_VALUE = 30.0
@export var TEND_SPEED = 1.0
<<<<<<< HEAD
@export var WALLRUN_FORCE = 10.0
=======
@export var WALLJUMP_STAMINA = 30.0
>>>>>>> ea6e94e11566e1cc2ab7557cc2379c7ccc35eb50

@export_category("camera-controller")
@export var MOUSE_SENSITIVITY = 0.5
@export var TILT_LOWER_LIMIT := deg_to_rad(-90.0)
@export var TILT_UPPER_LIMIT := deg_to_rad(90.0)
