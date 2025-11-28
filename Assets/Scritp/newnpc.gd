extends CharacterBody3D

@export var speed: float = 3.0
@export var chase_speed: float = 6.0
@export var detection_range: float = 10.0
@export var roam_radius: float = 8.0
@export var acceleration: float = 10.0 # NEW: Controls how fast he starts/stops (Higher = snappier)

@export var player: Node3D
@export var ground_ray_path: NodePath = NodePath("GroundRay")

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var ground_ray: RayCast3D = get_node_or_null(ground_ray_path)

var start_pos: Vector3
var target_position: Vector3
var is_chasing: bool = false

# explicit typed gravity
var GRAVITY: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	randomize()
	start_pos = global_position
	
	# --- FIX 1: PREVENT SLIDING OFF MESH ---
	# Increase these values so the NPC doesn't try to reach the exact pixel edge.
	# This keeps him safely inside the blue zone.
	nav_agent.path_desired_distance = 1.5
	nav_agent.target_desired_distance = 1.5
	
	await get_tree().physics_frame
	_make_random_target()

func _physics_process(delta: float) -> void:
	# ---- GROUND CHECK ----
	var on_ground: bool = false
	if ground_ray and ground_ray.is_enabled():
		on_ground = ground_ray.is_colliding()
	else:
		on_ground = is_on_floor()

	# --- GRAVITY ---
	if not on_ground:
		velocity.y -= GRAVITY * delta
	else:
		if velocity.y < 0:
			velocity.y = 0.0

	# --- SAFETY CHECKS ---
	if not nav_agent:
		return
	if not player:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta) # Stop if no player
		velocity.z = move_toward(velocity.z, 0.0, speed * delta)
		move_and_slide()
		return

	# --- CHASE / ROAM DECISION ---
	var dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player < detection_range:
		is_chasing = true
		target_position = player.global_position
	else:
		if is_chasing:
			# Just stopped chasing, pick new spot
			_make_random_target()
		is_chasing = false

	# --- PATHFINDING ---
	nav_agent.target_position = target_position

	var next_pos: Vector3 = nav_agent.get_next_path_position()

	# If no valid path, slow down to a stop
	if next_pos == Vector3.ZERO:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		return

	# Ignore Y (vertical) pathing to prevent drilling into floor
	next_pos.y = global_position.y

	var dir: Vector3 = (next_pos - global_position).normalized()
	
	# Decide speed
	var current_speed = chase_speed if is_chasing else speed

	# --- FIX 2: SMOOTH MOVEMENT (PREVENTS JITTER) ---
	# Instead of setting velocity directly, we steer towards it.
	# This prevents the NPC from glitching when hitting a wall or obstacle.
	var target_velocity = dir * current_speed
	
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	move_and_slide()

	# --- REACHED DESTINATION CHECK ---
	if not is_chasing and nav_agent.is_navigation_finished():
		_make_random_target()

func _make_random_target() -> void:
	var rx = randf_range(-roam_radius, roam_radius)
	var rz = randf_range(-roam_radius, roam_radius)
	target_position = start_pos + Vector3(rx, 0.0, rz)
	nav_agent.target_position = target_position
