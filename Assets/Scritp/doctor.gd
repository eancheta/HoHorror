extends CharacterBody3D

@export var move_speed: float = 4.0
@export var chase_speed: float = 6.0
@export var detection_range: float = 10.0
@export var roam_radius: float = 6.0

var player: Node3D
var target_position: Vector3
var chasing: bool = false
var roam_timer: float = 0.0

func _ready():
	player = get_tree().get_first_node_in_group("player")  # Player must be in "player" group
	pick_new_roam_point()

func _physics_process(delta):
	if not player:
		return

	var distance_to_player = global_position.distance_to(player.global_position)

	if distance_to_player < detection_range:
		chasing = true
	else:
		chasing = false

	if chasing:
		chase_player(delta)
	else:
		roam(delta)

# -------------------------
# CHASE BEHAVIOR
# -------------------------
func chase_player(delta):
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * chase_speed
	move_and_slide()

# -------------------------
# ROAM BEHAVIOR
# -------------------------
func roam(delta):
	roam_timer -= delta

	# If timer ends OR we reached the point, pick new roam target
	if roam_timer <= 0 or global_position.distance_to(target_position) < 1.0:
		pick_new_roam_point()

	var direction = (target_position - global_position).normalized()
	velocity = direction * move_speed
	move_and_slide()

func pick_new_roam_point():
	roam_timer = randf_range(2.0, 4.0)  # wander every 2–4 seconds
	var random_offset = Vector3(
		randf_range(-roam_radius, roam_radius),
		0,
		randf_range(-roam_radius, roam_radius)
	)
	target_position = global_position + random_offset
