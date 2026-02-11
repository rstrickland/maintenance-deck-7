## InventoryUI
## Horizontal inventory bar at bottom of screen.
## Shows items as colored buttons, supports select, deselect, and combine.
extends Control

@onready var panel: PanelContainer = $PanelContainer
@onready var item_container: HBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/ItemContainer
@onready var description_label: Label = $PanelContainer/MarginContainer/VBoxContainer/DescriptionLabel

var is_expanded: bool = true

func _ready() -> void:
	InventoryManager.inventory_changed.connect(_refresh)
	InventoryManager.item_selected.connect(_on_item_selected)
	InventoryManager.item_deselected.connect(_on_item_deselected)
	_refresh()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		is_expanded = not is_expanded
		panel.visible = is_expanded
		if is_expanded:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif not GameManager.get_flag("in_dialogue"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _refresh() -> void:
	# Clear existing buttons
	for child in item_container.get_children():
		child.queue_free()
	description_label.text = ""

	for item_id in InventoryManager.items:
		var data := InventoryManager.get_item_data(item_id)
		if data.is_empty():
			continue

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(80, 80)
		btn.tooltip_text = data.get("description", "")

		# Colored rectangle via a StyleBoxFlat
		var style := StyleBoxFlat.new()
		style.bg_color = data.get("icon_color", Color.WHITE)
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_left = 4
		style.corner_radius_bottom_right = 4
		style.content_margin_left = 4
		style.content_margin_right = 4
		style.content_margin_top = 4
		style.content_margin_bottom = 4
		btn.add_theme_stylebox_override("normal", style)

		# Selected highlight
		var style_sel := style.duplicate()
		style_sel.border_color = Color(0.3, 0.9, 0.7, 1.0)
		style_sel.border_width_left = 3
		style_sel.border_width_right = 3
		style_sel.border_width_top = 3
		style_sel.border_width_bottom = 3
		btn.add_theme_stylebox_override("focus", style_sel)

		# Hover style
		var style_hover := style.duplicate()
		style_hover.bg_color = data.get("icon_color", Color.WHITE).lightened(0.2)
		btn.add_theme_stylebox_override("hover", style_hover)

		# Pressed style
		btn.add_theme_stylebox_override("pressed", style_sel)

		btn.text = data.get("name", item_id)
		btn.add_theme_font_size_override("font_size", 10)
		btn.add_theme_color_override("font_color", Color.WHITE)

		# Store item_id as metadata
		btn.set_meta("item_id", item_id)

		btn.gui_input.connect(_on_item_gui_input.bind(item_id))
		btn.mouse_entered.connect(_on_item_hover.bind(item_id))
		btn.mouse_exited.connect(_on_item_hover_exit)

		item_container.add_child(btn)

	# Update visual selection state
	_update_selection_visuals()

func _on_item_gui_input(event: InputEvent, item_id: String) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if InventoryManager.selected_item == item_id:
				InventoryManager.deselect_item()
			elif InventoryManager.selected_item != "" and InventoryManager.selected_item != item_id:
				# Try combining with selected item first
				var result := InventoryManager.try_combine(InventoryManager.selected_item, item_id)
				if result == "":
					# Not combinable, just select the new item
					InventoryManager.select_item(item_id)
			else:
				InventoryManager.select_item(item_id)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			# Right click: also try combine with selected item
			if InventoryManager.selected_item != "" and InventoryManager.selected_item != item_id:
				InventoryManager.try_combine(InventoryManager.selected_item, item_id)

func _on_item_hover(item_id: String) -> void:
	var data := InventoryManager.get_item_data(item_id)
	var desc: String = data.get("description", "")
	if InventoryManager.selected_item != "" and InventoryManager.selected_item != item_id:
		var combinable: Array = data.get("combinable_with", [])
		if combinable.has(InventoryManager.selected_item):
			desc = "[COMBINE] " + desc
	description_label.text = desc

func _on_item_hover_exit() -> void:
	description_label.text = ""

func _on_item_selected(_item_id: String) -> void:
	_update_selection_visuals()

func _on_item_deselected() -> void:
	_update_selection_visuals()

func _update_selection_visuals() -> void:
	for btn in item_container.get_children():
		if not btn is Button:
			continue
		var item_id: String = btn.get_meta("item_id", "")
		if item_id == InventoryManager.selected_item:
			btn.add_theme_stylebox_override("normal", btn.get_theme_stylebox("pressed"))
		else:
			# Restore original style
			var data := InventoryManager.get_item_data(item_id)
			var style := StyleBoxFlat.new()
			style.bg_color = data.get("icon_color", Color.WHITE)
			style.corner_radius_top_left = 4
			style.corner_radius_top_right = 4
			style.corner_radius_bottom_left = 4
			style.corner_radius_bottom_right = 4
			style.content_margin_left = 4
			style.content_margin_right = 4
			style.content_margin_top = 4
			style.content_margin_bottom = 4
			btn.add_theme_stylebox_override("normal", style)
