## HintSystem (Autoload)
## Provides contextual hints after repeated failed attempts.
extends Node

signal hint_available(hint_text: String)

# Hints per puzzle, indexed by attempt count thresholds
var hints: Dictionary = {
	"flattered_door": [
		{"attempts": 3, "hint": "The door wants compliments. Maybe there's a device somewhere that generates them?"},
		{"attempts": 5, "hint": "Check the Storage Closet for a Compliment Generator."},
	],
	"depressed_robot": [
		{"attempts": 3, "hint": "The robot misses jazz music. Find a way to play some."},
		{"attempts": 5, "hint": "There's a music chip in the Cafeteria. Combine it with a speaker."},
	],
	"coffee_overlord": [
		{"attempts": 3, "hint": "The coffee machine runs on caffeine-fueled ego. What if you removed the caffeine?"},
		{"attempts": 5, "hint": "Find decaf coffee and swap it in."},
	],
	"engine_restart": [
		{"attempts": 2, "hint": "You need the Engine Key, a working fuse, and all other systems repaired."},
		{"attempts": 4, "hint": "Make sure all previous puzzles are solved before attempting the restart."},
	],
	"gravity_panel": [
		{"attempts": 3, "hint": "Use your wrench on the gravity panel."},
	],
	"pipe_reroute": [
		{"attempts": 3, "hint": "Find a replacement pipe segment to reroute the coolant."},
	],
	"fuse_box": [
		{"attempts": 2, "hint": "You need a replacement fuse. Check the Storage Closet."},
	],
	"convince_janitor_bot": [
		{"attempts": 3, "hint": "The Janitor Bot wants to see a janitor badge."},
		{"attempts": 5, "hint": "There's a janitor badge in the Broken Door Section."},
	],
	"password_riddle": [
		{"attempts": 3, "hint": "What has keys but no locks? Think about what you type on."},
	],
	"cafeteria_code": [
		{"attempts": 3, "hint": "Look at the daily specials board for suspicious numbers."},
		{"attempts": 5, "hint": "The code is 7734. On a calculator upside down, it spells something."},
	],
}

## Get a hint for the current puzzle based on attempt count
func get_hint(puzzle_id: String) -> String:
	var attempts := GameManager.get_attempts(puzzle_id)
	if not hints.has(puzzle_id):
		return "Keep exploring. The answer is somewhere on the deck."

	var puzzle_hints: Array = hints[puzzle_id]
	var best_hint := "Keep trying. Look around for clues."

	for hint_entry in puzzle_hints:
		if attempts >= hint_entry["attempts"]:
			best_hint = hint_entry["hint"]

	return best_hint

## Check and show hint for a puzzle
func check_hint(puzzle_id: String) -> void:
	var hint_text := get_hint(puzzle_id)
	hint_available.emit(hint_text)
