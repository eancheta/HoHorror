extends CharacterBody3D

@export var speed: float = 3.0
@export var chase_speed: float = 6.0
@export var detection_range: float = 50.0
@export var roam_radius: float = 8.0
@export var acceleration: float = 10.0

# --- STUCK / TELEPORT CONFIG ---
@export var stuck_timeout: float = 15.0            # seconds before teleporting when stuck
@export var stuck_move_threshold: float = 0.05     # movement threshold
# -------------------------------

# --- TELEPORT MARKER ---
@export var teleport_marker_path: NodePath
@onready var teleport_marker: Node3D = get_node_or_null(teleport_marker_path)
# ------------------------

@export var player: Node3D
@export var ground_ray_path: NodePath = NodePath("GroundRay")

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var ground_ray: RayCast3D = get_node_or_null(ground_ray_path)
@onready var touch_area: Area3D = $TouchArea

var start_pos: Vector3
var target_position: Vector3
var is_chasing: bool = false
var GRAVITY: float = ProjectSettings.get_setting("physics/3d/default_gravity")

# --- STUCK STATE ---
var _stuck_time: float = 0.0
var _last_position: Vector3 = Vector3.ZERO
# -------------------

# ---------------------------------------------------------------------
# SAFE LOOK-AT FIX TO PREVENT ERROR
# ---------------------------------------------------------------------
func _safe_look_at(target: Vector3) -> void:
	var tgt = Vector3(target.x, global_position.y, target.z)
	if global_position.distance_squared_to(tgt) > 0.000001:
		look_at(tgt, Vector3.UP)
# ---------------------------------------------------------------------

func _ready() -> void:
	randomize()
	start_pos = global_position

	nav_agent.path_desired_distance = 0.5
	nav_agent.target_desired_distance = 0.5

	if touch_area:
		var cb = Callable(self, "_on_touch_body_entered")
		if not touch_area.is_connected("body_entered", cb):
			touch_area.body_entered.connect(cb)

	_last_position = global_position
	_stuck_time = 0.0

	await get_tree().physics_frame
	_make_random_target()

func _physics_process(delta: float) -> void:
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

	if not nav_agent:
		return
	if not player:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * delta)
		move_and_slide()
		return

	var dist_to_player = global_position.distance_to(player.global_position)
	
	if dist_to_player < detection_range:
		is_chasing = true
		target_position = player.global_position
	else:
		if is_chasing:
			start_pos = global_position 
			_make_random_target()
		is_chasing = false

	nav_agent.target_position = target_position
	
	var dir: Vector3 = Vector3.ZERO
	var is_nav_possible = nav_agent.is_target_reachable()
	
	if is_chasing and not is_nav_possible:
		dir = global_position.direction_to(player.global_position)
	else:
		var next_pos = nav_agent.get_next_path_position()
		if next_pos != Vector3.ZERO:
			dir = global_position.direction_to(next_pos)
		
	dir.y = 0
	dir = dir.normalized()
	
	var current_speed = chase_speed if is_chasing else speed
	var target_velocity = dir * current_speed

	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if is_chasing:
		_safe_look_at(player.global_position)
	elif velocity.length() > 0.1:
		var look_target = global_position + velocity
		_safe_look_at(look_target)

	move_and_slide()

	# -------------------------
	# FALL DETECTION & TELEPORT
	# -------------------------
	if global_position.y < -10.0:  # Change value depending on your map
		if teleport_marker:
			global_position = teleport_marker.global_position
		else:
			global_position = Vector3(18.545, 0.563, -9.225)

		velocity = Vector3.ZERO
		nav_agent.target_position = target_position
		_last_position = global_position
		_stuck_time = 0.0
		return  # stop frame to avoid errors

	# -------------------------
	# STUCK DETECTION & TELEPORT
	# -------------------------
	var moved_dist = global_position.distance_to(_last_position)

	if moved_dist > stuck_move_threshold:
		_stuck_time = 0.0
	else:
		if not nav_agent.is_navigation_finished():
			_stuck_time += delta
		else:
			_stuck_time = 0.0

	_last_position = global_position

	if _stuck_time >= stuck_timeout:
		if teleport_marker:
			global_position = teleport_marker.global_position
		else:
			global_position = Vector3(-0.81, 1.045, -10.8)

		velocity = Vector3.ZERO
		_stuck_time = 0.0
		_last_position = global_position
		nav_agent.target_position = target_position

	if not is_chasing and nav_agent.is_navigation_finished():
		_make_random_target()

func _on_touch_body_entered(body: Node) -> void:
	if not body: return

	if (player and body == player) or body.is_in_group("player"):
		_trigger_player_touch()

func _trigger_player_touch() -> void:
	if touch_area:
		touch_area.monitoring = false

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://MainFolder/Dialog/jumpscare.tscn")

func _make_random_target() -> void:
	var rx = randf_range(-roam_radius, roam_radius)
	var rz = randf_range(-roam_radius, roam_radius)
	target_position = start_pos + Vector3(rx, 0.0, rz)
	nav_agent.target_position = target_position
