## PauseMenu
## Toggled with Escape. Pauses the game and shows resume/quit options.
extends Control

@onready var panel: PanelContainer = $PanelContainer
@onready var resume_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ResumeButton
@onready var quit_button: Button = $PanelContainer/MarginContainer/VBoxContainer/QuitButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(_on_resume_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if visible:
			_unpause()
		else:
			_pause()
		get_viewport().set_input_as_handled()

func _pause() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	resume_button.grab_focus()

func _unpause() -> void:
	visible = false
	get_tree().paused = false
	# Keep cursor visible if dialogue or inventory is open
	var inv_ui = get_node_or_null("../InventoryUI")
	if GameManager.get_flag("in_dialogue") or (inv_ui and inv_ui.get("is_expanded")):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_resume_pressed() -> void:
	_unpause()

func _on_quit_pressed() -> void:
	_unpause()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
