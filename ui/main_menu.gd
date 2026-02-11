## MainMenu
## Title screen with Start Game and Quit buttons.
extends Control

@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()

func _on_start_pressed() -> void:
	print("[MainMenu] Start Game pressed")
	var err := get_tree().change_scene_to_file("res://scenes/rooms/CentralCorridor.tscn")
	if err != OK:
		push_error("[MainMenu] Failed to load CentralCorridor: error " + str(err))

func _on_quit_pressed() -> void:
	get_tree().quit()
