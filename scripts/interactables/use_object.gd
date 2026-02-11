## UseObject
## An object in the world that can be used, optionally requiring a specific item.
class_name UseObject
extends Interactable

## Item required to use this object (empty = no item needed)
@export var required_item: String = ""
## Puzzle ID this object is associated with
@export var puzzle_id: String = ""
## Message shown when used without the required item
@export var fail_message: String = "That doesn't work."
## Message shown on successful use
@export var success_message: String = "Done!"
## Whether to consume the required item on use
@export var consume_item: bool = true

signal used_successfully()
signal used_failed()

func _ready() -> void:
	super._ready()

func interact() -> void:
	if not active:
		return

	# Track attempts for hint system
	if puzzle_id != "":
		GameManager.record_attempt(puzzle_id)

	# If requires an item, check inventory
	if required_item != "":
		var selected := InventoryManager.get_selected()
		if selected == required_item:
			_on_success()
		elif InventoryManager.has_item(required_item) and selected == "":
			# Show hint to select item first
			_show_message("Try selecting the right item from your inventory first.")
			used_failed.emit()
		else:
			_show_message(fail_message)
			used_failed.emit()
	else:
		_on_success()

func _on_success() -> void:
	if required_item != "" and consume_item:
		InventoryManager.remove_item(required_item)
	InventoryManager.deselect_item()

	if puzzle_id != "":
		GameManager.solve_puzzle(puzzle_id)

	AudioManager.play_success()
	_show_message(success_message)
	used_successfully.emit()

func _show_message(text: String) -> void:
	# Use dialogue system to show a simple message
	DialogueManager.register_dialogue("_temp_msg", {
		"start": {
			"speaker": "System",
			"text": text,
		}
	})
	DialogueManager.start_dialogue("_temp_msg")
