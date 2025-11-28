extends CharacterBody3D

@export var speed := 2.0
@export var chase_speed := 4.0
@export var chase_range := 10.0
@export var roam_speed := 1.2
@export var roam_time := 2.0  # seconds before picking new direction

var player: Node3D = null
var roam_direction = Vector3.ZERO
var roam_timer = 0.0

func _ready():
	randomize()
	player = get_tree().get_root().find_child("Player", true, false)

func _physics_process(delta):
	if player == null:
		return

	var distance = global_position.distance_to(player.global_position)

	if distance < chase_range:
		_chase(delta)
	else:
		_roam(delta)

	# Use move_and_slide for proper collision handling
	move_and_slide()

# ---------------------------------
# CHASE PLAYER
# ---------------------------------
func _chase(delta):
	var direction = (player.global_position - global_position).normalized()
	velocity.x = direction.x * chase_speed
	velocity.z = direction.z * chase_speed
	velocity.y = velocity.y  # Keep vertical velocity for gravity if needed

# ---------------------------------
# ROAM RANDOMLY
# ---------------------------------
func _roam(delta):
	roam_timer -= delta

	if roam_timer <= 0:
		roam_direction = Vector3(
			randf_range(-1, 1),
			0,
			randf_range(-1, 1)
		).normalized()
		roam_timer = roam_time

	velocity.x = roam_direction.x * roam_speed
	velocity.z = roam_direction.z * roam_speed
	velocity.y = velocity.y  # Keep vertical velocity
