## Player Controller
## CharacterBody3D with WASD movement, gravity, and smooth rotation.
## Freezes during dialogue.
extends CharacterBody3D

const SPEED := 5.0
const ROTATION_SPEED := 10.0
var GRAVITY: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

@onready var head: Node3D = $Head
@onready var spring_arm: SpringArm3D = $Head/SpringArm3D
@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
	add_to_group("player")
	# Start ambient spaceship hum if not already playing
	if not AudioManager.ambient_player.playing:
		AudioManager.play_ship_ambient()

func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	# Freeze movement during dialogue
	if GameManager.get_flag("in_dialogue"):
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	# Get input direction
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")

	# Build movement direction relative to camera
	var cam_basis := spring_arm.global_transform.basis
	var forward := -cam_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := cam_basis.x
	right.y = 0.0
	right = right.normalized()

	var direction := (right * input_dir.x + forward * -input_dir.y).normalized()

	if direction.length() > 0.1:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		# Rotate mesh to face movement direction (not the body, to avoid swinging the camera)
		var target_angle := atan2(direction.x, direction.z)
		mesh.rotation.y = lerp_angle(mesh.rotation.y, target_angle, ROTATION_SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * delta * 8.0)

	move_and_slide()
