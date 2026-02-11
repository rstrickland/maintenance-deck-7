## DialogueUI
## Bottom-screen dialogue panel with typewriter text, speaker portrait, and choices.
extends Control

@onready var panel: PanelContainer = $PanelContainer
@onready var portrait_rect: ColorRect = $PanelContainer/MarginContainer/HBoxContainer/PortraitRect
@onready var speaker_label: Label = $PanelContainer/MarginContainer/HBoxContainer/VBoxContainer/SpeakerLabel
@onready var text_label: RichTextLabel = $PanelContainer/MarginContainer/HBoxContainer/VBoxContainer/TextLabel
@onready var choices_container: VBoxContainer = $PanelContainer/MarginContainer/HBoxContainer/VBoxContainer/ChoicesContainer
@onready var advance_hint: Label = $PanelContainer/MarginContainer/HBoxContainer/VBoxContainer/AdvanceHint

var typewriter_speed: float = 30.0  # characters per second
var typewriter_timer: float = 0.0
var full_text: String = ""
var visible_chars: int = 0
var is_typing: bool = false
var has_choices: bool = false

func _ready() -> void:
	panel.visible = false
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_line.connect(_on_dialogue_line)
	DialogueManager.dialogue_choices.connect(_on_dialogue_choices)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)

func _process(delta: float) -> void:
	if is_typing:
		typewriter_timer += delta * typewriter_speed
		var target_chars := int(typewriter_timer)
		if target_chars > full_text.length():
			target_chars = full_text.length()
			is_typing = false
			advance_hint.visible = not has_choices
		if target_chars != visible_chars:
			visible_chars = target_chars
			text_label.visible_characters = visible_chars

func _input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed("interact") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if is_typing:
			# Skip typewriter, show full text
			is_typing = false
			visible_chars = full_text.length()
			text_label.visible_characters = visible_chars
			advance_hint.visible = not has_choices
			# Only consume event if no choices visible — let clicks reach buttons
			if not has_choices:
				get_viewport().set_input_as_handled()
		elif not has_choices:
			DialogueManager.advance()
			get_viewport().set_input_as_handled()

func _on_dialogue_started(_npc_id: String) -> void:
	panel.visible = true
	GameManager.set_flag("in_dialogue", true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_clear_choices()

func _on_dialogue_line(speaker: String, text: String, portrait_color: Color) -> void:
	speaker_label.text = speaker
	portrait_rect.color = portrait_color
	full_text = text
	text_label.text = text
	visible_chars = 0
	text_label.visible_characters = 0
	typewriter_timer = 0.0
	is_typing = true
	has_choices = false
	advance_hint.visible = false
	_clear_choices()

func _on_dialogue_choices(choices: Array) -> void:
	has_choices = true
	advance_hint.visible = false
	_clear_choices()
	for i in range(choices.size()):
		if i >= 4:
			break
		var btn := Button.new()
		btn.text = choices[i]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Style the choice button
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.15, 0.15, 0.2, 0.9)
		style.border_color = Color(0.3, 0.9, 0.7, 0.5)
		style.border_width_left = 2
		style.content_margin_left = 10
		style.content_margin_right = 10
		style.content_margin_top = 5
		style.content_margin_bottom = 5
		btn.add_theme_stylebox_override("normal", style)
		var style_hover := style.duplicate()
		style_hover.bg_color = Color(0.2, 0.25, 0.3, 0.9)
		style_hover.border_color = Color(0.3, 0.9, 0.7, 1.0)
		style_hover.border_width_left = 4
		btn.add_theme_stylebox_override("hover", style_hover)
		btn.add_theme_color_override("font_color", Color(0.3, 0.9, 0.7, 1.0))
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.pressed.connect(_on_choice_pressed.bind(i))
		choices_container.add_child(btn)

func _on_choice_pressed(index: int) -> void:
	has_choices = false
	_clear_choices()
	DialogueManager.select_choice(index)

func _on_dialogue_ended() -> void:
	panel.visible = false
	GameManager.set_flag("in_dialogue", false)
	# Keep cursor visible if inventory is open
	var inv_ui = get_node_or_null("../../InventoryUI")
	if inv_ui and inv_ui.get("is_expanded"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_clear_choices()

func _clear_choices() -> void:
	for child in choices_container.get_children():
		child.queue_free()
