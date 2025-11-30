extends Area3D

# Set where the player should be teleported
@export var teleport_position: Vector3 = Vector3(0,0,0)

func _on_body_entered(body: Node3D) -> void:
	# Check if the body is the player
	if body.name == "Player":  # Or check by group: body.is_in_group("player")
		body.global_transform.origin = teleport_position
