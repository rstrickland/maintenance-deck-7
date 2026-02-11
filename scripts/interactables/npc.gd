## NPC
## A character that can be talked to, triggering dialogue.
class_name NPC
extends Interactable

## The NPC's dialogue ID (matches key in DialogueManager)
@export var npc_id: String = ""
## Starting dialogue node (can change based on state)
@export var start_node: String = "start"
## The NPC's display color for their mesh
@export var npc_color: Color = Color(0.5, 0.5, 0.8, 1.0)
## Associated puzzle ID for hint tracking
@export var puzzle_id: String = ""

func _ready() -> void:
	super._ready()
	if prompt_text == "Interact":
		prompt_text = "Talk"

func interact() -> void:
	if not active:
		return
	if puzzle_id != "":
		GameManager.record_attempt(puzzle_id)
	DialogueManager.start_dialogue(npc_id, start_node)
	super.interact()
