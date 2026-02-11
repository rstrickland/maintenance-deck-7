## Interaction Detector
## Scans for nearby interactables by group + distance check each physics frame.
## Does NOT rely on Area3D physics overlap — just a simple range check.
extends Node3D

const INTERACT_RANGE := 3.0

var _current: Node3D = null

var _debug_done := false

func _ready() -> void:
	print("[InteractionDetector] Ready – range-based scanning")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if _current and not GameManager.get_flag("in_dialogue"):
			print("[InteractionDetector] Interacting with: ", _current.name)
			_current.interact()
		else:
			print("[InteractionDetector] E pressed but no target (_current=", _current, ")")

func _physics_process(_delta: float) -> void:
	if not _debug_done:
		_debug_done = true
		var group_nodes = get_tree().get_nodes_in_group("interactables")
		print("[InteractionDetector] Interactables in scene: ", group_nodes.size())
		for n in group_nodes:
			print("  - ", n.name, " at ", n.global_position)
	_update_nearest()

func _update_nearest() -> void:
	var nearest: Node3D = null
	var nearest_dist := INF

	for node in get_tree().get_nodes_in_group("interactables"):
		if not is_instance_valid(node):
			continue
		if not node.get("active"):
			continue
		var dist: float = global_position.distance_to(node.global_position)
		if dist < INTERACT_RANGE and dist < nearest_dist:
			nearest_dist = dist
			nearest = node

	if nearest != _current:
		if _current and is_instance_valid(_current) and _current.has_method("unhighlight"):
			_current.unhighlight()
		_current = nearest
		if _current and _current.has_method("highlight"):
			_current.highlight()

## Public accessor for HUD prompt display
func get_current_interactable():
	return _current
