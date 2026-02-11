## Player Camera
## Third-person camera on a SpringArm3D. Right-click drag to orbit.
extends Camera3D

const MOUSE_SENSITIVITY := 0.004
const PITCH_MIN := deg_to_rad(-30.0)
const PITCH_MAX := deg_to_rad(60.0)

@onready var spring_arm: SpringArm3D = get_parent()

var _yaw := 0.0
var _pitch := deg_to_rad(15.0)
var _dragging := false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_apply_rotation()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_dragging = event.pressed
	if event is InputEventMouseMotion and _dragging:
		_yaw -= event.relative.x * MOUSE_SENSITIVITY
		_pitch -= event.relative.y * MOUSE_SENSITIVITY
		_pitch = clamp(_pitch, PITCH_MIN, PITCH_MAX)
		_apply_rotation()

func _apply_rotation() -> void:
	spring_arm.rotation = Vector3(_pitch, _yaw, 0.0)
