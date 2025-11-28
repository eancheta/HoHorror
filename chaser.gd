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

	move_and_slide()

# ---------------------------------
# CHASE PLAYER
# ---------------------------------
func _chase(delta):
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * chase_speed

# ---------------------------------
# ROAM RANDOMLY
# ---------------------------------
func _roam(delta):
	roam_timer -= delta

	if roam_timer <= 0:
		# Pick a random direction
		roam_direction = Vector3(
			randf_range(-1, 1),
			0,
			randf_range(-1, 1)
		).normalized()
		roam_timer = roam_time

	velocity = roam_direction * roam_speed
