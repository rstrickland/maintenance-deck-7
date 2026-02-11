## GravityPanel
## A broken gravity panel that can be fixed with a wrench.
extends UseObject

func _ready() -> void:
	required_item = "wrench"
	puzzle_id = "gravity_panel"
	fail_message = "The panel is bolted shut. I need something to loosen it."
	success_message = "Gravity stabilizers recalibrated. The floor feels... floorier."
	prompt_text = "Fix Gravity Panel"
	super._ready()

func _on_success() -> void:
	super._on_success()
	# Visual feedback: change panel color to green
	for child in get_children():
		if child is MeshInstance3D:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.2, 0.8, 0.3, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(0.1, 0.6, 0.2, 1.0)
			mat.emission_energy_multiplier = 0.5
			child.set_surface_override_material(0, mat)
	deactivate()
