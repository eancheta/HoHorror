extends Area3D

@export var upward_force: float = 5.0

var players_inside: Array = []


func _process(delta):
	for player in players_inside:
		if player == null or not player.is_class("CharacterBody3D"):
			continue

		# Apply upward boost continuously while Forward key is held
		if Input.is_action_pressed("Forward"):
			player.velocity.y = upward_force  # override Y velocity to give jump effect


func _on_body_entered(body):
	if body.is_class("CharacterBody3D"):
		players_inside.append(body)
		body.set_meta("uphill_assist", true)
		print("Upward assist ON")


func _on_body_exited(body):
	if body.is_class("CharacterBody3D"):
		players_inside.erase(body)
		body.set_meta("uphill_assist", false)
		print("Upward assist OFF")
