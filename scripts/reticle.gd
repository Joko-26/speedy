extends CenterContainer


@export_category("Circle")
@export var CIRCLE_THICKNESS := 1.0

@export_category("lines")
@export var LINE_LENGHT := 10.0
@export var LINE_THICKNESS := 1.0
@export var LINE_START := 5.0

@export_category("Dot")
@export var  DOT_RADIUS := 1.0
@export var DOT_COLOR:= Color.WHITE


@onready var PLAYER = $"../.."
@onready var CAMERA_CONTROLLER = $"../../cameraController/Camera3D"

var circle_color := Color.RED 

func _check_swing():
	var space = PLAYER.get_world_3d().direct_space_state
	var from = CAMERA_CONTROLLER.global_position
	var to = from + CAMERA_CONTROLLER.global_transform.basis.z * -PLAYER.player_stats.MAX_SWING_DISTANCE
	
	# create ray
	var params = PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = to
	params.exclude = [self]
	var result = space.intersect_ray(params)

	# check if swinging is possible
	if result and result.position.distance_to(PLAYER.global_position) <= PLAYER.player_stats.MAX_SWING_DISTANCE:
		circle_color = Color.GREEN
	else:
		circle_color = Color.RED 

func _ready() -> void:
	queue_redraw()

func _process(delta: float) -> void:
	_check_swing()
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(0, 0), DOT_RADIUS, DOT_COLOR)
	
	draw_line(Vector2(0, -LINE_START), Vector2(0, -LINE_START - LINE_LENGHT), DOT_COLOR, LINE_THICKNESS)
	draw_line(Vector2(0, LINE_START), Vector2(0, LINE_START + LINE_LENGHT), DOT_COLOR, LINE_THICKNESS)
	draw_line(Vector2(-LINE_START, 0), Vector2(-LINE_START - LINE_LENGHT, 0), DOT_COLOR, LINE_THICKNESS)
	draw_line(Vector2(LINE_START, 0), Vector2(LINE_START + LINE_LENGHT, 0), DOT_COLOR, LINE_THICKNESS)
	
	draw_arc(Vector2(0, 0), (LINE_LENGHT + LINE_START * 2 + CIRCLE_THICKNESS), 0.0, 360.0, 500, circle_color, CIRCLE_THICKNESS)
