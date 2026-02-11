## PickupItem
## An item in the world that can be picked up and added to inventory.
class_name PickupItem
extends Interactable

## The item ID in InventoryManager's database
@export var item_id: String = ""
## Whether to destroy this node after pickup
@export var destroy_on_pickup: bool = true

func _ready() -> void:
	super._ready()
	# Remove if already picked up
	if item_id != "" and InventoryManager.has_item(item_id):
		queue_free()
		return
	if prompt_text == "Interact":
		var item_name := InventoryManager.get_item_name(item_id)
		prompt_text = "Pick up " + item_name

func interact() -> void:
	if not active:
		return
	InventoryManager.add_item(item_id)
	AudioManager.play_ui_click()
	if destroy_on_pickup:
		deactivate()
		# Fade out and remove
		var tween := create_tween()
		for child in get_children():
			if child is MeshInstance3D:
				var mat: StandardMaterial3D = child.get_surface_override_material(0)
				if mat == null:
					mat = StandardMaterial3D.new()
					mat.albedo_color = Color.WHITE
					child.set_surface_override_material(0, mat)
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				tween.tween_property(mat, "albedo_color:a", 0.0, 0.3)
		tween.tween_callback(queue_free)
	super.interact()
