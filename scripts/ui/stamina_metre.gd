extends ProgressBar
@onready var player: Player = $"../../.."


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.value = remap(player.stamina, 0, player.player_stats.MAX_STAMINA, 0, 100)
