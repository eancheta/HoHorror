extends Area3D

var ending_scene_resource = preload("res://MainFolder/Dialog/2_nd_ending.tscn")
var title_screen_path = "res://MainFolder/TitleScreen/title_screen.tscn"

func _on_body_entered(body):
	if body.name == "Player":
		call_deferred("_start_ending_sequence", body)

func _start_ending_sequence(player):
	var ending_instance = ending_scene_resource.instantiate()
	get_tree().root.add_child(ending_instance)

	if player.has_method("set_physics_process"):
		player.set_physics_process(false)

	# Wait 10 seconds
	await get_tree().create_timer(10.0).timeout

	# >>> REMOVE the ending scene <<<
	if is_instance_valid(ending_instance):
		ending_instance.queue_free()

	# Go to the Title Screen
	get_tree().change_scene_to_file(title_screen_path)

	# Make mouse visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_body_exited(body: Node3D) -> void:
	pass # Replace with function body.
