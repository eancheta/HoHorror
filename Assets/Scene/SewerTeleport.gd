extends Area3D

# Set where the player should be teleported
var teleport_position: Vector3 = Vector3(10.341, 76.436, -1.676)

func _on_body_entered(body: Node3D) -> void:
	# Check if the body is the player
	if body.name == "Player":  # Or check by group: body.is_in_group("player")
		body.global_transform.origin = teleport_position
		
func _teleport_player(body):
	body.velocity = Vector3.ZERO
	body.global_position = teleport_position
