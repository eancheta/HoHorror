extends CharacterBody3D

const SPEED = 5.0

# Direction the NPC moves (local forward)
var move_direction = Vector3.FORWARD

func _physics_process(delta):
	# Move the CharacterBody3D
	velocity = move_direction * SPEED
	move_and_slide()

	# Rotate the visual mesh to face movement direction
	$Node3D.look_at(global_transform.origin + move_direction, Vector3.UP)
