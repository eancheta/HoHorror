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

	# Keep nav agent a little off edges so it doesn't try to step out
	nav_agent.path_desired_distance = 1.5
	nav_agent.target_desired_distance = 1.5

	# Connect touch signal using a Callable (Godot 4 style)
	if touch_area:
		var cb = Callable(self, "_on_touch_body_entered")
		if not touch_area.is_connected("body_entered", cb):
			# connect the signal to our callable
			touch_area.body_entered.connect(cb)

	await get_tree().physics_frame
	_make_random_target()

func _physics_process(delta: float) -> void:
	# Ground check
	var on_ground: bool = false
	if ground_ray and ground_ray.is_enabled():
		on_ground = ground_ray.is_colliding()
	else:
		on_ground = is_on_floor()

	# Gravity
	if not on_ground:
		velocity.y -= GRAVITY * delta
	else:
		if velocity.y < 0:
			velocity.y = 0.0

	# Safety checks
	if not nav_agent:
		return
	if not player:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * delta)
		move_and_slide()
		return

	# Chase / roam decision
	var dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player < detection_range:
		is_chasing = true
		target_position = player.global_position
	else:
		if is_chasing:
			_make_random_target()
		is_chasing = false

	# Pathfinding
	nav_agent.target_position = target_position
	var next_pos: Vector3 = nav_agent.get_next_path_position()

	# No path -> slow down & stop
	if next_pos == Vector3.ZERO:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		return

	# Prevent vertical movement by clamping y
	next_pos.y = global_position.y
	var dir: Vector3 = (next_pos - global_position).normalized()
	var current_speed = chase_speed if is_chasing else speed
	var target_velocity = dir * current_speed

	# Smooth acceleration
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	move_and_slide()

	# Reached roam destination?
	if not is_chasing and nav_agent.is_navigation_finished():
		_make_random_target()

# Called when TouchArea detects a body entering
func _on_touch_body_entered(body: Node) -> void:
	if not body:
		return

	# Option A: direct comparison (if you set `player` in inspector)
	if player and body == player:
		_trigger_player_touch()
		return

	# Option B: group-based (robust)
	if body.is_in_group("player"):
		_trigger_player_touch()
		return

func _trigger_player_touch() -> void:
	# Disable further triggers
	if touch_area:
		touch_area.monitoring = false
	# Change scene to TitleScreen
	get_tree().change_scene_to_file("res://MainFolder/Dialog/jumpscare.tscn")

func _make_random_target() -> void:
	var rx = randf_range(-roam_radius, roam_radius)
	var rz = randf_range(-roam_radius, roam_radius)
	target_position = start_pos + Vector3(rx, 0.0, rz)
	nav_agent.target_position = target_position
