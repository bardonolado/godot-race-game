extends RigidBody3D
class_name RaycastCar

@export var acceleration := 600.0
@export var max_speed := 20.0
@export var accel_curve: Curve
@export var precise_stable_acceleration := false
@export var disable_flip := true
@export var tire_turn_speed := 2.0
@export var tire_max_turn_degrees := 25

var wheels: Array[RaycastWheel]
var skid_marks: Array[GPUParticles3D]
var motor_input := 0
var hand_break := false
var is_slipping := false
var total_wheels := 0

func _ready() -> void:
	for child in get_children():
		if child is RayCast3D and "Wheel" in child.name:
			wheels.append(child)
			
		if child is Node3D and "SkidMarks" in child.name:
			for sub_child in child.get_children():
				skid_marks.append(sub_child)
				
	total_wheels = wheels.size()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("car_handbreak"):
		hand_break = true
		is_slipping = true
	elif event.is_action_released("car_handbreak"):
		hand_break = false
		
	if event.is_action_pressed("car_accelerate"):
		motor_input = 1
	elif event.is_action_released("car_accelerate"):
		motor_input = 0

	if event.is_action_pressed("car_reverse"):
		motor_input = -1
	elif event.is_action_released("car_reverse"):
		motor_input = 0
		
func _get_point_velocity(point: Vector3) -> Vector3:
	return linear_velocity + angular_velocity.cross(point - global_position)		
		
func _basic_steering_rotation(wheel: RaycastWheel, delta: float) -> void:
	if not wheel.is_steer:
		return
	
	var turn_input := Input.get_axis("car_right", "car_left") * tire_turn_speed
	
	if turn_input:
		wheel.rotation.y = clampf(wheel.rotation.y + turn_input * delta, deg_to_rad(-tire_max_turn_degrees), deg_to_rad(tire_max_turn_degrees))
	else:
		wheel.rotation.y = move_toward(wheel.rotation.y, 0, tire_turn_speed * delta)
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("car_jump"):
		set_physics_process(false)
		apply_central_impulse(Vector3.UP * 250)
		await get_tree().create_timer(0.3).timeout
		set_physics_process(true)

func _physics_process(delta: float) -> void:
	var id := 0
	var grounded := false
	for wheel in wheels:
		wheel.apply_wheel_physics(self)
		_basic_steering_rotation(wheel, delta)
		
		wheel.is_braking = Input.is_action_pressed("car_brake")
		
		skid_marks[id].global_position = wheel.get_collision_point() + Vector3.UP * 0.01
		skid_marks[id].look_at(skid_marks[id].global_position + global_basis.z)
		
		if not hand_break and wheel.grip_factor < 0.2:
			is_slipping = false
			skid_marks[id].emitting = false
		
		if hand_break and not skid_marks[id].emitting:
			skid_marks[id].emitting = true
		
		if wheel.is_colliding():
			grounded = true

		id += 1
		
	if disable_flip:
		if grounded:
			center_of_mass = Vector3.ZERO
		else:
			center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
			center_of_mass = Vector3.DOWN * 0.5
