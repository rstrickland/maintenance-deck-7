## GameCompleteUI
## End screen shown when all systems are repaired.
extends Control

@onready var panel: PanelContainer = $PanelContainer
@onready var play_again_button: Button = $PanelContainer/MarginContainer/VBoxContainer/PlayAgainButton
@onready var quit_button: Button = $PanelContainer/MarginContainer/VBoxContainer/QuitButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	GameManager.game_completed.connect(_on_game_completed)
	play_again_button.pressed.connect(_on_play_again_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_game_completed() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_again_button.grab_focus()

func _on_play_again_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
