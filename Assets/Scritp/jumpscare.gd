extends Control

func _ready():
	# Audio plays automatically because 'Autoplay' is checked in the Inspector.
	
	# Wait for 5 seconds
	await get_tree().create_timer(5.0).timeout
	
	# Go to the Try Again menu
	get_tree().change_scene_to_file("res://MainFolder/lose/lose.tscn")
