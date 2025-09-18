extends RigidBody3D

@export var engine_force: float = 120.0
@export var brake_force: float = 200.0
@export var max_steer_angle: float = 45.0     # degrees
@export var steer_speed: float = 90.0
@export var max_speed: float = 15.0
@export var drift_friction: float = 6.0       # higher = less sliding

var steer_angle: float = 0.0

func _physics_process(delta: float) -> void:
	var input_throttle = Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")
	var input_steer = Input.get_action_strength("ui_left") - Input.get_action_strength("ui_right")
	var input_brake = Input.is_action_pressed("x")

	var forward = -transform.basis.z
	var right = transform.basis.x

	# Apply engine force (only along forward vector)
	if linear_velocity.length() < max_speed:
		apply_central_force(forward * engine_force * input_throttle)

	# Apply braking
	if input_brake:
		var brake = -linear_velocity.normalized() * brake_force
		apply_central_force(brake)

	# Lateral friction: kill sideways velocity so it doesn't slide like a boat
	var sideways_speed = right.dot(linear_velocity)
	var lateral_impulse = -right * sideways_speed * drift_friction
	apply_central_impulse(lateral_impulse * delta)

	# Steering: smoothly interpolate steering angle
	var target_angle = input_steer * deg_to_rad(max_steer_angle)
	steer_angle = lerp(steer_angle, target_angle, steer_speed * delta)

	# Apply steering by directly rotating velocity vector (arcade-style)
	if linear_velocity.length() > 0.1:
		var rotation_amount = steer_angle * delta * (linear_velocity.length() / max_speed)
		# Rotate the velocity vector itself for crisp steering
		linear_velocity = linear_velocity.rotated(Vector3.UP, rotation_amount)
		# Rotate the car body visually to face velocity direction
		var basis = transform.basis
		basis = basis.rotated(Vector3.UP, rotation_amount)
		transform.basis = basis.orthonormalized()
