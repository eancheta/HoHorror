extends CharacterBody3D

@export var speed: float = 3.0
@export var chase_speed: float = 6.0
@export var detection_range: float = 50.0
@export var roam_radius: float = 8.0
@export var acceleration: float = 10.0

@export var player: Node3D
@export var ground_ray_path: NodePath = NodePath("GroundRay")

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var ground_ray: RayCast3D = get_node_or_null(ground_ray_path)
@onready var touch_area: Area3D = $TouchArea

var start_pos: Vector3
var target_position: Vector3
var is_chasing: bool = false
var GRAVITY: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	randomize()
	start_pos = global_position

	# CHANGED: 0 is too strict and causes jitter. 0.5 allows him to reach the door.
	nav_agent.path_desired_distance = 0.5
	nav_agent.target_desired_distance = 0.5

	# Connect touch signal using a Callable (Godot 4 style)
	if touch_area:
		var cb = Callable(self, "_on_touch_body_entered")
		if not touch_area.is_connected("body_entered", cb):
			touch_area.body_entered.connect(cb)

	await get_tree().physics_frame
	_make_random_target()

func _physics_process(delta: float) -> void:
	# --- 1. GROUND CHECK & GRAVITY ---
	var on_ground: bool = false
	if ground_ray and ground_ray.is_enabled():
		on_ground = ground_ray.is_colliding()
	else:
		on_ground = is_on_floor()

	if not on_ground:
		velocity.y -= GRAVITY * delta
	else:
		if velocity.y < 0:
			velocity.y = 0.0

	# --- 2. SAFETY CHECKS ---
	if not nav_agent:
		return
	if not player:
		# Just stop if no player exists
		velocity.x = move_toward(velocity.x, 0.0, speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * delta)
		move_and_slide()
		return

	# --- 3. DECIDE STATE (CHASE vs ROAM) ---
	var dist_to_player = global_position.distance_to(player.global_position)
	
	if dist_to_player < detection_range:
		is_chasing = true
		target_position = player.global_position
	else:
		if is_chasing:
			# STOP BACKTRACKING FIX:
			# If we just lost the player, reset the roam center to HERE.
			start_pos = global_position 
			_make_random_target()
		is_chasing = false

	# --- 4. HYBRID MOVEMENT LOGIC (THE GAP FIX) ---
	nav_agent.target_position = target_position
	
	var dir: Vector3 = Vector3.ZERO
	
	# Check if the Navigation Server sees a valid path
	var is_nav_possible = nav_agent.is_target_reachable()
	
	# LOGIC: If chasing and the NavMesh is broken (gap), BRUTE FORCE it.
	if is_chasing and not is_nav_possible:
		# [ZOMBIE MODE] Ignore nav mesh, look straight at player and run
		dir = global_position.direction_to(player.global_position)
	else:
		# [SMART MODE] Use the blue mesh
		var next_pos = nav_agent.get_next_path_position()
		if next_pos != Vector3.ZERO:
			dir = global_position.direction_to(next_pos)
		
	# Prevent vertical flying
	dir.y = 0
	dir = dir.normalized()
	
	# Determine Speed
	var current_speed = chase_speed if is_chasing else speed
	var target_velocity = dir * current_speed

	# Smooth acceleration
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	# Face the direction we are moving (or the player if chasing)
	if is_chasing:
		look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
	elif velocity.length() > 0.1:
		var look_target = global_position + velocity
		look_at(Vector3(look_target.x, global_position.y, look_target.z), Vector3.UP)

	move_and_slide()

	# --- 5. ROAMING UPDATE ---
	# Only pick new target if roaming and we arrived
	if not is_chasing and nav_agent.is_navigation_finished():
		_make_random_target()

# --- SIGNALS ---

func _on_touch_body_entered(body: Node) -> void:
	if not body: return

	if (player and body == player) or body.is_in_group("player"):
		_trigger_player_touch()

func _trigger_player_touch() -> void:
	if touch_area:
		touch_area.monitoring = false
	
	# UNLOCK and SHOW the cursor
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://MainFolder/Dialog/jumpscare.tscn")

func _make_random_target() -> void:
	var rx = randf_range(-roam_radius, roam_radius)
	var rz = randf_range(-roam_radius, roam_radius)
	target_position = start_pos + Vector3(rx, 0.0, rz)
	nav_agent.target_position = target_position
