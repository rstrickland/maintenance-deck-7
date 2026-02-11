## PipeReroute
## A broken pipe junction that needs a replacement segment.
extends UseObject

func _ready() -> void:
	required_item = "pipe_segment"
	puzzle_id = "pipe_reroute"
	fail_message = "There's a gap in the coolant line. I need something to bridge it."
	success_message = "Coolant is flowing again! The temperature is dropping to safe levels."
	prompt_text = "Repair Pipe Junction"
	super._ready()

func _on_success() -> void:
	super._on_success()
	# Visual feedback: change pipe color to blue (coolant flowing)
	for child in get_children():
		if child is MeshInstance3D:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.2, 0.5, 0.9, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(0.1, 0.3, 0.8, 1.0)
			mat.emission_energy_multiplier = 0.4
			child.set_surface_override_material(0, mat)
	deactivate()
