extends Camera3D

@export var target_path: NodePath
@export var height: float = 20.0          # how high above the player
@export var distance: float = 0.0         # optional, if you want a tilted view
@export var follow_speed: float = 8.0     # smooth follow

var target: Node3D

func _ready():
	target = get_node(target_path)

func _process(delta):
	if not target:
		return

	# Get target position
	var target_pos = target.global_transform.origin

	# Position the camera above the target
	var desired_pos = target_pos + Vector3(0, height, distance)

	# Smooth follow
	global_transform.origin = global_transform.origin.lerp(desired_pos, follow_speed * delta)

	# Always look straight down for top-down perspective
	look_at(target_pos, Vector3.FORWARD)  # Up vector stays forward so camera points down
