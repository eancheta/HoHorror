extends CharacterBody3D

@export var speed: float = 3.0
@export var chase_speed: float = 6.0
@export var detection_range: float = 10.0
@export var roam_radius: float = 8.0
@export var acceleration: float = 8.0
@export var wait_time: float = 3.0  # How long to stand still between moves

@export var player: Node3D

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var safety_bubble: ShapeCast3D = $SafetyBubble

var start_pos: Vector3
var target_position: Vector3
var is_chasing: bool = false
var is_waiting: bool = false # New state variable

var GRAVITY: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	randomize()
	start_pos = global_position
	
	safety_bubble.add_exception(self)
	
	nav_agent.path_desired_distance = 1.5
	nav_agent.target_desired_distance = 1.5
	
	await get_tree().physics_frame
	_make_random_target()

func _physics_process(delta: float) -> void:
	# 1. GRAVITY (Always apply first)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	# 2. SAFETY CHECKS
	if not nav_agent or not player:
		move_and_slide()
		return

	# 3. CHASE CHECK
	var dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player < detection_range:
		# If we spot the player, CANCEL waiting immediately and run!
		is_chasing = true
		is_waiting = false 
		target_position = player.global_position
	else:
		is_chasing = false

	# 4. WAITING LOGIC (The Fix)
	# If we are currently "idling", stop moving and do nothing else.
	if is_waiting:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		return # Stop the function here!

	# 5. MOVEMENT LOGIC
	nav_agent.target_position = target_position
	
	# Check if we reached the destination
	if nav_agent.is_navigation_finished():
		if not is_chasing:
			# We reached the roam point. Start waiting!
			start_idling()
			return

	var next_pos = nav_agent.get_next_path_position()
	
	if next_pos == Vector3.ZERO:
		return

	next_pos.y = global_position.y
	var dir = (next_pos - global_position).normalized()
	
	# Safety Bubble
	if safety_bubble.is_colliding():
		var obstacle_normal = safety_bubble.get_collision_normal(0)
		if obstacle_normal.y < 0.5:
			dir = (dir + obstacle_normal * 4.0).normalized()

	# Apply Velocity
	var current_speed = chase_speed if is_chasing else speed
	var target_velocity = dir * current_speed
	
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	
	move_and_slide()

# --- NEW FUNCTION: IDLE TIMER ---
func start_idling() -> void:
	if is_waiting: return # Already waiting
	
	is_waiting = true
	# Stop moving immediately
	velocity.x = 0
	velocity.z = 0
	
	# Wait for X seconds
	await get_tree().create_timer(wait_time).timeout
	
	# Only pick a new target if we are still meant to be waiting
	# (e.g. if player didn't scare us in the meantime)
	if is_waiting:
		_make_random_target()
		is_waiting = false

func _make_random_target() -> void:
	var rx = randf_range(-roam_radius, roam_radius)
	var rz = randf_range(-roam_radius, roam_radius)
	target_position = start_pos + Vector3(rx, 0.0, rz)
	nav_agent.target_position = target_position
