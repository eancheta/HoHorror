extends CharacterBody3D

@export var walk_speed: float = 2.5
@export var chase_speed: float = 4.5
@export var detection_range: float = 10.0
@export var roam_change_time: float = 3.0
@export var door_open_distance: float = 1.5
@export var obstacle_check_distance: float = 1.2

var target_direction: Vector3 = Vector3.ZERO
var roam_timer: float = 0.0
var player: Node3D = null

# ------------------------------------------------------------
# READY
# ------------------------------------------------------------
func _ready():
	randomize()
	player = get_tree().get_root().find_child("Player", true, false)
	_set_new_roam_direction()

# ------------------------------------------------------------
# MAIN LOOP
# ------------------------------------------------------------
func _physics_process(delta):
	if player == null:
		return

	var distance_to_player = global_position.distance_to(player.global_position)

	if distance_to_player < detection_range:
		_chase_player(delta)
	else:
		_roam(delta)

	# Use move_and_slide for proper collision handling
	move_and_slide()
	check_for_doors()

# ------------------------------------------------------------
# CHASE PLAYER
# ------------------------------------------------------------
func _chase_player(delta):
	var dir = (player.global_position - global_position).normalized()

	velocity = dir * chase_speed

	# rotate toward player
	var target_rot = atan2(dir.x, dir.z)
	rotation.y = lerp_angle(rotation.y, target_rot, delta * 6.0)

# ------------------------------------------------------------
# RANDOM ROAMING
# ------------------------------------------------------------
func _roam(delta):
	roam_timer -= delta

	# if timer expired OR obstacle in front → pick new direction
	if roam_timer <= 0.0 or _is_obstacle_ahead():
		roam_timer = roam_change_time
		_set_new_roam_direction()

	var dir = target_direction.normalized()
	velocity = dir * walk_speed

	# rotate toward roam direction
	if dir.length() > 0.1:
		var target_rot = atan2(dir.x, dir.z)
		rotation.y = lerp_angle(rotation.y, target_rot, delta * 4.0)

# ------------------------------------------------------------
# PICK RANDOM DIRECTION
# ------------------------------------------------------------
func _set_new_roam_direction():
	var angle = randf() * TAU
	target_direction = Vector3(
		sin(angle),
		0,
		cos(angle)
	).normalized()

# ------------------------------------------------------------
# OBSTACLE AVOIDANCE (prevents going outside map)
# ------------------------------------------------------------
func _is_obstacle_ahead() -> bool:
	var space = get_world_3d().direct_space_state

	var from = global_position + Vector3(0, 0.5, 0)
	var to = from + (-transform.basis.z) * obstacle_check_distance

	var params = PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = to
	params.collide_with_bodies = true
	params.exclude = [self]

	var hit = space.intersect_ray(params)
	return hit.size() > 0

# ------------------------------------------------------------
# DOOR INTERACTION (opens door if in front)
# ------------------------------------------------------------
func check_for_doors():
	var space = get_world_3d().direct_space_state

	var from = global_position + Vector3(0, 1.0, 0)
	var forward = -transform.basis.z
	var to = from + forward * door_open_distance

	var params = PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = to
	params.collide_with_bodies = true
	params.collide_with_areas = true
	params.exclude = [self]

	var result = space.intersect_ray(params)

	if result and result.collider:
		var collider = result.collider
		if is_instance_valid(collider) and collider.has_method("open_door"):
			collider.open_door()
