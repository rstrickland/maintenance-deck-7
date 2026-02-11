## EngineConsole
## The main engine restart console. Requires all puzzles solved and the engine key.
extends Interactable

func _ready() -> void:
	prompt_text = "Use Engine Console"
	super._ready()

func interact() -> void:
	if not active:
		return

	GameManager.record_attempt("engine_restart")

	var selected := InventoryManager.get_selected()

	# Check if player has the engine key selected
	if selected != "engine_key":
		if InventoryManager.has_item("engine_key"):
			_show_message("Select the Engine Key from your inventory first.")
		else:
			_show_message("The console requires an ignition key. I need to find it.")
		return

	# Check if all other puzzles are solved (everything except engine_restart)
	var unsolved: Array[String] = []
	for puzzle_id in GameManager.puzzle_states:
		if puzzle_id == "engine_restart":
			continue
		if not GameManager.is_puzzle_solved(puzzle_id):
			unsolved.append(puzzle_id)

	if unsolved.size() > 0:
		var systems_text := "Systems still needing repair: " + ", ".join(_format_puzzle_names(unsolved))
		_show_message(systems_text)
		return

	# All puzzles solved and key is selected - restart the engine!
	InventoryManager.remove_item("engine_key")
	InventoryManager.deselect_item()
	GameManager.solve_puzzle("engine_restart")

	# Visual feedback
	for child in get_children():
		if child is MeshInstance3D:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.2, 1.0, 0.4, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(0.3, 1.0, 0.5, 1.0)
			mat.emission_energy_multiplier = 1.0
			child.set_surface_override_material(0, mat)

	deactivate()

func _format_puzzle_names(ids: Array[String]) -> Array[String]:
	var names: Array[String] = []
	var name_map := {
		"flattered_door": "Door AI",
		"depressed_robot": "Robot Morale",
		"coffee_overlord": "Coffee Machine",
		"gravity_panel": "Gravity Panel",
		"pipe_reroute": "Coolant Pipes",
		"fuse_box": "Fuse Box",
		"convince_janitor_bot": "Janitor Bot",
		"password_riddle": "Password Terminal",
		"cafeteria_code": "Cafeteria Access",
	}
	for id in ids:
		names.append(name_map.get(id, id))
	return names

func _show_message(text: String) -> void:
	DialogueManager.register_dialogue("_engine_msg", {
		"start": {
			"speaker": "Engine Console",
			"text": text,
		}
	})
	DialogueManager.start_dialogue("_engine_msg")
