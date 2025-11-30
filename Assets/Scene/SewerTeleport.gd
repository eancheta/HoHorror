extends Area3D

var teleport_position: Vector3 = Vector3(10.341, 76.436, -1.676)

func _on_body_entered(body):
	if body.name == "Player":
		call_deferred("_teleport_player", body)

func _teleport_player(body):
	body.velocity = Vector3.ZERO
	body.global_position = teleport_position
