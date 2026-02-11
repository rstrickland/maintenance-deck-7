## GameManager (Autoload)
## Tracks overall game state, puzzle progress, room unlocks, and game flow.
extends Node

signal puzzle_solved(puzzle_id: String)
signal room_unlocked(room_id: String)
signal game_completed()
signal objective_updated(text: String)

# All puzzle IDs and their solved state
var puzzle_states: Dictionary = {
	# Inventory puzzles
	"flattered_door": false,
	"depressed_robot": false,
	"coffee_overlord": false,
	"engine_restart": false,
	# Environmental puzzles
	"gravity_panel": false,
	"pipe_reroute": false,
	"fuse_box": false,
	# Dialogue puzzles
	"convince_janitor_bot": false,
	"password_riddle": false,
	"cafeteria_code": false,
}

# Room unlock states
var room_states: Dictionary = {
	"central_corridor": true,  # Always unlocked (hub)
	"broken_door_section": true,  # Accessible from start
	"robot_maintenance_bay": false,
	"cafeteria": false,
	"life_support_room": false,
	"storage_closet": false,
	"engine_control_room": false,
}

# Current objective text
var current_objective: String = "Explore Maintenance Deck 7 and figure out what's going on."

# Tracks interaction attempts for hint system
var interaction_attempts: Dictionary = {}

# Flags for misc game state
var flags: Dictionary = {}

func _ready() -> void:
	pass

## Mark a puzzle as solved and emit signal
func solve_puzzle(puzzle_id: String) -> void:
	if puzzle_states.has(puzzle_id) and not puzzle_states[puzzle_id]:
		puzzle_states[puzzle_id] = true
		puzzle_solved.emit(puzzle_id)
		_check_unlocks(puzzle_id)
		print("[GameManager] Puzzle solved: ", puzzle_id)

## Check if a puzzle is solved
func is_puzzle_solved(puzzle_id: String) -> bool:
	return puzzle_states.get(puzzle_id, false)

## Unlock a room
func unlock_room(room_id: String) -> void:
	if room_states.has(room_id):
		room_states[room_id] = true
		room_unlocked.emit(room_id)
		print("[GameManager] Room unlocked: ", room_id)

## Check if a room is unlocked
func is_room_unlocked(room_id: String) -> bool:
	return room_states.get(room_id, false)

## Set a game flag
func set_flag(flag: String, value: Variant = true) -> void:
	flags[flag] = value

## Get a game flag
func get_flag(flag: String, default: Variant = false) -> Variant:
	return flags.get(flag, default)

## Update the current objective
func set_objective(text: String) -> void:
	current_objective = text
	objective_updated.emit(text)

## Track interaction attempts for hint system
func record_attempt(puzzle_id: String) -> int:
	if not interaction_attempts.has(puzzle_id):
		interaction_attempts[puzzle_id] = 0
	interaction_attempts[puzzle_id] += 1
	return interaction_attempts[puzzle_id]

func get_attempts(puzzle_id: String) -> int:
	return interaction_attempts.get(puzzle_id, 0)

## Check puzzle-triggered room unlocks
func _check_unlocks(puzzle_id: String) -> void:
	match puzzle_id:
		"flattered_door":
			unlock_room("robot_maintenance_bay")
			set_objective("Explore the Robot Maintenance Bay.")
		"convince_janitor_bot":
			unlock_room("cafeteria")
			set_objective("Head to the Cafeteria.")
		"cafeteria_code":
			unlock_room("storage_closet")
			set_objective("Check the Storage Closet for supplies.")
		"depressed_robot":
			unlock_room("life_support_room")
			set_objective("The robot fixed the wiring! Head to Life Support.")
		"coffee_overlord":
			unlock_room("engine_control_room")
			set_objective("Life support restored! Get to Engine Control.")
		"engine_restart":
			set_objective("You did it! Maintenance Deck 7 is back online!")
			game_completed.emit()

## Count solved puzzles
func get_solved_count() -> int:
	var count := 0
	for solved in puzzle_states.values():
		if solved:
			count += 1
	return count

## Get total puzzle count
func get_total_puzzles() -> int:
	return puzzle_states.size()

## Check if all puzzles are solved
func all_puzzles_solved() -> bool:
	for solved in puzzle_states.values():
		if not solved:
			return false
	return true
