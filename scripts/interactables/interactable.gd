## Interactable (Base Class)
## All interactive objects in the game extend this.
## Handles highlight, prompt display, and interaction dispatch.
class_name Interactable
extends StaticBody3D

## The prompt text shown when player is near (e.g., "Talk to Robot")
@export var prompt_text: String = "Interact"
## ID used for tracking and puzzle logic
@export var interactable_id: String = ""
## Whether this interactable is currently active/enabled
@export var active: bool = true

signal interacted(interactable: Node3D)

var is_highlighted: bool = false
var original_materials: Dictionary = {}
var highlight_material: StandardMaterial3D = null

func _ready() -> void:
	add_to_group("interactables")
	# Set collision layer to Interactables (layer 3)
	collision_layer = 4  # bit 3
	collision_mask = 0
	# Create highlight material
	highlight_material = StandardMaterial3D.new()
	highlight_material.albedo_color = Color(1.0, 1.0, 0.5, 1.0)
	highlight_material.emission_enabled = true
	highlight_material.emission = Color(1.0, 1.0, 0.5, 1.0)
	highlight_material.emission_energy_multiplier = 0.3

## Called when the player presses interact while near this object.
## Override in subclasses for specific behavior.
func interact() -> void:
	if not active:
		return
	interacted.emit(self)

## Called when player enters interaction range
func highlight() -> void:
	if not active:
		return
	is_highlighted = true
	_apply_highlight(true)

## Called when player leaves interaction range
func unhighlight() -> void:
	is_highlighted = false
	_apply_highlight(false)

## Apply highlight effect to all mesh children
func _apply_highlight(enable: bool) -> void:
	for child in get_children():
		if child is MeshInstance3D:
			if enable:
				if not original_materials.has(child):
					original_materials[child] = child.get_surface_override_material(0)
				var orig: Material = original_materials[child]
				var mat: StandardMaterial3D
				if orig is StandardMaterial3D:
					mat = orig.duplicate()
				else:
					mat = StandardMaterial3D.new()
					mat.albedo_color = Color(0.7, 0.7, 0.7, 1.0)
				mat.emission_enabled = true
				mat.emission = Color(1.0, 1.0, 0.5, 1.0)
				mat.emission_energy_multiplier = 0.4
				child.set_surface_override_material(0, mat)
			else:
				if original_materials.has(child):
					child.set_surface_override_material(0, original_materials[child])

## Get the prompt text for this interactable
func get_prompt() -> String:
	if not active:
		return ""
	return prompt_text

## Disable this interactable
func deactivate() -> void:
	active = false
	unhighlight()

## Enable this interactable
func activate() -> void:
	active = true
