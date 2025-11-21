extends CharacterBody3D

@export var speed := 4.0
@export var chase_range := 10.0

var player: CharacterBody3D = null

func _ready():
	# Find the Player node
	player = get_tree().get_root().find_child("Player", true, false)

func _physics_process(wadaddelta):
	if player == null:
		return

	var distance = global_position.distance_to(player.global_position)

	if distance < chase_range:
		var direction = (player.global_position - global_position).normalized()
		direction.y = 0  # Prevent climbing
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = 0
		velocity.z = 0

	move_and_slide()
