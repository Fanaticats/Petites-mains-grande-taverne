extends CharacterBody3D

@export var speed: float = 0.5
@export var mouse_sensitivity: float = 0.003
@export var jump_velocity: float = 4.5

var head: Node3D
var pitch: float = 0.0

func _ready() -> void:
	head = $Head
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event) -> void:
	#Rotation caméra avec la souris
	if event is InputEventMouseMotion:
		#Rotation horizontale du corps
		rotate_y(-event.relative.x * mouse_sensitivity)
		#Rotation verticale de la tête
		pitch = clamp(pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-89), deg_to_rad(89))
		head.rotation.x = pitch
	elif event is InputEventKey and event.is_action_pressed("menu"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta: float) -> void:
	#Mouvement de la caméra pour les joueurs manette
	var input_camera_dir := Input.get_vector("camera_move_left", "camera_move_right", "camera_move_top", "camera_move_down")
	rotate_y(-input_camera_dir.x * 0.03)
	pitch = clamp(pitch - input_camera_dir.y * 0.03, deg_to_rad(-89), deg_to_rad(89))
	head.rotation.x = pitch
	
	#Mouvement de base
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	#Gravité et saut
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	
	move_and_slide()
