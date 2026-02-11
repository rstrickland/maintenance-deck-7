## HUD
## Heads-up display: interaction prompt, objective, hints, progress counter.
extends Control

@onready var interaction_prompt: Label = $InteractionPrompt
@onready var objective_label: Label = $ObjectiveLabel
@onready var hint_panel: PanelContainer = $HintPanel
@onready var hint_label: Label = $HintPanel/MarginContainer/HintLabel
@onready var progress_label: Label = $ProgressLabel

var hint_timer: float = 0.0
var hint_fade_duration: float = 5.0
var hint_visible: bool = false

func _ready() -> void:
	interaction_prompt.visible = false
	hint_panel.visible = false
	GameManager.objective_updated.connect(_on_objective_updated)
	GameManager.puzzle_solved.connect(_on_puzzle_solved)
	HintSystem.hint_available.connect(_on_hint_available)
	# Set initial values
	objective_label.text = GameManager.current_objective
	_update_progress()

func _process(delta: float) -> void:
	# Update interaction prompt
	_update_interaction_prompt()
	# Handle hint fade
	if hint_visible:
		hint_timer -= delta
		if hint_timer <= 1.0:
			hint_panel.modulate.a = max(hint_timer, 0.0)
		if hint_timer <= 0.0:
			hint_visible = false
			hint_panel.visible = false
			hint_panel.modulate.a = 1.0

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("hint"):
		# Request hint for whatever the player is near
		var player := get_tree().get_first_node_in_group("player")
		if player and player.has_node("InteractionDetector"):
			var detector := player.get_node("InteractionDetector")
			if detector.has_method("get_current_interactable") and detector.get_current_interactable():
				var target = detector.get_current_interactable()
				if target.has_method("interact") and target.get("interactable_id") != null and target.interactable_id != "":
					HintSystem.check_hint(target.interactable_id)
					return
		# Generic hint if nothing specific
		HintSystem.hint_available.emit("Look around for items and try interacting with things.")

func _update_interaction_prompt() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_node("InteractionDetector"):
		var detector := player.get_node("InteractionDetector")
		if detector.has_method("get_current_interactable") and detector.get_current_interactable():
			var target = detector.get_current_interactable()
			if target.get("active") and target.has_method("get_prompt"):
				interaction_prompt.text = "Press E to " + target.get_prompt()
				interaction_prompt.visible = true
				return
	interaction_prompt.visible = false

func _on_objective_updated(text: String) -> void:
	objective_label.text = text

func _on_puzzle_solved(_puzzle_id: String) -> void:
	_update_progress()

func _on_hint_available(hint_text: String) -> void:
	hint_label.text = hint_text
	hint_panel.visible = true
	hint_panel.modulate.a = 1.0
	hint_visible = true
	hint_timer = hint_fade_duration

func _update_progress() -> void:
	var solved := GameManager.get_solved_count()
	var total := GameManager.get_total_puzzles()
	progress_label.text = str(solved) + "/" + str(total) + " Systems Repaired"
