## InventoryManager (Autoload)
## Manages the player's inventory: adding, removing, combining items.
extends Node

signal item_added(item_id: String)
signal item_removed(item_id: String)
signal item_selected(item_id: String)
signal item_deselected()
signal inventory_changed()

# All possible items in the game with their data
var item_database: Dictionary = {
	"compliment_generator": {
		"name": "Compliment Generator",
		"description": "A small device that generates elaborate compliments. Flattery at the push of a button!",
		"icon_color": Color(0.2, 0.8, 0.2, 1.0),
		"combinable_with": [],
	},
	"music_chip": {
		"name": "Jazz Music Chip",
		"description": "A data chip loaded with smooth jazz. Even robots can't resist.",
		"icon_color": Color(0.8, 0.2, 0.8, 1.0),
		"combinable_with": ["broken_speaker"],
	},
	"broken_speaker": {
		"name": "Broken Speaker",
		"description": "A small speaker. Looks like it needs a music source.",
		"icon_color": Color(0.5, 0.5, 0.5, 1.0),
		"combinable_with": ["music_chip"],
	},
	"working_speaker": {
		"name": "Jazz Speaker",
		"description": "A speaker playing smooth jazz. Robots love this stuff.",
		"icon_color": Color(0.8, 0.4, 0.8, 1.0),
		"combinable_with": [],
	},
	"decaf_packet": {
		"name": "Decaf Coffee Packet",
		"description": "Decaffeinated coffee grounds. The ultimate weapon against a megalomaniac coffee machine.",
		"icon_color": Color(0.6, 0.4, 0.2, 1.0),
		"combinable_with": [],
	},
	"fuse": {
		"name": "Replacement Fuse",
		"description": "A standard-issue ship fuse. Slightly singed but functional.",
		"icon_color": Color(1.0, 0.8, 0.0, 1.0),
		"combinable_with": [],
	},
	"access_card": {
		"name": "Access Card",
		"description": "A keycard with 'AUTHORIZED PERSONNEL' crossed out and 'WHOEVER' written in marker.",
		"icon_color": Color(0.2, 0.4, 0.9, 1.0),
		"combinable_with": [],
	},
	"wrench": {
		"name": "Multi-Wrench",
		"description": "Your trusty wrench. Not regulation, but it works on most things.",
		"icon_color": Color(0.7, 0.7, 0.7, 1.0),
		"combinable_with": [],
	},
	"pipe_segment": {
		"name": "Pipe Segment",
		"description": "A short section of coolant pipe. Could reroute something.",
		"icon_color": Color(0.3, 0.6, 0.7, 1.0),
		"combinable_with": [],
	},
	"janitor_badge": {
		"name": "Janitor Badge",
		"description": "A janitor's ID badge. Smells like cleaning fluid and regret.",
		"icon_color": Color(0.4, 0.7, 0.3, 1.0),
		"combinable_with": [],
	},
	"engine_key": {
		"name": "Engine Ignition Key",
		"description": "The key to restart the main engine. Heavy with responsibility.",
		"icon_color": Color(0.9, 0.3, 0.1, 1.0),
		"combinable_with": [],
	},
}

# Item combination recipes: sorted pair -> result item
var combinations: Dictionary = {
	"broken_speaker+music_chip": "working_speaker",
}

# Current inventory (list of item IDs)
var items: Array[String] = []

# Currently selected item for use/combine
var selected_item: String = ""

func _ready() -> void:
	pass

## Add an item to inventory
func add_item(item_id: String) -> void:
	if not items.has(item_id) and item_database.has(item_id):
		items.append(item_id)
		item_added.emit(item_id)
		inventory_changed.emit()
		print("[Inventory] Added: ", item_id)

## Remove an item from inventory
func remove_item(item_id: String) -> void:
	if items.has(item_id):
		items.erase(item_id)
		if selected_item == item_id:
			deselect_item()
		item_removed.emit(item_id)
		inventory_changed.emit()
		print("[Inventory] Removed: ", item_id)

## Check if player has an item
func has_item(item_id: String) -> bool:
	return items.has(item_id)

## Select an item for use
func select_item(item_id: String) -> void:
	if items.has(item_id):
		selected_item = item_id
		item_selected.emit(item_id)

## Deselect current item
func deselect_item() -> void:
	selected_item = ""
	item_deselected.emit()

## Get the currently selected item
func get_selected() -> String:
	return selected_item

## Try to combine two items, returns result item_id or empty string
func try_combine(item_a: String, item_b: String) -> String:
	var key_1 := item_a + "+" + item_b
	var key_2 := item_b + "+" + item_a
	var result := ""
	if combinations.has(key_1):
		result = combinations[key_1]
	elif combinations.has(key_2):
		result = combinations[key_2]
	if result != "":
		remove_item(item_a)
		remove_item(item_b)
		add_item(result)
		print("[Inventory] Combined ", item_a, " + ", item_b, " = ", result)
	return result

## Get item data from database
func get_item_data(item_id: String) -> Dictionary:
	return item_database.get(item_id, {})

## Get item display name
func get_item_name(item_id: String) -> String:
	var data := get_item_data(item_id)
	return data.get("name", item_id)

## Get number of items in inventory
func get_item_count() -> int:
	return items.size()
