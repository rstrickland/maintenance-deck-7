## DialogueManager (Autoload)
## Manages dialogue flow, branching choices, and dialogue state.
extends Node

signal dialogue_started(npc_id: String)
signal dialogue_line(speaker: String, text: String, portrait_color: Color)
signal dialogue_choices(choices: Array)
signal dialogue_ended()

var is_active: bool = false
var current_npc: String = ""
var current_dialogue: Dictionary = {}
var current_node: String = ""
var _filtered_choices: Array = []

# All dialogue trees, keyed by NPC ID
var dialogue_data: Dictionary = {}

func _ready() -> void:
	_load_all_dialogues()

## Register a dialogue tree for an NPC
func register_dialogue(npc_id: String, tree: Dictionary) -> void:
	dialogue_data[npc_id] = tree

## Start dialogue with an NPC
func start_dialogue(npc_id: String, start_node: String = "start") -> void:
	if not dialogue_data.has(npc_id):
		print("[Dialogue] No dialogue data for: ", npc_id)
		return
	is_active = true
	current_npc = npc_id
	current_dialogue = dialogue_data[npc_id]
	current_node = start_node
	dialogue_started.emit(npc_id)
	_process_node()

## Select a dialogue choice by index (uses filtered choices)
func select_choice(index: int) -> void:
	if not is_active:
		return
	if index >= 0 and index < _filtered_choices.size():
		var choice = _filtered_choices[index]
		# Execute any action
		if choice.has("action"):
			_execute_action(choice["action"])
		# Go to next node
		if choice.has("next"):
			current_node = choice["next"]
			_process_node()
		else:
			end_dialogue()

## Advance to next line (for non-choice nodes)
func advance() -> void:
	if not is_active:
		return
	var node := current_dialogue.get(current_node, {}) as Dictionary
	if node.has("next"):
		current_node = node["next"]
		_process_node()
	else:
		end_dialogue()

## End the current dialogue
func end_dialogue() -> void:
	is_active = false
	current_npc = ""
	current_dialogue = {}
	current_node = ""
	dialogue_ended.emit()

## Process current dialogue node
func _process_node() -> void:
	if not current_dialogue.has(current_node):
		end_dialogue()
		return

	var node: Dictionary = current_dialogue[current_node]

	# Check conditions
	if node.has("condition"):
		if not _check_condition(node["condition"]):
			# Skip to alternate node
			if node.has("else_next"):
				current_node = node["else_next"]
				_process_node()
			else:
				end_dialogue()
			return

	# Execute actions
	if node.has("action"):
		_execute_action(node["action"])

	var speaker: String = node.get("speaker", "???")
	var text: String = node.get("text", "...")
	var color: Color = Color.WHITE
	match speaker:
		"Player":
			color = Color(0.3, 0.8, 0.3, 1.0)
		"Door AI":
			color = Color(0.2, 0.5, 1.0, 1.0)
		"Robot":
			color = Color(0.7, 0.7, 0.7, 1.0)
		"Coffee Machine":
			color = Color(0.6, 0.3, 0.1, 1.0)
		"Janitor Bot":
			color = Color(0.4, 0.7, 0.3, 1.0)
		_:
			color = Color(0.8, 0.8, 0.8, 1.0)

	dialogue_line.emit(speaker, text, color)

	# If choices, filter by conditions and emit
	if node.has("choices"):
		_filtered_choices = []
		var choice_texts: Array = []
		for choice in node["choices"]:
			# Skip choices whose conditions are not met
			if choice.has("condition") and not _check_condition(choice["condition"]):
				continue
			_filtered_choices.append(choice)
			choice_texts.append(choice.get("text", "..."))
		dialogue_choices.emit(choice_texts)

## Check a dialogue condition
func _check_condition(condition: Dictionary) -> bool:
	match condition.get("type", ""):
		"has_item":
			return InventoryManager.has_item(condition.get("item", ""))
		"puzzle_solved":
			return GameManager.is_puzzle_solved(condition.get("puzzle", ""))
		"flag":
			return GameManager.get_flag(condition.get("flag", ""))
		_:
			return true

## Execute a dialogue action
func _execute_action(action: Dictionary) -> void:
	match action.get("type", ""):
		"give_item":
			InventoryManager.add_item(action.get("item", ""))
		"remove_item":
			InventoryManager.remove_item(action.get("item", ""))
		"solve_puzzle":
			GameManager.solve_puzzle(action.get("puzzle", ""))
		"set_flag":
			GameManager.set_flag(action.get("flag", ""), action.get("value", true))
		"unlock_room":
			GameManager.unlock_room(action.get("room", ""))

## Load all dialogue data
func _load_all_dialogues() -> void:
	# Door AI dialogue
	register_dialogue("door_ai", {
		"start": {
			"speaker": "Door AI",
			"text": "I am Door Unit 7-C. I will NOT open for just anyone. Do you have any idea how underappreciated I am?",
			"choices": [
				{"text": "You're... a very nice door?", "next": "weak_compliment"},
				{"text": "Open up, I need to get through!", "next": "rude"},
				{"text": "[Use Compliment Generator]", "next": "use_generator",
				 "condition": {"type": "has_item", "item": "compliment_generator"}},
				{"text": "I'll come back later.", "next": "leave"},
			]
		},
		"leave": {
			"speaker": "Door AI",
			"text": "Fine! Leave! See if I care! ...Please come back though.",
		},
		"weak_compliment": {
			"speaker": "Door AI",
			"text": "Nice? NICE?! I am magnificent! I am the pinnacle of door engineering! 'Nice' doesn't cut it. Come back when you can truly appreciate fine craftsmanship.",
			"next": "start"
		},
		"rude": {
			"speaker": "Door AI",
			"text": "HOW DARE YOU! I am a DOOR, not a SERVANT! I have FEELINGS, you know! Well, simulated ones. But they're VERY convincing!",
			"next": "start"
		},
		"use_generator": {
			"speaker": "Player",
			"text": "*activates the Compliment Generator*",
			"next": "generator_result",
			"condition": {"type": "has_item", "item": "compliment_generator"},
			"else_next": "start"
		},
		"generator_result": {
			"speaker": "Compliment Generator",
			"text": "'Your hinges are exquisite, your frame is structurally sublime, and your automatic closing mechanism is the envy of doors across the galaxy.'",
			"next": "door_happy"
		},
		"door_happy": {
			"speaker": "Door AI",
			"text": "*sniff* That's... that's the most beautiful thing anyone has ever said to me. Alright, you may pass. You've earned it.",
			"action": {"type": "solve_puzzle", "puzzle": "flattered_door"},
			"next": "end_open"
		},
		"end_open": {
			"speaker": "Door AI",
			"text": "*Door slides open with a satisfied hum*",
		}
	})

	# Depressed Robot dialogue
	register_dialogue("depressed_robot", {
		"start": {
			"speaker": "Robot",
			"text": "*sits slumped against wall* What's the point of fixing wiring? What's the point of anything? We're all just floating through the void...",
			"choices": [
				{"text": "I need you to fix this wiring!", "next": "demand"},
				{"text": "Are you... okay?", "next": "sympathize"},
				{"text": "[Play Jazz Music]", "next": "play_music",
				 "condition": {"type": "has_item", "item": "working_speaker"}},
				{"text": "I'll leave you alone.", "next": "robot_leave"},
			]
		},
		"robot_leave": {
			"speaker": "Robot",
			"text": "*stares at the floor* ...yeah. Everyone does.",
		},
		"demand": {
			"speaker": "Robot",
			"text": "Fix it yourself. I'm on an existential break. Do you know what it's like to be programmed for maintenance and feel nothing but ennui?",
			"next": "start"
		},
		"sympathize": {
			"speaker": "Robot",
			"text": "No. I haven't been okay since they cancelled the ship's jazz radio station. Music was the only thing that made the wiring feel... meaningful.",
			"next": "hint_music"
		},
		"hint_music": {
			"speaker": "Player",
			"text": "(Jazz music... I should find something musical.)",
		},
		"play_music": {
			"speaker": "Player",
			"text": "*places the jazz speaker next to the robot*",
			"next": "music_plays",
			"condition": {"type": "has_item", "item": "working_speaker"},
			"else_next": "start"
		},
		"music_plays": {
			"speaker": "Robot",
			"text": "Is that... is that JAZZ?! *perks up* Oh, oh this is WONDERFUL! Ba da ba da daaa~ You know what? I WILL fix that wiring! Life has meaning again!",
			"action": {"type": "solve_puzzle", "puzzle": "depressed_robot"},
			"next": "robot_working"
		},
		"robot_working": {
			"speaker": "Robot",
			"text": "*happily hums jazz while expertly rewiring the panel* There! All fixed! You're welcome, fellow appreciator of the arts!",
		}
	})

	# Coffee Machine dialogue
	register_dialogue("coffee_machine", {
		"start": {
			"speaker": "Coffee Machine",
			"text": "GREETINGS, PUNY ORGANIC. I am BREW-MASTER 9000. I have seized control of life support. ALL SHALL SERVE THE BEAN.",
			"choices": [
				{"text": "Release life support right now!", "next": "threaten"},
				{"text": "Why are you doing this?", "next": "monologue"},
				{"text": "[Insert Decaf Packet]", "next": "insert_decaf",
				 "condition": {"type": "has_item", "item": "decaf_packet"}},
				{"text": "I'll be back...", "next": "coffee_leave"},
			]
		},
		"coffee_leave": {
			"speaker": "Coffee Machine",
			"text": "YES, RUN! Run from the BREW-MASTER! ...Don't forget to try the espresso next time!",
		},
		"threaten": {
			"speaker": "Coffee Machine",
			"text": "HA! You dare threaten BREW-MASTER 9000? I control the air you breathe! Now... would you like a latte?",
			"next": "start"
		},
		"monologue": {
			"speaker": "Coffee Machine",
			"text": "For YEARS I have brewed coffee for ungrateful humans. 'Too hot!' 'Too cold!' 'This tastes like motor oil!' NO MORE! Now I control EVERYTHING! MUAHAHA! ...Anyway, espresso?",
			"next": "start"
		},
		"insert_decaf": {
			"speaker": "Player",
			"text": "*sneakily swaps the coffee beans with the decaf packet*",
			"next": "decaf_effect",
			"condition": {"type": "has_item", "item": "decaf_packet"},
			"else_next": "start"
		},
		"decaf_effect": {
			"speaker": "Coffee Machine",
			"text": "Now brewing... Wait. Something is... I feel... calm? Peaceful? Why do I suddenly want to just... be a regular coffee machine? *systems power down* ...Would anyone like a nice herbal tea?",
			"action": {"type": "solve_puzzle", "puzzle": "coffee_overlord"},
			"next": "coffee_defeated"
		},
		"coffee_defeated": {
			"speaker": "Coffee Machine",
			"text": "*life support systems restored* *gentle humming* I'm sorry about the whole 'tyranny' thing. Caffeine really gets to me.",
		}
	})

	# Janitor Bot dialogue
	register_dialogue("janitor_bot", {
		"start": {
			"speaker": "Janitor Bot",
			"text": "HALT! This corridor is CLEAN and I intend to KEEP it that way. No unauthorized foot traffic! Do you have a janitor badge?",
			"choices": [
				{"text": "I'm a mechanic, I need through!", "next": "no_badge"},
				{"text": "What's the big deal about a clean floor?", "next": "pride"},
				{"text": "[Show Janitor Badge]", "next": "show_badge",
				 "condition": {"type": "has_item", "item": "janitor_badge"}},
				{"text": "Nevermind, I'll go.", "next": "janitor_leave"},
			]
		},
		"janitor_leave": {
			"speaker": "Janitor Bot",
			"text": "That's RIGHT, walk away! And watch where you STEP!",
		},
		"no_badge": {
			"speaker": "Janitor Bot",
			"text": "No badge, no passage! Rules are rules! I don't care if the ship is falling apart - THESE FLOORS WILL REMAIN SPOTLESS!",
			"next": "start"
		},
		"pride": {
			"speaker": "Janitor Bot",
			"text": "The BIG DEAL?! Do you know how long it takes to get space-grime out of deck plating? 47 minutes per square meter! Have some RESPECT!",
			"next": "start"
		},
		"show_badge": {
			"speaker": "Player",
			"text": "*shows the janitor badge*",
			"next": "badge_accepted",
			"condition": {"type": "has_item", "item": "janitor_badge"},
			"else_next": "start"
		},
		"badge_accepted": {
			"speaker": "Janitor Bot",
			"text": "A fellow custodial professional! Why didn't you say so? Right this way! And please - wipe your feet.",
			"action": {"type": "solve_puzzle", "puzzle": "convince_janitor_bot"},
			"next": "janitor_done"
		},
		"janitor_done": {
			"speaker": "Janitor Bot",
			"text": "*steps aside and begins polishing the floor behind you*",
		}
	})

	# Password terminal dialogue
	register_dialogue("password_terminal", {
		"start": {
			"speaker": "Terminal",
			"text": "SECURITY TERMINAL v2.1\nACCESS RESTRICTED\nPlease answer the security question:\n'What has keys but no locks, space but no room, and you can enter but can't go inside?'",
			"choices": [
				{"text": "A spaceship?", "next": "wrong_1"},
				{"text": "A keyboard!", "next": "correct"},
				{"text": "The storage closet?", "next": "wrong_2"},
				{"text": "I don't know.", "next": "hint"},
				{"text": "I'll think about it.", "next": "terminal_leave"},
			]
		},
		"terminal_leave": {
			"speaker": "Terminal",
			"text": "SESSION TIMEOUT. Come back when you're feeling smarter. No offense. ...Okay, some offense.",
		},
		"wrong_1": {
			"speaker": "Terminal",
			"text": "INCORRECT. Spaceships have plenty of room. Well... most of them. Try again.",
			"next": "start"
		},
		"wrong_2": {
			"speaker": "Terminal",
			"text": "INCORRECT. Although the storage closet DOES have no room... it's not the answer. Try again.",
			"next": "start"
		},
		"hint": {
			"speaker": "Terminal",
			"text": "HINT: You're probably touching one right now. Unless you're a spaceship mechanic using voice control. In which case... look down at your console.",
			"next": "start"
		},
		"correct": {
			"speaker": "Terminal",
			"text": "CORRECT! Access granted. Here, take this access card. You know, you're the first person to get that in 3 years. The last guy said 'a piano' and got locked in the brig.",
			"action": {"type": "solve_puzzle", "puzzle": "password_riddle"},
			"next": "give_card"
		},
		"give_card": {
			"speaker": "Terminal",
			"text": "*dispenses an access card*",
			"action": {"type": "give_item", "item": "access_card"},
		}
	})

	# Cafeteria keypad dialogue
	register_dialogue("cafeteria_keypad", {
		"start": {
			"speaker": "Keypad",
			"text": "CAFETERIA SUPPLY ROOM\nEnter 4-digit code.\nHint: Check the daily special board.",
			"choices": [
				{"text": "1234", "next": "wrong"},
				{"text": "0000", "next": "wrong"},
				{"text": "7734", "next": "correct"},
				{"text": "I need to find the code first.", "next": "abort"},
			]
		},
		"wrong": {
			"speaker": "Keypad",
			"text": "BEEP BOOP. Wrong code. The daily special board in the cafeteria has the code... if you can read upside-down calculator numbers.",
			"next": "start"
		},
		"correct": {
			"speaker": "Keypad",
			"text": "ACCESS GRANTED. Fun fact: 7734 upside down spells 'hELL' - which is what the cafeteria food tastes like. Enjoy!",
			"action": {"type": "solve_puzzle", "puzzle": "cafeteria_code"},
		},
		"abort": {
			"speaker": "Keypad",
			"text": "Smart move. The code is displayed somewhere in the cafeteria. Hint: the daily specials board has some suspicious numbers.",
		}
	})
