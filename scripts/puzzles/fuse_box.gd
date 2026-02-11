## FuseBox
## A fuse box with a blown fuse that needs replacement.
extends UseObject

func _ready() -> void:
	required_item = "fuse"
	puzzle_id = "fuse_box"
	fail_message = "The fuse is blown. I need a replacement."
	success_message = "Power restored to this section! Lights are coming back on."
	prompt_text = "Replace Fuse"
	super._ready()

func _on_success() -> void:
	super._on_success()
	# Visual feedback: change fuse box to a powered-on look
	for child in get_children():
		if child is MeshInstance3D:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.1, 0.9, 0.1, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(0.2, 1.0, 0.2, 1.0)
			mat.emission_energy_multiplier = 0.6
			child.set_surface_override_material(0, mat)
	deactivate()
