extends Node3D

@export var max_hits: int = 3
@export var fade_time: float = 1.0
@export var task_ui: VBoxContainer = null
@export var task_index: int = 0

var hits: int = 0
var mesh: MeshInstance3D = null


func _ready():
	# Find mesh
	mesh = get_node_or_null("MeshInstance3D")
	if not mesh:
		mesh = get_node_or_null("Mesh")

	if not mesh:
		print("[Plank] WARNING: Mesh not found on:", name)

	# Add to plank group
	add_to_group("Plank")
	print("[Plank] Ready:", name, "| Added to group 'Plank'")


func hit_by_hammer():
	hits += 1
	print("[Plank] Hit:", name, "(", hits, "/", max_hits, ")")

	if hits >= max_hits:
		print("[Plank] Destroying:", name)
		_fade_and_remove()


func _fade_and_remove():
	if mesh:
		var mat := mesh.get_active_material(0)
		if mat:
			# Use duplicated material so each plank fades independently
			mat = mat.duplicate()
			mesh.set_surface_override_material(0, mat)
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.albedo_color.a = 1.0

			# Tween fade
			var tween = create_tween()
			tween.tween_property(mat.albedo_color, "a", 0.0, fade_time)

			tween.finished.connect(func():
				print("[Plank] Fade complete → Removing:", name)
				remove_from_group("Plank")  # IMPORTANT FIX
				queue_free()
				_check_task_completion()
			)

			return

	# If no mesh or no material
	print("[Plank] No material → Instantly removing:", name)
	remove_from_group("Plank")  # IMPORTANT FIX
	queue_free()
	_check_task_completion()


func _check_task_completion():
	var planks_left := get_tree().get_nodes_in_group("Plank")
	print("[Plank] Checking task completion → Planks left:", planks_left.size())

	if planks_left.size() == 0:
		print("[Plank] All planks removed!")

		if not task_ui:
			print("[Plank] ERROR: task_ui is null")
			return

		if not task_ui.has_method("complete_current_task"):
			print("[Plank] ERROR: task_ui missing method complete_current_task()")
			return

		if not ("current_task_index" in task_ui):
			print("[Plank] ERROR: task_ui missing current_task_index property")
			return

		print("[Plank] Current UI index:", task_ui.current_task_index,
			  "| Plank task index:", task_index)

		if task_ui.current_task_index == task_index:
			task_ui.complete_current_task()
			print("[Plank] >>> Task", task_index, "completed!")
		else:
			print("[Plank] Cannot complete task — UI not at this task yet.")
	else:
		print("[Plank] Task not complete — remaining planks:", planks_left.size())
