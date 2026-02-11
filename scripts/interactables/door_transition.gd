## DoorTransition
## A door that transitions the player to another room/scene.
class_name DoorTransition
extends Interactable

## The room ID (matches GameManager room_states key)
@export var room_id: String = ""
## The scene path to load
@export var target_scene: String = ""
## Spawn point name in the target scene
@export var spawn_point: String = "default"

func _ready() -> void:
	super._ready()
	if prompt_text == "Interact":
		prompt_text = "Enter"
	# Update active state based on room unlock
	_update_lock_state()
	GameManager.room_unlocked.connect(_on_room_unlocked)

func interact() -> void:
	if not GameManager.is_room_unlocked(room_id):
		_show_locked_message()
		return
	if target_scene != "":
		# Store spawn point for the target scene
		GameManager.set_flag("spawn_point", spawn_point)
		get_tree().change_scene_to_file(target_scene)

func _show_locked_message() -> void:
	DialogueManager.register_dialogue("_locked", {
		"start": {
			"speaker": "System",
			"text": "This area is locked. You need to find another way in.",
		}
	})
	DialogueManager.start_dialogue("_locked")

func _update_lock_state() -> void:
	active = GameManager.is_room_unlocked(room_id)

func _on_room_unlocked(unlocked_room: String) -> void:
	if unlocked_room == room_id:
		activate()
