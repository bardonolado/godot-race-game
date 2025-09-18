extends VehicleBody3D

const MAX_STEER = 0.7
const STEER_SPEED = 2.5
const ENGINE_POWER = 300


func _ready():
	# Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	pass

func _process(delta):
	steering = move_toward(steering, Input.get_axis("ui_right", "ui_left") * MAX_STEER, delta * STEER_SPEED)
	engine_force = Input.get_axis("ui_down", "ui_up") * ENGINE_POWER
