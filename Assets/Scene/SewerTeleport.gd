extends Area3D

# Load the scenes (Preload is faster for the scene we are instancing immediately)
var ending_scene_resource = preload("res://MainFolder/Dialog/2_nd_ending.tscn")
var title_screen_path = "res://MainFolder/TitleScreen/title_screen.tscn"

func _on_body_entered(body):
	if body.name == "Player":
		# Use call_deferred to safely handle scene changes during physics collision
		call_deferred("_start_ending_sequence", body)

func _start_ending_sequence(player):
	# 1. Play the ending scene (Add it as a child to the root so it shows on top)
	var ending_instance = ending_scene_resource.instantiate()
	get_tree().root.add_child(ending_instance)
	
	# Optional: Stop the player from moving while the ending plays
	if player.has_method("set_physics_process"):
		player.set_physics_process(false)
	
	# 2. Wait for 10 seconds
	await get_tree().create_timer(10.0).timeout
	
	# 3. Go to the Title Screen
	get_tree().change_scene_to_file(title_screen_path)
	
	# 4. Allow the cursor to be used
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
