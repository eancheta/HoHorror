extends CharacterBody3D

# --- Settings ---
@export var speed := 3.0
@export var chase_speed := 6.0
@export var roam_radius := 10.0
@export var detection_range := 10.0

# --- Required Assignments ---
# DRAG your Player node here in the Inspector!
@export var player: Node3D 

# --- Nodes ---
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D

# --- State ---
var start_position: Vector3

func _ready():
	# 1. Store the starting position so we roam around this area
	start_position = global_position
	
	# 2. Wait for the game to load the Navigation Mesh fully
	await get_tree().physics_frame
	
	# 3. Start roaming immediately
	_set_new_roam_target()

func _physics_process(delta):
	# --- 1. Gravity ---
	# (Keeps the NPC on the floor)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	
	# --- 2. Safety Check ---
	# If player is missing, don't crash, just wait.
	if not player:
		move_and_slide()
		return

	# --- 3. Logic: Chase vs Roam ---
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if distance_to_player < detection_range:
		# [CHASE MODE]
		# Update target to player's current position every frame
		navigation_agent.target_position = player.global_position
		
	elif navigation_agent.is_navigation_finished():
		# [ROAM MODE]
		# If we reached the random point, pick a new one
		_set_new_roam_target()

	# --- 4. Movement Calculation ---
	var current_npc_position = global_position
	var next_path_position = navigation_agent.get_next_path_position()
	
	# Calculate the direction to the next step
	var direction = (next_path_position - current_npc_position).normalized()
	
	# Decide speed based on mode (Simple check: are we chasing?)
	var current_speed = speed
	if distance_to_player < detection_range:
		current_speed = chase_speed
	
	# Apply velocity (Keep Y velocity for gravity)
	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	
	# Actually move the NPC
	move_and_slide()

# --- Utility Function ---
func _set_new_roam_target():
	# Pick a random point in the air
	var random_dir = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
	var random_dist = randf_range(2, roam_radius)
	var random_pos = start_position + (random_dir * random_dist)
	
	# SNAP TO NAVMESH: Ask the NavigationServer for the closest valid floor point
	var map = get_world_3d().get_navigation_map()
	var safe_point = NavigationServer3D.map_get_closest_point(map, random_pos)
	
	# Set the safe point as the target
	navigation_agent.target_position = safe_point
